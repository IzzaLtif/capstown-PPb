import 'package:coffee_supply_platform/core/app_failure.dart';
import 'package:coffee_supply_platform/models/cart_item.dart';
import 'package:coffee_supply_platform/models/order.dart';
import 'package:coffee_supply_platform/models/pending_operation.dart';
import 'package:coffee_supply_platform/models/product.dart';
import 'package:coffee_supply_platform/models/user_session.dart';
import 'package:coffee_supply_platform/services/device_feature_service.dart';
import 'package:coffee_supply_platform/utils/currency_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatRupiah', () {
    test('formats zero, positive, and negative amounts cleanly', () {
      expect(formatRupiah(0), 'Rp 0');
      expect(formatRupiah(98000), 'Rp 98.000');
      expect(formatRupiah(1655000), 'Rp 1.655.000');
      expect(formatRupiah(-50000), '-Rp 50.000');
    });
  });

  group('Models JSON serialization', () {
    test('CoffeeProduct round-trips toJson/fromJson and category fallback', () {
      const product = CoffeeProduct(
        id: 'p1',
        name: 'Arabika Gayo',
        origin: 'Aceh',
        grade: 'Grade 1',
        category: ProductCategory.bijiKopi,
        pricePerKg: 135000,
        stockKg: 250,
        description: 'Kopi pilihan',
        availableRoasts: ['Green Bean', 'Medium'],
        availablePackSizesKg: [1, 5],
        rating: 4.9,
        isFeatured: true,
      );

      final restored = CoffeeProduct.fromJson(product.toJson());
      expect(restored.id, 'p1');
      expect(restored.name, 'Arabika Gayo');
      expect(restored.category, ProductCategory.bijiKopi);
      expect(restored.pricePerKg, 135000);
      expect(restored.availablePackSizesKg, [1, 5]);
      expect(restored.isFeatured, isTrue);

      expect(ProductCategory.fromName('tidak_ada'), ProductCategory.bijiKopi);
    });

    test('CartItem computes key, totalKg, subtotal, and copyWith', () {
      const product = CoffeeProduct(
        id: 'gayo',
        name: 'Arabika Gayo',
        origin: 'Aceh',
        grade: 'G1',
        category: ProductCategory.bijiKopi,
        pricePerKg: 100000,
        stockKg: 50,
        description: 'Desc',
        availableRoasts: ['Medium'],
        availablePackSizesKg: [5],
      );

      const item = CartItem(
        product: product,
        roast: 'Medium',
        packSizeKg: 5,
        packCount: 2,
      );
      expect(item.key, 'gayo__Medium__5');
      expect(item.totalKg, 10);
      expect(item.subtotal, 1000000);

      final updated = item.copyWith(packCount: 3);
      expect(updated.totalKg, 15);
      expect(updated.subtotal, 1500000);
    });

    test('CoffeeOrder round-trips with GPS location and attachment metadata',
        () {
      const order = CoffeeOrder(
        id: 'ORD-1',
        createdDateLabel: '29/12/2026',
        recipientName: 'Kedai Kopi',
        shippingAddress: 'Jl. Melati No. 12, Semarang',
        notes: 'Pagi',
        items: [
          OrderLineSummary(
            productName: 'Arabika Gayo',
            roast: 'Medium',
            totalKg: 5,
            subtotal: 675000,
          ),
        ],
        totalKg: 5,
        totalPrice: 675000,
        status: OrderStatus.diproses,
        currentStepIndex: 2,
        isPendingSync: true,
        locationLabel: '-6.99000, 110.42000',
        attachmentName: 'bukti_transfer.jpg',
      );

      final restored = CoffeeOrder.fromJson(order.toJson());
      expect(restored.id, 'ORD-1');
      expect(restored.isPendingSync, isTrue);
      expect(restored.locationLabel, '-6.99000, 110.42000');
      expect(restored.attachmentName, 'bukti_transfer.jpg');
      expect(restored.items.first.productName, 'Arabika Gayo');
      expect(OrderStatus.fromName('unknown'), OrderStatus.diproses);
    });

    test('PendingOperation and UserSession round-trip cleanly', () {
      const op = PendingOperation(
        id: 'op_1',
        type: PendingOperationType.deleteOrder,
        orderId: 'ORD-99',
      );
      final restoredOp = PendingOperation.fromJson(op.toJson());
      expect(restoredOp.type, PendingOperationType.deleteOrder);
      expect(restoredOp.orderId, 'ORD-99');
      expect(
        PendingOperationType.fromName('unknown'),
        PendingOperationType.createOrder,
      );

      const session = UserSession(
        token: 'tok_123',
        userId: 'u_1',
        businessName: 'Kedai Nusantara',
        email: 'hi@kedai.id',
      );
      final restoredSession = UserSession.fromJson(session.toJson());
      expect(restoredSession.token, 'tok_123');
      expect(restoredSession.businessName, 'Kedai Nusantara');
    });

    test('AppFailure exposes distinct titles per failure type', () {
      const network = AppFailure(
        type: FailureType.network,
        message: 'Offline',
      );
      const expired = AppFailure(
        type: FailureType.sessionExpired,
        statusCode: 401,
        message: 'Token invalid',
      );
      const rejected = AppFailure(
        type: FailureType.validationOrRejected,
        statusCode: 400,
        message: 'Bad input',
      );
      const serverErr = AppFailure(
        type: FailureType.serverError,
        statusCode: 500,
        message: 'Boom',
      );

      expect(network.title, contains('Jaringan'));
      expect(expired.title, contains('401'));
      expect(rejected.title, contains('Ditolak'));
      expect(serverErr.title, contains('500'));
      expect(expired.toString(), contains('Token invalid'));
    });

    test('DeviceLocationResult formats coordinates properly', () {
      const loc = DeviceLocationResult(
        status: DeviceFeatureStatus.success,
        latitude: -6.993214,
        longitude: 110.420319,
        message: 'OK',
      );
      expect(loc.isSuccess, isTrue);
      expect(loc.formattedCoordinates, '-6.99321, 110.42032');
    });
  });
}
