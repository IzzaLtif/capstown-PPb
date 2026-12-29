import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_failure.dart';
import '../models/order.dart';
import '../providers/auth_provider.dart';
import '../providers/coffee_supply_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/failure_banner.dart';
import '../widgets/order_card.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    CoffeeSupplyProvider provider,
    AuthProvider auth,
    CoffeeOrder order,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Pesanan?'),
        content: Text(
          'Pesanan #${order.id} akan dihapus dari daftar pesanan Anda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final token = auth.session?.token;
    if (token == null) return;

    final failure = await provider.deleteOrder(token: token, orderId: order.id);
    if (!context.mounted) return;

    if (failure == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Pesanan #${order.id} dihapus dari server.')),
        );
    } else if (failure.type == FailureType.network) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Mode offline: Penghapusan #${order.id} dicatat dan akan disinkronkan.',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CoffeeSupplyProvider>();
    final auth = context.watch<AuthProvider>();
    final orders = provider.filteredOrders;
    final textTheme = Theme.of(context).textTheme;
    final token = auth.session?.token;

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
          actions: [
            IconButton(
              onPressed: provider.isSyncing || token == null
                  ? null
                  : () => provider.syncWithServer(token),
              icon: provider.isSyncing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync_rounded),
              tooltip: 'Sinkronkan dengan server',
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              if (provider.lastFailure != null) ...[
                FailureBanner(
                  failure: provider.lastFailure!,
                  onRetry: token == null
                      ? null
                      : () => provider.syncWithServer(token),
                  onRelogin: () => auth.logout(reason: provider.lastFailure),
                  onDismiss: provider.clearFailure,
                ),
                const SizedBox(height: 12),
              ],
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
                          'Belum ada pesanan',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Pesanan yang baru Anda checkout akan muncul dan tersimpan di sini.',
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
                    child: OrderCard(
                      order: order,
                      onDelete: () =>
                          _confirmDelete(context, provider, auth, order),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ],
    );
  }
}
