import 'dart:convert';

import 'package:coffee_supply_platform/core/app_failure.dart';
import 'package:coffee_supply_platform/models/order.dart';
import 'package:coffee_supply_platform/models/product.dart';
import 'package:coffee_supply_platform/providers/coffee_supply_provider.dart';
import 'package:coffee_supply_platform/services/local_storage_service.dart';
import 'package:coffee_supply_platform/services/rest_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('CoffeeSupplyProvider', () {
    test('filters catalog by category, roast, and search query', () {
      final provider = CoffeeSupplyProvider(
        apiService: RestApiService(
          client: MockClient((_) async => http.Response('{}', 200)),
        ),
        localStorage: LocalStorageService(),
      );

      expect(provider.allProducts.length, greaterThanOrEqualTo(4));

      provider.setCategoryFilter(ProductCategory.roasted);
      expect(
        provider.filteredProducts
            .every((p) => p.category == ProductCategory.roasted),
        isTrue,
      );

      provider.clearCatalogFilters();
      provider.setRoastFilter('Green Bean');
      expect(
        provider.filteredProducts
            .every((p) => p.availableRoasts.contains('Green Bean')),
        isTrue,
      );

      provider.clearCatalogFilters();
      provider.setSearchQuery('kintamani');
      expect(provider.filteredProducts.length, 1);
      expect(provider.filteredProducts.first.name, contains('Kintamani'));

      provider.setSearchQuery('zzzz_tidak_ada');
      expect(provider.filteredProducts, isEmpty);
    });

    test('manages cart merge, quantity update, totals, and removal', () {
      final provider = CoffeeSupplyProvider(
        apiService: RestApiService(
          client: MockClient((_) async => http.Response('{}', 200)),
        ),
        localStorage: LocalStorageService(),
      );
      final product = provider.allProducts.first;

      provider.addToCart(
        product: product,
        roast: product.availableRoasts.first,
        packSizeKg: 5,
        packCount: 1,
      );
      provider.addToCart(
        product: product,
        roast: product.availableRoasts.first,
        packSizeKg: 5,
        packCount: 2,
      );

      expect(provider.cartItems.length, 1);
      expect(provider.totalCartItemsCount, 3);
      expect(provider.totalCartKg, 15);
      expect(provider.totalCartPrice, product.pricePerKg * 15);

      final key = provider.cartItems.first.key;
      provider.updateCartPackCount(key, 1);
      expect(provider.totalCartKg, 5);

      provider.updateCartPackCount(key, 0);
      expect(provider.cartItems, isEmpty);
    });

    test('saves checkout offline into outbox and syncs when server returns',
        () async {
      var isOnline = false;
      final serverOrders = <Map<String, dynamic>>[];

      final client = MockClient((request) async {
        if (!isOnline) {
          throw http.ClientException('Offline');
        }
        if (request.method == 'POST' && request.url.path == '/orders') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          body['isPendingSync'] = false;
          serverOrders.add(body);
          return http.Response(jsonEncode({'order': body}), 201);
        }
        if (request.method == 'GET' && request.url.path == '/products') {
          return http.Response(jsonEncode({'products': []}), 200);
        }
        if (request.method == 'GET' && request.url.path == '/orders') {
          return http.Response(jsonEncode({'orders': serverOrders}), 200);
        }
        return http.Response('{}', 200);
      });

      final provider = CoffeeSupplyProvider(
        apiService: RestApiService(client: client),
        localStorage: LocalStorageService(),
      );

      final product = provider.allProducts.first;
      provider.addToCart(
        product: product,
        roast: product.availableRoasts.first,
        packSizeKg: 5,
        packCount: 1,
      );

      final offlineResult = await provider.checkout(
        token: 'tok_1',
        recipientName: 'Kedai Offline',
        shippingAddress: 'Jl. Pahlawan No. 10, Semarang',
        notes: 'Kirim pagi',
        locationLabel: '-6.99000, 110.42000',
        attachmentName: 'foto_toko.jpg',
      );

      expect(offlineResult.isSuccess, isTrue);
      expect(offlineResult.savedOffline, isTrue);
      expect(provider.pendingSyncCount, 1);
      expect(provider.filteredOrders.first.isPendingSync, isTrue);
      expect(provider.filteredOrders.first.attachmentName, 'foto_toko.jpg');

      // Koneksi pulih -> sinkronisasi otomatis
      isOnline = true;
      await provider.syncWithServer('tok_1');

      expect(provider.pendingSyncCount, 0);
      expect(provider.lastFailure, isNull);
      expect(serverOrders.length, 1);
      expect(provider.filteredOrders.first.isPendingSync, isFalse);
    });

    test('handles online delete and offline delete cleanly', () async {
      var isOnline = true;
      final client = MockClient((request) async {
        if (!isOnline) throw http.ClientException('Offline');
        if (request.method == 'POST' && request.url.path == '/orders') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(jsonEncode({'order': body}), 201);
        }
        if (request.method == 'DELETE') {
          return http.Response(jsonEncode({'deletedId': 'ok'}), 200);
        }
        return http.Response('{}', 200);
      });

      final provider = CoffeeSupplyProvider(
        apiService: RestApiService(client: client),
        localStorage: LocalStorageService(),
      );

      final p = provider.allProducts.first;
      provider.addToCart(
        product: p,
        roast: p.availableRoasts.first,
        packSizeKg: 1,
        packCount: 1,
      );
      final onlineRes = await provider.checkout(
        token: 'tok',
        recipientName: 'Kedai Online',
        shippingAddress: 'Jl. Diponegoro No. 20, Semarang',
        notes: '',
      );
      expect(onlineRes.isSuccess, isTrue);
      expect(provider.filteredOrders.length, 1);

      final delErr = await provider.deleteOrder(
        token: 'tok',
        orderId: onlineRes.order!.id,
      );
      expect(delErr, isNull);
      expect(provider.filteredOrders, isEmpty);

      // Test deleting an order while offline queues delete operation
      isOnline = false;
      provider.addToCart(
        product: p,
        roast: p.availableRoasts.first,
        packSizeKg: 1,
        packCount: 1,
      );
      final draftRes = await provider.checkout(
        token: 'tok',
        recipientName: 'Kedai Draft',
        shippingAddress: 'Jl. Diponegoro No. 25, Semarang',
        notes: '',
      );
      expect(provider.pendingSyncCount, 1);
      final delDraft = await provider.deleteOrder(
        token: 'tok',
        orderId: draftRes.order!.id,
      );
      expect(delDraft?.type, FailureType.network);
      // Draft offline yang dihapus batal dari antrean lokal
      expect(provider.pendingSyncCount, 0);
    });

    test('sets order filter and nav helpers accurately', () {
      final provider = CoffeeSupplyProvider(
        apiService: RestApiService(
          client: MockClient((_) async => http.Response('{}', 200)),
        ),
        localStorage: LocalStorageService(),
      );

      provider.openCatalogWithCategory(ProductCategory.bubuk);
      expect(provider.selectedNavIndex, 1);
      expect(provider.selectedCategory, ProductCategory.bubuk);

      provider.openCatalogWithSearch('house');
      expect(provider.searchQuery, 'house');

      provider.setOrderFilter(OrderStatus.selesai);
      expect(provider.selectedOrderFilter, OrderStatus.selesai);
    });
  });
}
