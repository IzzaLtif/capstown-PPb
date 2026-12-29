import 'dart:convert';

import 'package:coffee_supply_platform/core/app_failure.dart';
import 'package:coffee_supply_platform/models/order.dart';
import 'package:coffee_supply_platform/services/rest_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('RestApiService', () {
    test('login parses UserSession on HTTP 200', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/auth/login');
        expect(request.method, 'POST');
        return http.Response(
          jsonEncode({
            'token': 'jwt_abc',
            'user': {
              'id': 'u1',
              'businessName': 'Kopi Senja',
              'email': 'senja@kopi.id',
            },
          }),
          200,
        );
      });

      final api = RestApiService(client: client);
      api.setBaseUrl('http://127.0.0.1:8080/');
      expect(api.baseUrl, 'http://127.0.0.1:8080');

      final session = await api.login(
        email: 'senja@kopi.id',
        password: 'password123',
      );
      expect(session.token, 'jwt_abc');
      expect(session.businessName, 'Kopi Senja');
    });

    test('register returns session and maps 409 to validationOrRejected',
        () async {
      final okClient = MockClient((request) async {
        expect(request.url.path, '/auth/register');
        return http.Response(
          jsonEncode({
            'token': 'tok_new',
            'user': {
              'id': 'u2',
              'businessName': 'Kedai Baru',
              'email': 'baru@kopi.id',
            },
          }),
          201,
        );
      });
      final apiOk = RestApiService(client: okClient);
      final session = await apiOk.register(
        businessName: 'Kedai Baru',
        email: 'baru@kopi.id',
        password: 'password123',
      );
      expect(session.token, 'tok_new');

      final dupClient = MockClient((_) async {
        return http.Response(
          jsonEncode({'message': 'Email sudah terdaftar.'}),
          409,
        );
      });
      final apiDup = RestApiService(client: dupClient);
      expect(
        () => apiDup.register(
          businessName: 'Kedai Baru',
          email: 'baru@kopi.id',
          password: 'password123',
        ),
        throwsA(
          isA<AppFailure>().having(
            (e) => e.type,
            'type',
            FailureType.validationOrRejected,
          ),
        ),
      );
    });

    test('distinguishes 401 sessionExpired, 500 serverError, and network error',
        () async {
      final api401 = RestApiService(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({'message': 'Token kedaluwarsa.'}),
            401,
          ),
        ),
      );
      expect(
        () => api401.fetchOrders(token: 'bad'),
        throwsA(
          isA<AppFailure>().having(
            (e) => e.type,
            'type',
            FailureType.sessionExpired,
          ),
        ),
      );

      final api500 = RestApiService(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({'message': 'Internal error'}),
            500,
          ),
        ),
      );
      expect(
        () => api500.fetchProducts(),
        throwsA(
          isA<AppFailure>().having(
            (e) => e.type,
            'type',
            FailureType.serverError,
          ),
        ),
      );

      final apiOffline = RestApiService(
        client: MockClient(
          (_) async => throw http.ClientException('Connection refused'),
        ),
      );
      expect(
        () => apiOffline.fetchProducts(),
        throwsA(
          isA<AppFailure>().having(
            (e) => e.type,
            'type',
            FailureType.network,
          ),
        ),
      );
    });

    test('supports fetchProducts, createOrder, and deleteOrder', () async {
      final client = MockClient((request) async {
        if (request.method == 'GET' && request.url.path == '/products') {
          return http.Response(
            jsonEncode({
              'products': [
                {
                  'id': 'p1',
                  'name': 'Arabika Gayo',
                  'origin': 'Aceh',
                  'grade': 'G1',
                  'category': 'bijiKopi',
                  'pricePerKg': 135000,
                  'stockKg': 100,
                  'description': 'Clean',
                  'availableRoasts': ['Medium'],
                  'availablePackSizesKg': [1],
                },
              ],
            }),
            200,
          );
        }
        if (request.method == 'POST' && request.url.path == '/orders') {
          expect(request.headers['Authorization'], 'Bearer tok_ok');
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(jsonEncode({'order': body}), 201);
        }
        if (request.method == 'DELETE' && request.url.path == '/orders/ORD-1') {
          return http.Response(jsonEncode({'deletedId': 'ORD-1'}), 200);
        }
        return http.Response('Not found', 404);
      });

      final api = RestApiService(client: client);
      final products = await api.fetchProducts();
      expect(products.length, 1);
      expect(products.first.name, 'Arabika Gayo');

      const order = CoffeeOrder(
        id: 'ORD-1',
        createdDateLabel: '29/12/2026',
        recipientName: 'Kedai A',
        shippingAddress: 'Jl. Pemuda No. 1, Semarang',
        notes: '',
        items: [],
        totalKg: 5,
        totalPrice: 500000,
        status: OrderStatus.diproses,
        currentStepIndex: 2,
      );
      final created = await api.createOrder(token: 'tok_ok', order: order);
      expect(created.id, 'ORD-1');

      await api.deleteOrder(token: 'tok_ok', orderId: 'ORD-1');
    });
  });
}
