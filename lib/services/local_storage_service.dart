import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../models/order.dart';
import '../models/pending_operation.dart';
import '../models/product.dart';

class LocalStorageService {
  static const String _productsKey = 'cached_products_v1';
  static const String _ordersKey = 'cached_orders_v1';
  static const String _pendingOpsKey = 'pending_operations_v1';
  static const String _apiUrlKey = 'custom_api_base_url_v1';

  Future<void> saveProducts(List<CoffeeProduct> products) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(products.map((p) => p.toJson()).toList());
    await prefs.setString(_productsKey, encoded);
  }

  Future<List<CoffeeProduct>> loadProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_productsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => CoffeeProduct.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveOrders(List<CoffeeOrder> orders) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(orders.map((o) => o.toJson()).toList());
    await prefs.setString(_ordersKey, encoded);
  }

  Future<List<CoffeeOrder>> loadOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_ordersKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => CoffeeOrder.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> savePendingOperations(List<PendingOperation> ops) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(ops.map((op) => op.toJson()).toList());
    await prefs.setString(_pendingOpsKey, encoded);
  }

  Future<List<PendingOperation>> loadPendingOperations() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_pendingOpsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => PendingOperation.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<String> loadApiBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_apiUrlKey);
    if (saved == null || saved.trim().isEmpty) {
      return AppConfig.defaultApiBaseUrl;
    }
    return saved.trim();
  }

  Future<void> saveApiBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiUrlKey, url.trim());
  }

  Future<void> clearUserOrdersAndQueue() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_ordersKey);
    await prefs.remove(_pendingOpsKey);
  }
}
