import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/coffee_supply_provider.dart';
import '../screens/account_screen.dart';
import '../screens/cart_screen.dart';
import '../screens/catalog_screen.dart';
import '../screens/home_screen.dart';
import '../screens/orders_screen.dart';

class ResponsiveShell extends StatelessWidget {
  const ResponsiveShell({super.key});

  static const List<Widget> _screens = [
    HomeScreen(),
    CatalogScreen(),
    CartScreen(),
    OrdersScreen(),
    AccountScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CoffeeSupplyProvider>();
    final selectedIndex = provider.selectedNavIndex;
    final cartCount = provider.totalCartItemsCount;
    final pendingCount = provider.pendingSyncCount;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 600;

    Widget cartIcon(bool selected) {
      final icon = Icon(
        selected ? Icons.shopping_cart : Icons.shopping_cart_outlined,
      );
      if (cartCount <= 0) return icon;
      return Badge(
        label: Text('$cartCount'),
        child: icon,
      );
    }

    Widget ordersIcon(bool selected) {
      final icon = Icon(
        selected ? Icons.receipt_long : Icons.receipt_long_outlined,
      );
      if (pendingCount <= 0) return icon;
      return Badge(
        label: Text('$pendingCount'),
        backgroundColor: Colors.orange.shade700,
        child: icon,
      );
    }

    final body = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: IndexedStack(
          index: selectedIndex,
          children: _screens,
        ),
      ),
    );

    if (isWide) {
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: selectedIndex,
                onDestinationSelected: provider.setNavIndex,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  const NavigationRailDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home),
                    label: Text('Beranda'),
                  ),
                  const NavigationRailDestination(
                    icon: Icon(Icons.grid_view_outlined),
                    selectedIcon: Icon(Icons.grid_view_rounded),
                    label: Text('Katalog'),
                  ),
                  NavigationRailDestination(
                    icon: cartIcon(false),
                    selectedIcon: cartIcon(true),
                    label: const Text('Keranjang'),
                  ),
                  NavigationRailDestination(
                    icon: ordersIcon(false),
                    selectedIcon: ordersIcon(true),
                    label: const Text('Pesanan'),
                  ),
                  const NavigationRailDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon: Icon(Icons.person),
                    label: Text('Akun'),
                  ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: body),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(child: body),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: provider.setNavIndex,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          const NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Katalog',
          ),
          NavigationDestination(
            icon: cartIcon(false),
            selectedIcon: cartIcon(true),
            label: 'Keranjang',
          ),
          NavigationDestination(
            icon: ordersIcon(false),
            selectedIcon: ordersIcon(true),
            label: 'Pesanan',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Akun',
          ),
        ],
      ),
    );
  }
}
