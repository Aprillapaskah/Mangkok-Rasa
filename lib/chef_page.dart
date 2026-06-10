import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'login.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';
import 'models/firestore_order.dart';
import 'models/order_notification_event.dart';
import 'services/order_notification_hub.dart';
import 'services/chef_push_notification_service.dart';
import 'services/order_service.dart';
import 'utils/order_schedule_utils.dart';
import 'utils/order_queue_sort_utils.dart';
import 'widgets/chef_schedule_toast.dart';
import 'widgets/notification_bell_button.dart';
import 'widgets/order_card.dart';
import 'widgets/order_notification_listener.dart';
import 'widgets/order_status_filter_bar.dart';
import 'widgets/order_type_filter_bar.dart';

class ChefPage extends StatefulWidget {
  const ChefPage({super.key});

  @override
  State<ChefPage> createState() => _ChefPageState();
}

class _ChefPageState extends State<ChefPage> {
  int _tabIndex = 0;
  int _statusIndex = 0;
  Timer? _scheduleTimer;
  final Set<String> _toastShownForOrder = {};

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
    OrderNotificationHub.instance.clearChefBadge();
    ChefPushNotificationService.instance.activateForChef();
    _scheduleTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) {
        if (mounted) setState(() {});
      },
    );
  }

  @override
  void dispose() {
    _scheduleTimer?.cancel();
    super.dispose();
  }

  Map<String, int> _countByStatus(List<FirestoreOrder> orders) {
    final counts = {for (final s in OrderService.allStatuses) s: 0};

    for (final order in orders) {
      counts[order.status] = (counts[order.status] ?? 0) + 1;
    }

    return counts;
  }

  List<FirestoreOrder> _filterOrders(List<FirestoreOrder> orders) {
    final filtered = orders
        .where((order) => order.status == _selectedStatus)
        .toList(growable: false);
    return OrderQueueSortUtils.sortBySchedule(filtered);
  }

  List<FirestoreOrder> _urgentOrders(List<FirestoreOrder> orders) {
    return orders
        .where(
          (o) =>
              OrderScheduleUtils.needsUrgentPrep(o) ||
              OrderScheduleUtils.isPastScheduled(o),
        )
        .toList();
  }

  void _maybeShowScheduleToasts(List<FirestoreOrder> urgent) {
    for (final order in urgent) {
      if (!OrderScheduleUtils.needsUrgentPrep(order)) continue;
      if (_toastShownForOrder.contains(order.id)) continue;
      _toastShownForOrder.add(order.id);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ChefScheduleToast.show(context, order);
      });
    }
  }

  Future<void> _logout() async {
    await ChefPushNotificationService.instance.deactivateForChef();
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginAsPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return OrderNotificationListener(
      audience: NotificationAudience.chef,
      child: Scaffold(
        backgroundColor: MangkokBrandColors.black,
        appBar: AppBar(
          backgroundColor: MangkokBrandColors.surface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          foregroundColor: MangkokBrandColors.cream,
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            color: MangkokBrandColors.cream,
            tooltip: 'Kembali ke menu utama',
            onPressed: _logout,
          ),
          title: ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [
                MangkokBrandColors.cream,
                MangkokBrandColors.orange,
              ],
            ).createShader(bounds),
            child: const Text(
              'Dapur',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          actions: [
            HubNotificationBadge(
              countSelector: (hub) => hub.chefBadgeCount,
              onClear: OrderNotificationHub.instance.clearChefBadge,
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(
              height: 1,
              color: MangkokBrandColors.orange.withValues(alpha: 0.15),
            ),
          ),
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
                      return _messageView(
                        icon: Icons.error_outline_rounded,
                        text: 'Gagal memuat pesanan.',
                      );
                    }

                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: MangkokBrandColors.orange,
                        ),
                      );
                    }

                    final allOrders = snapshot.data!;
                    final urgentAll = _urgentOrders(allOrders);
                    _maybeShowScheduleToasts(urgentAll);

                    final counts = _countByStatus(allOrders);
                    final filtered = _filterOrders(allOrders);
                    final urgentFiltered = _urgentOrders(filtered);

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 6),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              Icon(
                                Icons.local_fire_department_rounded,
                                size: 18,
                                color: MangkokBrandColors.orange
                                    .withValues(alpha: 0.9),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Antrian pesanan',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: MangkokBrandColors.cream
                                      .withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (urgentAll.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16),
                            child: _ScheduleAlertBanner(
                              count: urgentAll.length,
                              visibleInTab: urgentFiltered.length,
                              tabName: _selectedStatus,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        OrderStatusFilterBar(
                          selectedIndex: _statusIndex,
                          counts: counts,
                          onSelected: (index) =>
                              setState(() => _statusIndex = index),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: filtered.isEmpty
                              ? _messageView(
                                  icon: Icons.inbox_rounded,
                                  text: 'Tidak ada pesanan "$_selectedStatus"',
                                )
                              : ListView.builder(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 0, 16, 24),
                                  itemCount: filtered.length,
                                  itemBuilder: (context, index) {
                                    final order = filtered[index];

                                    return OrderCard(
                                      key: ValueKey(order.id),
                                      order: order,
                                      showCustomer: true,
                                      showScheduleUrgent: true,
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

  Widget _messageView({required IconData icon, required String text}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 52,
              color: MangkokBrandColors.cream.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 14),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                color: MangkokBrandColors.cream.withValues(alpha: 0.55),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScheduleAlertBanner extends StatelessWidget {
  const _ScheduleAlertBanner({
    required this.count,
    required this.visibleInTab,
    required this.tabName,
  });

  final int count;
  final int visibleInTab;
  final String tabName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            MangkokBrandColors.orangeDeep.withValues(alpha: 0.5),
            MangkokBrandColors.card.withValues(alpha: 0.92),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: MangkokBrandColors.orange.withValues(alpha: 0.65),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.schedule_rounded,
            color: MangkokBrandColors.yellow,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              count == 1
                  ? '1 pesanan perlu segera dibuat (≤15 menit sebelum jadwal ambil/reservasi).'
                  : '$count pesanan perlu segera dibuat (≤15 menit sebelum jadwal).'
                      '${visibleInTab == 0 ? ' Lihat tab lain untuk detail.' : visibleInTab < count ? ' ($visibleInTab di tab "$tabName").' : ''}',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                height: 1.35,
                fontWeight: FontWeight.w600,
                color: MangkokBrandColors.cream,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
