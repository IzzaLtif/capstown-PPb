import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../core/app_failure.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/user_session.dart';

class RestApiService {
  RestApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  String _baseUrl = AppConfig.defaultApiBaseUrl;

  String get baseUrl => _baseUrl;

  void setBaseUrl(String url) {
    final cleaned = url.trim().replaceAll(RegExp(r'/+$'), '');
    if (cleaned.isNotEmpty) {
      _baseUrl = cleaned;
    }
  }

  Uri _uri(String path) => Uri.parse('$_baseUrl$path');

  Map<String, String> _headers({String? token}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<Map<String, dynamic>> _sendRequest(
    Future<http.Response> Function() requestFn, {
    bool isAuthEndpoint = false,
  }) async {
    try {
      final response = await requestFn().timeout(AppConfig.requestTimeout);
      Map<String, dynamic> body = {};
      if (response.body.isNotEmpty) {
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map<String, dynamic>) {
            body = decoded;
          }
        } catch (_) {
          // Non-JSON body handled below via statusCode
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return body;
      }

      final serverMsg = body['message']?.toString();

      if (response.statusCode == 401 || response.statusCode == 403) {
        throw AppFailure(
          type: isAuthEndpoint
              ? FailureType.validationOrRejected
              : FailureType.sessionExpired,
          statusCode: response.statusCode,
          message: serverMsg ??
              (isAuthEndpoint
                  ? 'Email atau password tidak sesuai.'
                  : 'Sesi Anda telah berakhir. Silakan masuk ulang.'),
        );
      }

      if (response.statusCode >= 400 && response.statusCode < 500) {
        throw AppFailure(
          type: FailureType.validationOrRejected,
          statusCode: response.statusCode,
          message: serverMsg ?? 'Permintaan ditolak oleh server.',
        );
      }

      throw AppFailure(
        type: FailureType.serverError,
        statusCode: response.statusCode,
        message: serverMsg ?? 'Terjadi gangguan pada server.',
      );
    } on AppFailure {
      rethrow;
    } on TimeoutException {
      throw const AppFailure(
        type: FailureType.network,
        message:
            'Koneksi habis waktu (timeout). Periksa jaringan atau status server.',
      );
    } on http.ClientException {
      throw const AppFailure(
        type: FailureType.network,
        message:
            'Tidak dapat terhubung ke server. Pastikan jaringan aktif dan server berjalan.',
      );
    } catch (e) {
      final raw = e.toString();
      if (raw.contains('SocketException') ||
          raw.contains('Connection refused') ||
          raw.contains('Failed host lookup')) {
        throw const AppFailure(
          type: FailureType.network,
          message:
              'Tidak ada koneksi jaringan atau server tidak dapat dijangkau.',
        );
      }
      throw AppFailure(
        type: FailureType.network,
        message: 'Gagal menghubungi server: $raw',
      );
    }
  }

  Future<UserSession> register({
    required String businessName,
    required String email,
    required String password,
  }) async {
    final json = await _sendRequest(
      () => _client.post(
        _uri('/auth/register'),
        headers: _headers(),
        body: jsonEncode({
          'businessName': businessName.trim(),
          'email': email.trim(),
          'password': password,
        }),
      ),
      isAuthEndpoint: true,
    );

    final user = json['user'] as Map<String, dynamic>? ?? {};
    return UserSession(
      token: json['token'] as String? ?? '',
      userId: user['id'] as String? ?? '',
      businessName: user['businessName'] as String? ?? businessName,
      email: user['email'] as String? ?? email,
    );
  }

  Future<UserSession> login({
    required String email,
    required String password,
  }) async {
    final json = await _sendRequest(
      () => _client.post(
        _uri('/auth/login'),
        headers: _headers(),
        body: jsonEncode({
          'email': email.trim(),
          'password': password,
        }),
      ),
      isAuthEndpoint: true,
    );

    final user = json['user'] as Map<String, dynamic>? ?? {};
    return UserSession(
      token: json['token'] as String? ?? '',
      userId: user['id'] as String? ?? '',
      businessName: user['businessName'] as String? ?? '',
      email: user['email'] as String? ?? email,
    );
  }

  Future<List<CoffeeProduct>> fetchProducts() async {
    final json = await _sendRequest(
      () => _client.get(_uri('/products'), headers: _headers()),
    );
    final list = json['products'] as List<dynamic>? ?? [];
    return list
        .map((e) => CoffeeProduct.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<CoffeeOrder>> fetchOrders({required String token}) async {
    final json = await _sendRequest(
      () => _client.get(_uri('/orders'), headers: _headers(token: token)),
    );
    final list = json['orders'] as List<dynamic>? ?? [];
    return list
        .map((e) => CoffeeOrder.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<CoffeeOrder> createOrder({
    required String token,
    required CoffeeOrder order,
  }) async {
    final json = await _sendRequest(
      () => _client.post(
        _uri('/orders'),
        headers: _headers(token: token),
        body: jsonEncode(order.toJson()),
      ),
    );
    final orderJson = json['order'] as Map<String, dynamic>? ?? {};
    return CoffeeOrder.fromJson(orderJson);
  }

  Future<void> deleteOrder({
    required String token,
    required String orderId,
  }) async {
    await _sendRequest(
      () => _client.delete(
        _uri('/orders/${Uri.encodeComponent(orderId)}'),
        headers: _headers(token: token),
      ),
    );
  }
}
