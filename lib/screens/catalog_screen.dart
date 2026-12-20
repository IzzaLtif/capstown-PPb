import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/coffee_supply_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController _searchController = TextEditingController();

  static const List<String> _roastFilters = [
    'Green Bean',
    'Light',
    'Medium',
    'Dark',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetail(BuildContext context, CoffeeProduct product) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailScreen(product: product),
      ),
    );
  }

  void _quickAdd(BuildContext context, CoffeeProduct product) {
    final provider = context.read<CoffeeSupplyProvider>();
    final defaultRoast = product.availableRoasts.first;
    final defaultPack = product.availablePackSizesKg.first;
    provider.addToCart(
      product: product,
      roast: defaultRoast,
      packSizeKg: defaultPack,
      packCount: 1,
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${product.name} ($defaultRoast · $defaultPack kg) ditambahkan ke keranjang.',
          ),
          action: SnackBarAction(
            label: 'Keranjang',
            onPressed: () => provider.setNavIndex(2),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CoffeeSupplyProvider>();
    if (_searchController.text != provider.searchQuery) {
      _searchController.value = TextEditingValue(
        text: provider.searchQuery,
        selection: TextSelection.collapsed(offset: provider.searchQuery.length),
      );
    }

    final products = provider.filteredProducts;
    final textTheme = Theme.of(context).textTheme;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          title: Text(
            'Katalog Produk',
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppTheme.espressoDark,
            ),
          ),
          actions: [
            if (provider.searchQuery.isNotEmpty ||
                provider.selectedCategory != null ||
                provider.selectedRoastFilter != null)
              TextButton(
                onPressed: provider.clearCatalogFilters,
                child: const Text('Reset'),
              ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              TextField(
                controller: _searchController,
                onChanged: provider.setSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Cari produk kopi, asal, atau grade...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: provider.searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          tooltip: 'Hapus pencarian',
                          onPressed: () => provider.setSearchQuery(''),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Semua'),
                    selected: provider.selectedCategory == null,
                    onSelected: (_) => provider.setCategoryFilter(null),
                  ),
                  ...ProductCategory.values.map(
                    (cat) => ChoiceChip(
                      label: Text(cat.label),
                      selected: provider.selectedCategory == cat,
                      onSelected: (_) => provider.setCategoryFilter(
                        provider.selectedCategory == cat ? null : cat,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _roastFilters.map((roast) {
                  final selected = provider.selectedRoastFilter == roast;
                  return FilterChip(
                    label: Text(roast),
                    selected: selected,
                    onSelected: (_) =>
                        provider.setRoastFilter(selected ? null : roast),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              if (products.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.search_off_rounded,
                          size: 48,
                          color: AppTheme.mutedText,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Produk tidak ditemukan',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Coba ubah kata kunci atau reset filter kategori dan roast.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppTheme.mutedText,
                          ),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed: provider.clearCatalogFilters,
                          child: const Text('Reset Filter'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isTwoCol = constraints.maxWidth >= 640;
                    if (!isTwoCol) {
                      return Column(
                        children: products
                            .map(
                              (product) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: ProductCard(
                                  product: product,
                                  onTap: () => _openDetail(context, product),
                                  onQuickAdd: () => _quickAdd(context, product),
                                ),
                              ),
                            )
                            .toList(),
                      );
                    }
                    const spacing = 12.0;
                    final itemWidth = (constraints.maxWidth - spacing) / 2;
                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: products
                          .map(
                            (product) => SizedBox(
                              width: itemWidth,
                              child: ProductCard(
                                product: product,
                                onTap: () => _openDetail(context, product),
                                onQuickAdd: () => _quickAdd(context, product),
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
            ]),
          ),
        ),
      ],
    );
  }
}
