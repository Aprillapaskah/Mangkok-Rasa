import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';
import 'models/firestore_order.dart';
import 'services/customer_profile_service.dart';
import 'services/order_notification_hub.dart';
import 'services/order_service.dart';
import 'utils/customer_order_ownership_utils.dart';
import 'utils/order_queue_sort_utils.dart';
import 'widgets/customer_order_notification_scope.dart';
import 'widgets/order_card.dart';
import 'widgets/order_status_filter_bar.dart';
import 'widgets/order_type_filter_bar.dart';

/// Daftar pesanan pelanggan (hanya lihat, tanpa ubah status).
class CustomerPesananPage extends StatefulWidget {
  const CustomerPesananPage({super.key});

  @override
  State<CustomerPesananPage> createState() => _CustomerPesananPageState();
}

class _CustomerPesananPageState extends State<CustomerPesananPage> {
  int _tabIndex = 0;
  int _statusIndex = 0;
  CustomerProfile? _profile;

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

  @override
  void initState() {
    super.initState();
    OrderNotificationHub.instance.ensureListening();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await CustomerProfileService.fetchProfile();
    if (!mounted) return;
    setState(() => _profile = profile);
  }

  List<FirestoreOrder> _myOrders(List<FirestoreOrder> orders) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];
    return CustomerOrderOwnershipUtils.filterForUser(orders, user, _profile);
  }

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
  Widget build(BuildContext context) {
    return CustomerOrderNotificationScope(
      child: Scaffold(
        backgroundColor: MangkokBrandColors.black,
        appBar: MangkokUi.appBar(title: 'Pesanan saya'),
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

                    final mine = _myOrders(snapshot.data!);
                    final counts = _countByStatus(mine);
                    final filtered = _filterOrders(mine);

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
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Text(
                                      mine.isEmpty
                                          ? 'Belum ada pesanan. Pesan dari menu layanan.'
                                          : 'Tidak ada pesanan "$_selectedStatus"',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        color: MangkokBrandColors.cream
                                            .withValues(alpha: 0.5),
                                      ),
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
                                      key: ValueKey(order.id),
                                      order: order,
                                      showCustomer: false,
                                      showPaymentProof: true,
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
