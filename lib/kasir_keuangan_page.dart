import 'package:flutter/material.dart';

import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';
import 'models/firestore_order.dart';
import 'models/order_notification_event.dart';
import 'price_format.dart';
import 'services/order_notification_hub.dart';
import 'services/order_service.dart';
import 'widgets/order_notification_listener.dart';

class KasirKeuanganPage extends StatefulWidget {
  const KasirKeuanganPage({super.key});

  @override
  State<KasirKeuanganPage> createState() => _KasirKeuanganPageState();
}

class _KasirKeuanganPageState extends State<KasirKeuanganPage> {
  int selectedIndex = 0;

  final List<String> filterList = [
    'Hari Ini',
    'Kemarin',
    '7 Hari Terakhir',
    '30 Hari Terakhir',
  ];

  @override
  void initState() {
    super.initState();
    OrderNotificationHub.instance.ensureListening();
  }

  @override
  Widget build(BuildContext context) {
    return OrderNotificationListener(
      audience: NotificationAudience.kasir,
      child: Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: MangkokUi.appBar(title: 'Keuangan'),
      body: MangkokUi.bodyGradient(
        child: StreamBuilder<List<FirestoreOrder>>(
          stream: OrderService.streamOrders(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Gagal memuat data keuangan.',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: MangkokBrandColors.cream.withValues(alpha: 0.7),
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

            final filtered = OrderService.filterByDateRange(
              snapshot.data!,
              selectedIndex,
            );
            final summary = OrderService.buildSalesSummary(filtered);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 54,
                  child: ListView.separated(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    scrollDirection: Axis.horizontal,
                    itemCount: filterList.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final selected = selectedIndex == index;
                      return InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => setState(() => selectedIndex = index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: selected
                                  ? MangkokBrandColors.orange
                                  : MangkokBrandColors.cream
                                      .withValues(alpha: 0.2),
                            ),
                            color: selected
                                ? MangkokBrandColors.orange
                                    .withValues(alpha: 0.18)
                                : MangkokBrandColors.card.withValues(alpha: 0.6),
                          ),
                          child: Text(
                            filterList[index],
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: selected
                                  ? MangkokBrandColors.cream
                                  : MangkokBrandColors.cream
                                      .withValues(alpha: 0.55),
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _summaryCards(summary),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                  child: Text(
                    'Menu terlaris',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: MangkokBrandColors.cream.withValues(alpha: 0.9),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _tableHeader(),
                ),
                Divider(
                  height: 1,
                  color: MangkokBrandColors.orange.withValues(alpha: 0.12),
                ),
                Expanded(
                  child: summary.menuRows.isEmpty
                      ? Center(
                          child: Text(
                            'Belum ada penjualan pada periode ini',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: MangkokBrandColors.cream
                                  .withValues(alpha: 0.45),
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.only(bottom: 24),
                          itemCount: summary.menuRows.length,
                          separatorBuilder: (_, __) => Divider(
                            height: 1,
                            color: MangkokBrandColors.cream
                                .withValues(alpha: 0.08),
                          ),
                          itemBuilder: (context, index) {
                            final item = summary.menuRows[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 36,
                                    child: Text(
                                      '${index + 1}',
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        color: MangkokBrandColors.cream,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        color: MangkokBrandColors.cream,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 72,
                                    child: Text(
                                      '${item.qty}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontWeight: FontWeight.w600,
                                        color: MangkokBrandColors.cream,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 100,
                                    child: Text(
                                      PriceFormat.rupiah(item.revenue),
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontWeight: FontWeight.w600,
                                        color: MangkokBrandColors.yellow,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    ),
    );
  }

  Widget _summaryCards(SalesSummary summary) {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            label: 'Total penjualan',
            value: PriceFormat.rupiah(summary.totalRevenue),
            icon: Icons.payments_rounded,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _statCard(
            label: 'Jumlah pesanan',
            value: '${summary.orderCount}',
            icon: Icons.receipt_long_rounded,
          ),
        ),
      ],
    );
  }

  Widget _statCard({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MangkokBrandColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: MangkokBrandColors.orange.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: MangkokBrandColors.orange, size: 22),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              color: MangkokBrandColors.cream.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: MangkokBrandColors.yellow,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tableHeader() {
    return Row(
      children: [
        SizedBox(
          width: 36,
          child: Text(
            'No',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: MangkokBrandColors.cream.withValues(alpha: 0.45),
            ),
          ),
        ),
        Expanded(
          child: Text(
            'Nama menu',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: MangkokBrandColors.cream.withValues(alpha: 0.45),
            ),
          ),
        ),
        SizedBox(
          width: 72,
          child: Text(
            'Qty',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: MangkokBrandColors.cream.withValues(alpha: 0.45),
            ),
          ),
        ),
        SizedBox(
          width: 100,
          child: Text(
            'Nominal',
            textAlign: TextAlign.right,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: MangkokBrandColors.cream.withValues(alpha: 0.45),
            ),
          ),
        ),
      ],
    );
  }
}
