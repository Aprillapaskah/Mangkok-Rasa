import '../models/firestore_order.dart';
import '../services/order_service.dart';
import 'order_schedule_utils.dart';

/// Urutan antrian pesanan untuk dapur & kasir.
abstract final class OrderQueueSortUtils {
  /// 1. Jadwal ambil/penyajian terdekat
  /// 2. Order paling lama (created_at paling awal)
  /// 3. Status selesai di bawah
  static List<FirestoreOrder> sortBySchedule(List<FirestoreOrder> orders) {
    final sorted = List<FirestoreOrder>.from(orders);
    sorted.sort(compare);
    return sorted;
  }

  static int compare(FirestoreOrder a, FirestoreOrder b) {
    final aDone = a.status == OrderService.statusSelesai;
    final bDone = b.status == OrderService.statusSelesai;
    if (aDone != bDone) return aDone ? 1 : -1;

    final aScheduled = OrderScheduleUtils.hasScheduledService(a);
    final bScheduled = OrderScheduleUtils.hasScheduledService(b);
    if (aScheduled != bScheduled) return aScheduled ? -1 : 1;

    final scheduleCmp = OrderScheduleUtils.effectiveScheduleForQueue(a)
        .compareTo(OrderScheduleUtils.effectiveScheduleForQueue(b));
    if (scheduleCmp != 0) return scheduleCmp;

    final aCreated = a.createdAt ?? DateTime(0);
    final bCreated = b.createdAt ?? DateTime(0);
    final createdCmp = aCreated.compareTo(bCreated);
    if (createdCmp != 0) return createdCmp;

    return a.id.compareTo(b.id);
  }
}
