import 'package:flutter/material.dart';
import 'reservasi.dart';
import 'models/firestore_order.dart';
import 'order_service.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';
import 'widgets/order_card.dart';

class PickupOrderPage extends StatefulWidget {
  const PickupOrderPage({super.key});

  @override
  State<PickupOrderPage> createState() => _PickupOrderPageState();
}

class _PickupOrderPageState extends State<PickupOrderPage> {
  final int _currentIndex = 1;
  int _selectedStatus = 0;

  final List<String> _status = ['Disiapkan', 'Siap', 'Akan Datang', 'Selesai'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: MangkokUi.appBar(title: 'Antrian ambil (kasir)'),
      body: MangkokUi.bodyGradient(
        child: Column(
          children: [
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: List.generate(_status.length, (index) {
                  final isActive = _selectedStatus == index;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedStatus = index;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isActive
                              ? MangkokBrandColors.orange.withValues(alpha: 0.35)
                              : MangkokBrandColors.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isActive
                                ? MangkokBrandColors.orange
                                : MangkokBrandColors.cream
                                    .withValues(alpha: 0.12),
                          ),
                        ),
                        child: Text(
                          _status[index],
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            color: isActive
                                ? MangkokBrandColors.cream
                                : MangkokBrandColors.cream
                                    .withValues(alpha: 0.55),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<List<FirestoreOrder>>(
                stream: OrderService.streamOrders(orderType: 'pickup'),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: MangkokBrandColors.orange,
                      ),
                    );
                  }

                  final orders = snapshot.data!
                      .where((o) => o.status == _status[_selectedStatus])
                      .toList();

                  if (orders.isEmpty) {
                    return Center(
                      child: Text(
                        'Tidak ada pesanan',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: MangkokBrandColors.cream.withValues(alpha: 0.45),
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: orders.length,
                    itemBuilder: (_, i) {
                      final order = orders[i];
                      return OrderCard(
                        order: order,
                        onStatusChanged: (status) {
                          OrderService.updateStatus(order.id, status);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        height: 64,
        backgroundColor: MangkokBrandColors.surface,
        indicatorColor: MangkokBrandColors.orange.withValues(alpha: 0.28),
        selectedIndex: _currentIndex,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (index) {
          if (index == _currentIndex) return;
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ReservasiPage()),
            );
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.event_seat_outlined),
            selectedIcon: Icon(Icons.event_seat_rounded),
            label: 'Reservasi',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_bag_outlined),
            selectedIcon: Icon(Icons.shopping_bag_rounded),
            label: 'Ambil',
          ),
        ],
      ),
    );
  }
}
