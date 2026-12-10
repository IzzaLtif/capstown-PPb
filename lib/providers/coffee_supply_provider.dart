import 'package:flutter/foundation.dart';

import '../data/coffee_seed_data.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/product.dart';

class CoffeeSupplyProvider extends ChangeNotifier {
  final List<CoffeeProduct> _products = List.of(CoffeeSeedData.initialProducts);
  final List<CartItem> _cart = [];
  final List<CoffeeOrder> _orders = List.of(CoffeeSeedData.initialOrders);

  int _selectedNavIndex = 0;
  String _searchQuery = '';
  ProductCategory? _selectedCategory;
  String? _selectedRoastFilter;
  OrderStatus? _selectedOrderFilter;
  int _orderSequence = 4;

  int get selectedNavIndex => _selectedNavIndex;
  String get searchQuery => _searchQuery;
  ProductCategory? get selectedCategory => _selectedCategory;
  String? get selectedRoastFilter => _selectedRoastFilter;
  OrderStatus? get selectedOrderFilter => _selectedOrderFilter;

  List<CoffeeProduct> get allProducts => List.unmodifiable(_products);

  List<CoffeeProduct> get featuredProducts =>
      _products.where((p) => p.isFeatured).toList(growable: false);

  List<CoffeeProduct> get filteredProducts {
    final normalizedQuery = _searchQuery.trim().toLowerCase();
    return _products.where((product) {
      if (_selectedCategory != null && product.category != _selectedCategory) {
        return false;
      }
      if (_selectedRoastFilter != null &&
          !product.availableRoasts.contains(_selectedRoastFilter)) {
        return false;
      }
      if (normalizedQuery.isNotEmpty) {
        final searchable =
            '${product.name} ${product.origin} ${product.grade} ${product.availableRoasts.join(' ')}'
                .toLowerCase();
        if (!searchable.contains(normalizedQuery)) {
          return false;
        }
      }
      return true;
    }).toList(growable: false);
  }

  List<CartItem> get cartItems => List.unmodifiable(_cart);

  int get totalCartItemsCount =>
      _cart.fold(0, (sum, item) => sum + item.packCount);

  int get totalCartKg => _cart.fold(0, (sum, item) => sum + item.totalKg);

  int get totalCartPrice => _cart.fold(0, (sum, item) => sum + item.subtotal);

  List<CoffeeOrder> get filteredOrders {
    if (_selectedOrderFilter == null) {
      return List.unmodifiable(_orders);
    }
    return _orders
        .where((o) => o.status == _selectedOrderFilter)
        .toList(growable: false);
  }

  void setNavIndex(int index) {
    if (index == _selectedNavIndex) return;
    _selectedNavIndex = index;
    notifyListeners();
  }

  void openCatalogWithCategory(ProductCategory? category) {
    _selectedCategory = category;
    _selectedNavIndex = 1;
    notifyListeners();
  }

  void openCatalogWithSearch(String query) {
    _searchQuery = query;
    _selectedNavIndex = 1;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategoryFilter(ProductCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setRoastFilter(String? roast) {
    _selectedRoastFilter = roast;
    notifyListeners();
  }

  void clearCatalogFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _selectedRoastFilter = null;
    notifyListeners();
  }

  void setOrderFilter(OrderStatus? status) {
    _selectedOrderFilter = status;
    notifyListeners();
  }

  void addToCart({
    required CoffeeProduct product,
    required String roast,
    required int packSizeKg,
    required int packCount,
  }) {
    if (packCount <= 0) return;
    final key = '${product.id}__${roast}__$packSizeKg';
    final existingIndex = _cart.indexWhere((item) => item.key == key);
    if (existingIndex >= 0) {
      final existing = _cart[existingIndex];
      _cart[existingIndex] = existing.copyWith(
        packCount: existing.packCount + packCount,
      );
    } else {
      _cart.add(
        CartItem(
          product: product,
          roast: roast,
          packSizeKg: packSizeKg,
          packCount: packCount,
        ),
      );
    }
    notifyListeners();
  }

  void updateCartPackCount(String itemKey, int newPackCount) {
    final index = _cart.indexWhere((item) => item.key == itemKey);
    if (index < 0) return;
    if (newPackCount <= 0) {
      _cart.removeAt(index);
    } else {
      _cart[index] = _cart[index].copyWith(packCount: newPackCount);
    }
    notifyListeners();
  }

  void removeFromCart(String itemKey) {
    _cart.removeWhere((item) => item.key == itemKey);
    notifyListeners();
  }

  CoffeeOrder? checkout({
    required String recipientName,
    required String shippingAddress,
    required String notes,
  }) {
    if (_cart.isEmpty) return null;

    final now = DateTime.now();
    final seq = _orderSequence.toString().padLeft(4, '0');
    _orderSequence++;
    final orderId =
        'ORD-${now.year % 100}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-$seq';
    final dateLabel =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';

    final summaries = _cart
        .map(
          (item) => OrderLineSummary(
            productName: item.product.name,
            roast: item.roast,
            totalKg: item.totalKg,
            subtotal: item.subtotal,
          ),
        )
        .toList(growable: false);

    final newOrder = CoffeeOrder(
      id: orderId,
      createdDateLabel: dateLabel,
      recipientName: recipientName.trim(),
      shippingAddress: shippingAddress.trim(),
      notes: notes.trim(),
      items: summaries,
      totalKg: totalCartKg,
      totalPrice: totalCartPrice,
      status: OrderStatus.diproses,
      currentStepIndex: 2,
    );

    _orders.insert(0, newOrder);
    _cart.clear();
    _selectedOrderFilter = null;
    _selectedNavIndex = 3;
    notifyListeners();
    return newOrder;
  }
}
