import 'package:flutter/foundation.dart';

import '../core/app_failure.dart';
import '../data/coffee_seed_data.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/pending_operation.dart';
import '../models/product.dart';
import '../services/local_storage_service.dart';
import '../services/rest_api_service.dart';

class CheckoutResult {
  const CheckoutResult({
    this.order,
    this.savedOffline = false,
    this.failure,
  });

  final CoffeeOrder? order;
  final bool savedOffline;
  final AppFailure? failure;

  bool get isSuccess => order != null;
}

class CoffeeSupplyProvider extends ChangeNotifier {
  CoffeeSupplyProvider({
    required RestApiService apiService,
    required LocalStorageService localStorage,
  })  : _apiService = apiService,
        _localStorage = localStorage;

  final RestApiService _apiService;
  final LocalStorageService _localStorage;

  List<CoffeeProduct> _products = List.of(CoffeeSeedData.fallbackProducts);
  final List<CartItem> _cart = [];
  List<CoffeeOrder> _orders = [];
  List<PendingOperation> _pendingOps = [];

  int _selectedNavIndex = 0;
  String _searchQuery = '';
  ProductCategory? _selectedCategory;
  String? _selectedRoastFilter;
  OrderStatus? _selectedOrderFilter;
  int _orderSequence = 1;

  bool _isSyncing = false;
  AppFailure? _lastFailure;
  String? _loadedForToken;

  int get selectedNavIndex => _selectedNavIndex;
  String get searchQuery => _searchQuery;
  ProductCategory? get selectedCategory => _selectedCategory;
  String? get selectedRoastFilter => _selectedRoastFilter;
  OrderStatus? get selectedOrderFilter => _selectedOrderFilter;
  bool get isSyncing => _isSyncing;
  AppFailure? get lastFailure => _lastFailure;
  int get pendingSyncCount => _pendingOps.length;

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

  Future<void> initializeForSession(String? token) async {
    if (token == null || token.isEmpty) {
      _loadedForToken = null;
      _orders = [];
      _pendingOps = [];
      _cart.clear();
      _lastFailure = null;
      notifyListeners();
      return;
    }

    if (_loadedForToken == token) return;
    _loadedForToken = token;

    final cachedProducts = await _localStorage.loadProducts();
    if (cachedProducts.isNotEmpty) {
      _products = cachedProducts;
    }
    _orders = await _localStorage.loadOrders();
    _pendingOps = await _localStorage.loadPendingOperations();
    notifyListeners();

    await syncWithServer(token);
  }

  Future<void> syncWithServer(String token) async {
    if (_isSyncing) return;
    _isSyncing = true;
    notifyListeners();

    try {
      // 1. Proses antrean perubahan offline (outbox) terlebih dahulu.
      final remainingOps = <PendingOperation>[];
      for (var i = 0; i < _pendingOps.length; i++) {
        final op = _pendingOps[i];
        try {
          if (op.type == PendingOperationType.createOrder &&
              op.payload != null) {
            final order = CoffeeOrder.fromJson(op.payload!);
            await _apiService.createOrder(token: token, order: order);
          } else if (op.type == PendingOperationType.deleteOrder) {
            try {
              await _apiService.deleteOrder(token: token, orderId: op.orderId);
            } on AppFailure catch (e) {
              // Jika pesanan sudah tidak ada di server (404), anggap selesai.
              if (e.statusCode != 404) rethrow;
            }
          }
        } on AppFailure catch (e) {
          if (e.type == FailureType.network) {
            remainingOps.addAll(_pendingOps.sublist(i));
            _pendingOps = remainingOps;
            await _localStorage.savePendingOperations(_pendingOps);
            _lastFailure = e;
            _isSyncing = false;
            notifyListeners();
            return;
          }
          if (e.type == FailureType.sessionExpired) {
            _lastFailure = e;
            _isSyncing = false;
            notifyListeners();
            return;
          }
          // Jika data ditolak server (400), keluarkan dari antrean agar tidak macet selamanya.
          _lastFailure = e;
        }
      }

      _pendingOps = [];
      await _localStorage.savePendingOperations(_pendingOps);

      // 2. Muat produk dan pesanan terbaru dari server REST.
      final serverProducts = await _apiService.fetchProducts();
      if (serverProducts.isNotEmpty) {
        _products = serverProducts;
        await _localStorage.saveProducts(_products);
      }

      final serverOrders = await _apiService.fetchOrders(token: token);
      _orders = serverOrders;
      await _localStorage.saveOrders(_orders);

      _lastFailure = null;
    } on AppFailure catch (failure) {
      _lastFailure = failure;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  void clearFailure() {
    _lastFailure = null;
    notifyListeners();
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

  Future<CheckoutResult> checkout({
    required String token,
    required String recipientName,
    required String shippingAddress,
    required String notes,
  }) async {
    if (_cart.isEmpty) {
      return const CheckoutResult(
        failure: AppFailure(
          type: FailureType.validationOrRejected,
          message: 'Keranjang masih kosong.',
        ),
      );
    }

    final now = DateTime.now();
    final seq = _orderSequence.toString().padLeft(4, '0');
    _orderSequence++;
    final orderId =
        'ORD-${now.year % 100}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch % 1000}-$seq';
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

    final draftOrder = CoffeeOrder(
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
      isPendingSync: false,
    );

    try {
      final created = await _apiService.createOrder(
        token: token,
        order: draftOrder,
      );
      _orders = [created, ..._orders];
      await _localStorage.saveOrders(_orders);
      _cart.clear();
      _selectedOrderFilter = null;
      _selectedNavIndex = 3;
      _lastFailure = null;
      notifyListeners();
      return CheckoutResult(order: created);
    } on AppFailure catch (failure) {
      if (failure.type == FailureType.network) {
        final offlineOrder = draftOrder.copyWith(isPendingSync: true);
        _orders = [offlineOrder, ..._orders];
        _pendingOps = [
          ..._pendingOps,
          PendingOperation(
            id: 'op_${now.millisecondsSinceEpoch}',
            type: PendingOperationType.createOrder,
            orderId: offlineOrder.id,
            payload: draftOrder.toJson(),
          ),
        ];
        await _localStorage.saveOrders(_orders);
        await _localStorage.savePendingOperations(_pendingOps);
        _cart.clear();
        _selectedOrderFilter = null;
        _selectedNavIndex = 3;
        _lastFailure = failure;
        notifyListeners();
        return CheckoutResult(order: offlineOrder, savedOffline: true);
      }

      _lastFailure = failure;
      notifyListeners();
      return CheckoutResult(failure: failure);
    }
  }

  Future<AppFailure?> deleteOrder({
    required String token,
    required String orderId,
  }) async {
    try {
      await _apiService.deleteOrder(token: token, orderId: orderId);
      _orders = _orders.where((o) => o.id != orderId).toList();
      await _localStorage.saveOrders(_orders);
      _lastFailure = null;
      notifyListeners();
      return null;
    } on AppFailure catch (failure) {
      if (failure.type == FailureType.network) {
        final wasOfflineDraft = _pendingOps.any(
          (op) =>
              op.type == PendingOperationType.createOrder &&
              op.orderId == orderId,
        );
        if (wasOfflineDraft) {
          _pendingOps = _pendingOps
              .where((op) => op.orderId != orderId)
              .toList(growable: false);
        } else {
          _pendingOps = [
            ..._pendingOps,
            PendingOperation(
              id: 'del_${DateTime.now().millisecondsSinceEpoch}',
              type: PendingOperationType.deleteOrder,
              orderId: orderId,
            ),
          ];
        }
        _orders = _orders.where((o) => o.id != orderId).toList();
        await _localStorage.saveOrders(_orders);
        await _localStorage.savePendingOperations(_pendingOps);
        _lastFailure = failure;
        notifyListeners();
        return failure;
      }

      _lastFailure = failure;
      notifyListeners();
      return failure;
    }
  }
}
