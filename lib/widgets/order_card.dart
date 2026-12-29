import 'package:flutter/material.dart';

import '../models/order.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    required this.onDelete,
  });

  final CoffeeOrder order;
  final VoidCallback onDelete;

  static const List<String> _steps = [
    'Dibuat',
    'Diverifikasi',
    'Diproses',
    'Dikirim',
    'Selesai',
  ];

  Color _statusBgColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.diproses:
        return AppTheme.crema.withValues(alpha: 0.22);
      case OrderStatus.dikirim:
        return Colors.blue.withValues(alpha: 0.14);
      case OrderStatus.selesai:
        return Colors.green.withValues(alpha: 0.14);
      case OrderStatus.dibatalkan:
        return Colors.red.withValues(alpha: 0.12);
    }
  }

  Color _statusTextColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.diproses:
        return AppTheme.espresso;
      case OrderStatus.dikirim:
        return Colors.blue.shade800;
      case OrderStatus.selesai:
        return Colors.green.shade800;
      case OrderStatus.dibatalkan:
        return Colors.red.shade800;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final itemsSummary = order.items
        .map((item) => '${item.productName} (${item.roast}) ${item.totalKg} kg')
        .join(', ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Text(
                  '#${order.id}',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.espressoDark,
                  ),
                ),
                Text(
                  order.createdDateLabel,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppTheme.mutedText,
                  ),
                ),
              ],
            ),
            if (order.isPendingSync) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade300),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cloud_upload_outlined,
                      size: 14,
                      color: Colors.orange.shade800,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Tersimpan offline · Menunggu sinkronisasi',
                      style: textTheme.labelSmall?.copyWith(
                        color: Colors.orange.shade900,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              itemsSummary,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Penerima: ${order.recipientName}',
              style: textTheme.bodySmall?.copyWith(color: AppTheme.mutedText),
            ),
            Text(
              'Alamat: ${order.shippingAddress}',
              style: textTheme.bodySmall?.copyWith(color: AppTheme.mutedText),
            ),
            if (order.locationLabel.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  'Titik GPS: ${order.locationLabel}',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppTheme.espresso,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            if (order.attachmentName.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  'Lampiran: ${order.attachmentName}',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppTheme.espresso,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            if (order.notes.isNotEmpty)
              Text(
                'Catatan: ${order.notes}',
                style: textTheme.bodySmall?.copyWith(
                  color: AppTheme.mutedText,
                  fontStyle: FontStyle.italic,
                ),
              ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total ${order.totalKg} kg',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppTheme.mutedText,
                      ),
                    ),
                    Text(
                      formatRupiah(order.totalPrice),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.espresso,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _statusBgColor(order.status),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        order.status.label,
                        style: textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: _statusTextColor(order.status),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline_rounded),
                      color: Colors.red.shade700,
                      tooltip: 'Hapus pesanan',
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(_steps.length, (index) {
                final isCompleted = index <= order.currentStepIndex;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isCompleted
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      size: 16,
                      color: isCompleted
                          ? AppTheme.espresso
                          : AppTheme.warmBorder,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _steps[index],
                      style: textTheme.labelSmall?.copyWith(
                        fontWeight:
                            isCompleted ? FontWeight.w700 : FontWeight.w400,
                        color: isCompleted
                            ? AppTheme.espressoDark
                            : AppTheme.mutedText,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
