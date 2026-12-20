import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/auth_provider.dart';
import '../providers/coffee_supply_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/failure_banner.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _submitSearch(BuildContext context, String value) {
    context.read<CoffeeSupplyProvider>().openCatalogWithSearch(value.trim());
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

  IconData _categoryIcon(ProductCategory category) {
    switch (category) {
      case ProductCategory.bijiKopi:
        return Icons.coffee_outlined;
      case ProductCategory.roasted:
        return Icons.local_fire_department_outlined;
      case ProductCategory.bubuk:
        return Icons.grain_outlined;
      case ProductCategory.equipment:
        return Icons.coffee_maker_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CoffeeSupplyProvider>();
    final auth = context.watch<AuthProvider>();
    final featured = provider.featuredProducts;
    final textTheme = Theme.of(context).textTheme;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          title: Row(
            children: [
              const Icon(Icons.coffee_rounded, color: AppTheme.espresso),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Coffee Supply',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.espressoDark,
                  ),
                ),
              ),
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              if (provider.lastFailure != null) ...[
                FailureBanner(
                  failure: provider.lastFailure!,
                  onRetry: auth.session == null
                      ? null
                      : () => provider.syncWithServer(auth.session!.token),
                  onRelogin: () => auth.logout(reason: provider.lastFailure),
                  onDismiss: provider.clearFailure,
                ),
                const SizedBox(height: 14),
              ],
              TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (value) => _submitSearch(context, value),
                decoration: InputDecoration(
                  hintText: 'Cari kopi, origin, atau roast...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.arrow_forward_rounded),
                    tooltip: 'Cari di Katalog',
                    onPressed: () =>
                        _submitSearch(context, _searchController.text),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.espresso,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kopi Berkualitas Untuk Bisnis Anda',
                      style: textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Supplier kopi terpercaya untuk coffee shop, kafe, dan reseller dengan harga grosir transparan.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppTheme.creamBackground.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => provider.openCatalogWithCategory(null),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.crema,
                        foregroundColor: AppTheme.espressoDark,
                      ),
                      child: const Text(
                        'Lihat Katalog',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Kategori',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => provider.openCatalogWithCategory(null),
                    child: const Text('Lihat semua'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ProductCategory.values.map((category) {
                  return ActionChip(
                    avatar: Icon(
                      _categoryIcon(category),
                      size: 18,
                      color: AppTheme.espresso,
                    ),
                    label: Text(category.label),
                    backgroundColor: AppTheme.cardSurface,
                    side: const BorderSide(color: AppTheme.warmBorder),
                    onPressed: () => provider.openCatalogWithCategory(category),
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Produk Unggulan',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => provider.openCatalogWithCategory(null),
                    child: const Text('Lihat semua'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isTwoCol = constraints.maxWidth >= 640;
                  if (!isTwoCol) {
                    return Column(
                      children: featured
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
                    children: featured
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
