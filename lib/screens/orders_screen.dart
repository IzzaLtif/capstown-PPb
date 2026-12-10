import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../providers/coffee_supply_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/order_card.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CoffeeSupplyProvider>();
    final orders = provider.filteredOrders;
    final textTheme = Theme.of(context).textTheme;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          title: Text(
            'Pesanan Saya',
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppTheme.espressoDark,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Semua'),
                    selected: provider.selectedOrderFilter == null,
                    onSelected: (_) => provider.setOrderFilter(null),
                  ),
                  ChoiceChip(
                    label: const Text('Diproses'),
                    selected:
                        provider.selectedOrderFilter == OrderStatus.diproses,
                    onSelected: (_) =>
                        provider.setOrderFilter(OrderStatus.diproses),
                  ),
                  ChoiceChip(
                    label: const Text('Dikirim'),
                    selected:
                        provider.selectedOrderFilter == OrderStatus.dikirim,
                    onSelected: (_) =>
                        provider.setOrderFilter(OrderStatus.dikirim),
                  ),
                  ChoiceChip(
                    label: const Text('Selesai'),
                    selected:
                        provider.selectedOrderFilter == OrderStatus.selesai,
                    onSelected: (_) =>
                        provider.setOrderFilter(OrderStatus.selesai),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (orders.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.receipt_long_outlined,
                          size: 48,
                          color: AppTheme.mutedText,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Belum ada pesanan di kategori ini',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Pesanan yang baru Anda checkout akan muncul di sini.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppTheme.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...orders.map(
                  (order) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: OrderCard(order: order),
                  ),
                ),
            ]),
          ),
        ),
      ],
    );
  }
}
