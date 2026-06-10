const { onDocumentCreated, onDocumentUpdated } = require('firebase-functions/v2/firestore');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');

initializeApp();

const CHEF_ROLE = 'chef';
const CUSTOMER_ROLE = 'customer';
const ANDROID_CHEF_CHANNEL_ID = 'chef_new_orders';
const ANDROID_CUSTOMER_CHANNEL_ID = 'customer_order_status';

const STATUS_SIAP = 'Siap';
const STATUS_AKAN_DATANG = 'Akan Datang';
const STATUS_SELESAI = 'Selesai';

const TITLE_SIAP_DIAMBIL = 'Siap Diambil';
const TITLE_SIAP_DISAJIKAN = 'Siap Disajikan';
const TITLE_SELESAI = 'Selesai';

function isVisibleToStaff(data) {
  if (!data) return false;
  if (data.payment_completed_at) return true;
  const method = (data.payment_method || '').toString().trim();
  if (method.length > 0) return true;
  const proof = (data.payment_proof_url || '').toString().trim();
  return proof.length > 0;
}

function formatOrderNumber(orderId) {
  if (!orderId) return '#-';
  if (orderId.length <= 8) return `#${orderId.toUpperCase()}`;
  return `#${orderId.slice(-6).toUpperCase()}`;
}

function formatOrderTime(data) {
  const created = data.created_at;
  if (created && typeof created.toDate === 'function') {
    const dt = created.toDate();
    const hh = String(dt.getHours()).padStart(2, '0');
    const mm = String(dt.getMinutes()).padStart(2, '0');
    return `${hh}:${mm}`;
  }
  const label =
    data.scheduled_time_label ||
    data.pickup_time_label ||
    '';
  if (label) return label.toString();
  return '-';
}

function resolveOrderType(data) {
  return (data.order_type || data.jenis || 'pickup').toString();
}

function customerNotificationTitle(status, orderType) {
  switch (status) {
    case STATUS_SIAP:
      return orderType === 'reservasi' ? TITLE_SIAP_DISAJIKAN : TITLE_SIAP_DIAMBIL;
    case STATUS_AKAN_DATANG:
      return orderType === 'reservasi' ? TITLE_SIAP_DISAJIKAN : null;
    case STATUS_SELESAI:
      return TITLE_SELESAI;
    default:
      return null;
  }
}

async function removeStaleTokens(db, tokens, response) {
  if (response.failureCount <= 0) return;

  const staleTokens = [];
  response.responses.forEach((res, index) => {
    if (!res.success) staleTokens.push(tokens[index]);
  });

  await Promise.all(
    staleTokens.map(async (token) => {
      const match = await db
        .collection('users')
        .where('fcm_token', '==', token)
        .limit(1)
        .get();
      if (!match.empty) {
        await match.docs[0].ref.update({
          fcm_token: FieldValue.delete(),
        });
      }
    }),
  );
}

async function findCustomerToken(db, customerEmail) {
  const normalized = customerEmail.toLowerCase().trim();
  if (!normalized) return null;

  const snap = await db
    .collection('users')
    .where('email', '==', normalized)
    .where('role', '==', CUSTOMER_ROLE)
    .limit(1)
    .get();

  if (!snap.empty) {
    const token = snap.docs[0].data().fcm_token;
    if (token && typeof token === 'string' && token.trim().length > 0) {
      return token.trim();
    }
  }

  const fallback = await db
    .collection('users')
    .where('email', '==', customerEmail.trim())
    .limit(5)
    .get();

  for (const doc of fallback.docs) {
    if (doc.data().role !== CUSTOMER_ROLE) continue;
    const token = doc.data().fcm_token;
    if (token && typeof token === 'string' && token.trim().length > 0) {
      return token.trim();
    }
  }

  return null;
}

exports.notifyChefOnNewOrder = onDocumentCreated('orders/{orderId}', async (event) => {
  const order = event.data?.data();
  if (!order || !isVisibleToStaff(order)) {
    return null;
  }

  const orderId = event.params.orderId;
  const customerName = (order.customer_name || order.namaCustomer || 'Pelanggan')
    .toString()
    .trim();
  const orderTime = formatOrderTime(order);
  const orderNumber = formatOrderNumber(orderId);

  const db = getFirestore();
  const chefsSnap = await db
    .collection('users')
    .where('role', '==', CHEF_ROLE)
    .get();

  const tokens = [];
  chefsSnap.forEach((doc) => {
    const token = doc.data().fcm_token;
    if (token && typeof token === 'string' && token.trim().length > 0) {
      tokens.push(token.trim());
    }
  });

  if (tokens.length === 0) {
    return null;
  }

  const title = 'Pesanan baru masuk';
  const body = `${orderNumber} · ${customerName} · Jam ${orderTime}`;

  const message = {
    tokens,
    notification: { title, body },
    data: {
      type: 'new_order',
      orderId,
      orderNumber,
      customerName,
      orderTime,
    },
    android: {
      priority: 'high',
      notification: {
        channelId: ANDROID_CHEF_CHANNEL_ID,
        sound: 'new_order',
        defaultVibrateTimings: true,
        notificationPriority: 'PRIORITY_MAX',
      },
    },
    apns: {
      payload: {
        aps: {
          sound: 'new_order.wav',
          alert: { title, body },
        },
      },
    },
  };

  const response = await getMessaging().sendEachForMulticast(message);
  await removeStaleTokens(db, tokens, response);

  return null;
});

exports.notifyCustomerOnOrderStatus = onDocumentUpdated(
  'orders/{orderId}',
  async (event) => {
    const before = event.data?.before?.data();
    const after = event.data?.after?.data();
    if (!before || !after) return null;

    const prevStatus = (before.status || '').toString();
    const newStatus = (after.status || '').toString();
    if (!newStatus || prevStatus === newStatus) return null;

    const orderType = resolveOrderType(after);
    const title = customerNotificationTitle(newStatus, orderType);
    if (!title) return null;

    const customerEmail = (after.customer_email || after.namaCustomer || '')
      .toString()
      .trim();
    if (!customerEmail) return null;

    const db = getFirestore();
    const token = await findCustomerToken(db, customerEmail);
    if (!token) return null;

    const orderId = event.params.orderId;
    const orderNumber = formatOrderNumber(orderId);
    const orderTime = formatOrderTime(after);
    const body = `${orderNumber} · ${orderType === 'reservasi' ? 'Reservasi' : 'Ambil di tempat'} · Jam ${orderTime}`;

    const message = {
      token,
      notification: { title, body },
      data: {
        type: 'order_status',
        orderId,
        orderNumber,
        status: newStatus,
        title,
        body,
      },
      android: {
        priority: 'high',
        notification: {
          channelId: ANDROID_CUSTOMER_CHANNEL_ID,
          sound: 'new_order',
          defaultVibrateTimings: true,
          notificationPriority: 'PRIORITY_MAX',
        },
      },
      apns: {
        payload: {
          aps: {
            sound: 'new_order.wav',
            alert: { title, body },
          },
        },
      },
    };

    try {
      await getMessaging().send(message);
    } catch (err) {
      if (err.code === 'messaging/registration-token-not-registered') {
        const match = await db
          .collection('users')
          .where('fcm_token', '==', token)
          .limit(1)
          .get();
        if (!match.empty) {
          await match.docs[0].ref.update({
            fcm_token: FieldValue.delete(),
          });
        }
      }
    }

    return null;
  },
);
