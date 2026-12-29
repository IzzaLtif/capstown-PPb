import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/coffee_supply_provider.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';
import '../widgets/quantity_stepper.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  final CoffeeProduct product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late String _selectedRoast;
  late int _selectedPackSizeKg;
  int _packCount = 1;

  @override
  void initState() {
    super.initState();
    _selectedRoast = widget.product.availableRoasts.first;
    _selectedPackSizeKg = widget.product.availablePackSizesKg.first;
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final textTheme = Theme.of(context).textTheme;
    final totalKg = _selectedPackSizeKg * _packCount;
    final estimatedPrice = product.pricePerKg * totalKg;

    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 28,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.cardSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.warmBorder),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: AppTheme.creamBackground,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppTheme.warmBorder),
                          ),
                          child: const Icon(
                            Icons.coffee_rounded,
                            size: 44,
                            color: AppTheme.espresso,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          product.grade,
                          style: textTheme.labelLarge?.copyWith(
                            color: AppTheme.espresso,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      Text(
                        product.name,
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.espressoDark,
                        ),
                      ),
                      Chip(
                        label: Text(_selectedRoast),
                        backgroundColor: AppTheme.crema.withValues(alpha: 0.22),
                        side: BorderSide.none,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: AppTheme.mutedText,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Asal: ${product.origin}',
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppTheme.mutedText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      Text(
                        '${formatRupiah(product.pricePerKg)} / kg',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.espresso,
                        ),
                      ),
                      Text(
                        'Stok: ${product.stockKg} kg',
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.mutedText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    product.description,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppTheme.espressoDark,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Pilih Roast',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: product.availableRoasts.map((roast) {
                      return ChoiceChip(
                        label: Text(roast),
                        selected: _selectedRoast == roast,
                        onSelected: (_) =>
                            setState(() => _selectedRoast = roast),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Ukuran Kemasan',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: product.availablePackSizesKg.map((packKg) {
                      return ChoiceChip(
                        label: Text('$packKg kg'),
                        selected: _selectedPackSizeKg == packKg,
                        onSelected: (_) =>
                            setState(() => _selectedPackSizeKg = packKg),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Jumlah Kemasan',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Total berat: $totalKg kg',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppTheme.mutedText,
                            ),
                          ),
                        ],
                      ),
                      QuantityStepper(
                        valueLabel: '$_packCount pak',
                        canDecrement: _packCount > 1,
                        onDecrement: () {
                          if (_packCount > 1) {
                            setState(() => _packCount--);
                          }
                        },
                        onIncrement: () {
                          setState(() => _packCount++);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Estimasi Subtotal',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Flexible(
                            child: Text(
                              formatRupiah(estimatedPrice),
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppTheme.espresso,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        final provider = context.read<CoffeeSupplyProvider>();
                        provider.addToCart(
                          product: product,
                          roast: _selectedRoast,
                          packSizeKg: _selectedPackSizeKg,
                          packCount: _packCount,
                        );
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                '${product.name} ($totalKg kg) ditambahkan ke keranjang.',
                              ),
                              action: SnackBarAction(
                                label: 'Lihat Keranjang',
                                onPressed: () => provider.setNavIndex(2),
                              ),
                            ),
                          );
                      },
                      icon: const Icon(Icons.shopping_cart_checkout),
                      label: const Text('Tambah ke Keranjang'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
