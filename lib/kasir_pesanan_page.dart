import 'package:flutter/material.dart';

import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';
import 'models/firestore_order.dart';
import 'models/order_notification_event.dart';
import 'services/order_notification_hub.dart';
import 'services/order_service.dart';
import 'utils/order_queue_sort_utils.dart';
import 'widgets/notification_bell_button.dart';
import 'widgets/order_card.dart';
import 'widgets/order_notification_listener.dart';
import 'widgets/order_status_filter_bar.dart';
import 'widgets/order_type_filter_bar.dart';

class KasirPesananPage extends StatefulWidget {
  const KasirPesananPage({super.key});

  @override
  State<KasirPesananPage> createState() => _KasirPesananPageState();
}

class _KasirPesananPageState extends State<KasirPesananPage> {
  int _tabIndex = 0;
  int _statusIndex = 0;

  static const _tabs = ['Semua', 'Reservasi', 'Ambil'];
  static const _tabIcons = [
    Icons.grid_view_rounded,
    Icons.event_seat_rounded,
    Icons.shopping_bag_rounded,
  ];

  String? get _orderTypeFilter {
    switch (_tabIndex) {
      case 1:
        return 'reservasi';
      case 2:
        return 'pickup';
      default:
        return null;
    }
  }

  String get _selectedStatus => OrderService.allStatuses[_statusIndex];

  Map<String, int> _countByStatus(List<FirestoreOrder> orders) {
    final counts = {for (final s in OrderService.allStatuses) s: 0};
    for (final order in orders) {
      counts[order.status] = (counts[order.status] ?? 0) + 1;
    }
    return counts;
  }

  List<FirestoreOrder> _filterOrders(List<FirestoreOrder> orders) {
    final filtered =
        orders.where((o) => o.status == _selectedStatus).toList();
    return OrderQueueSortUtils.sortBySchedule(filtered);
  }

  @override
  void initState() {
    super.initState();
    OrderNotificationHub.instance.ensureListening();
    OrderNotificationHub.instance.clearKasirBadge();
  }

  @override
  Widget build(BuildContext context) {
    return OrderNotificationListener(
      audience: NotificationAudience.kasir,
      child: Scaffold(
        backgroundColor: MangkokBrandColors.black,
        appBar: MangkokUi.appBar(
          title: 'Pesanan',
          actions: [
            HubNotificationBadge(
              countSelector: (hub) => hub.kasirBadgeCount,
              onClear: OrderNotificationHub.instance.clearKasirBadge,
            ),
          ],
        ),
        body: MangkokUi.bodyGradient(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OrderTypeFilterBar(
                labels: _tabs,
                icons: _tabIcons,
                selectedIndex: _tabIndex,
                onSelected: (i) => setState(() => _tabIndex = i),
              ),
              Expanded(
                child: StreamBuilder<List<FirestoreOrder>>(
                  stream: OrderService.streamOrders(
                    orderType: _orderTypeFilter,
                  ),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Gagal memuat pesanan.',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            color: MangkokBrandColors.cream
                                .withValues(alpha: 0.7),
                          ),
                        ),
                      );
                    }

                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: MangkokBrandColors.orange,
                        ),
                      );
                    }

                    final all = snapshot.data!;
                    final counts = _countByStatus(all);
                    final filtered = _filterOrders(all);

                    return Column(
                      children: [
                        const SizedBox(height: 6),
                        OrderStatusFilterBar(
                          selectedIndex: _statusIndex,
                          counts: counts,
                          onSelected: (i) =>
                              setState(() => _statusIndex = i),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: filtered.isEmpty
                              ? Center(
                                  child: Text(
                                    'Tidak ada pesanan "$_selectedStatus"',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      color: MangkokBrandColors.cream
                                          .withValues(alpha: 0.5),
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    0,
                                    16,
                                    24,
                                  ),
                                  itemCount: filtered.length,
                                  itemBuilder: (context, index) {
                                    final order = filtered[index];
                                    return OrderCard(
                                      order: order,
                                      showPaymentProof: true,
                                      onStatusChanged: (status) {
                                        OrderService.updateStatus(
                                          order.id,
                                          status,
                                        );
                                      },
                                    );
                                  },
                                ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
