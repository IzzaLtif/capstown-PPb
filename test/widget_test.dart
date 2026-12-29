import 'package:coffee_supply_platform/core/app_failure.dart';
import 'package:coffee_supply_platform/models/order.dart';
import 'package:coffee_supply_platform/models/product.dart';
import 'package:coffee_supply_platform/providers/auth_provider.dart';
import 'package:coffee_supply_platform/providers/coffee_supply_provider.dart';
import 'package:coffee_supply_platform/screens/cart_screen.dart';
import 'package:coffee_supply_platform/screens/product_detail_screen.dart';
import 'package:coffee_supply_platform/services/device_feature_service.dart';
import 'package:coffee_supply_platform/services/local_storage_service.dart';
import 'package:coffee_supply_platform/services/rest_api_service.dart';
import 'package:coffee_supply_platform/services/secure_token_storage.dart';
import 'package:coffee_supply_platform/widgets/failure_banner.dart';
import 'package:coffee_supply_platform/widgets/order_card.dart';
import 'package:coffee_supply_platform/widgets/quantity_stepper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeDeniedDeviceService extends DeviceFeatureService {
  @override
  Future<DeviceLocationResult> getCurrentLocation() async {
    return const DeviceLocationResult(
      status: DeviceFeatureStatus.permissionDenied,
      message: 'Izin lokasi ditolak. Isi alamat secara manual.',
    );
  }

  @override
  Future<DeviceMediaResult> pickOrderAttachment({
    required ImageSource source,
  }) async {
    return const DeviceMediaResult(
      status: DeviceFeatureStatus.permissionDenied,
      message: 'Izin kamera ditolak. Lanjutkan tanpa lampiran.',
    );
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('FailureBanner shows distinct title and action for 401 vs offline',
      (tester) async {
    var reloginTapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FailureBanner(
            failure: const AppFailure(
              type: FailureType.sessionExpired,
              statusCode: 401,
              message: 'Sesi habis',
            ),
            onRelogin: () => reloginTapped = true,
          ),
        ),
      ),
    );
    expect(find.textContaining('Sesi Berakhir (401)'), findsOneWidget);
    expect(find.text('Masuk Ulang'), findsOneWidget);
    await tester.tap(find.text('Masuk Ulang'));
    expect(reloginTapped, isTrue);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FailureBanner(
            failure: AppFailure(
              type: FailureType.network,
              message: 'Tidak ada koneksi',
            ),
          ),
        ),
      ),
    );
    expect(find.textContaining('Tidak Ada Jaringan'), findsOneWidget);
  });

  testWidgets('OrderCard displays offline badge, GPS, attachment, and delete',
      (tester) async {
    var deleted = false;
    const order = CoffeeOrder(
      id: 'ORD-G3-01',
      createdDateLabel: '29/12/2026',
      recipientName: 'Kedai G3',
      shippingAddress: 'Jl. Pemuda No. 12, Semarang',
      notes: 'Harap diantar pagi',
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
      attachmentName: 'bukti.jpg',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: OrderCard(
              order: order,
              onDelete: () => deleted = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('#ORD-G3-01'), findsOneWidget);
    expect(find.textContaining('Tersimpan offline'), findsOneWidget);
    expect(find.textContaining('-6.99000, 110.42000'), findsOneWidget);
    expect(find.textContaining('bukti.jpg'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus pesanan'));
    expect(deleted, isTrue);
  });

  testWidgets('ProductDetailScreen updates subtotal when quantity changes',
      (tester) async {
    const product = CoffeeProduct(
      id: 'p_detail',
      name: 'Arabika Gayo',
      origin: 'Aceh',
      grade: 'Grade 1',
      category: ProductCategory.bijiKopi,
      pricePerKg: 100000,
      stockKg: 50,
      description: 'Biji kopi pilihan',
      availableRoasts: ['Green Bean', 'Medium'],
      availablePackSizesKg: [1, 5],
    );

    final supply = CoffeeSupplyProvider(
      apiService: RestApiService(
        client: MockClient((_) async => http.Response('{}', 200)),
      ),
      localStorage: LocalStorageService(),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: supply,
        child: const MaterialApp(
          home: ProductDetailScreen(product: product),
        ),
      ),
    );

    expect(find.text('Rp 100.000'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, '5 kg'));
    await tester.pumpAndSettle();
    expect(find.text('Rp 500.000'), findsOneWidget);

    await tester.tap(find.byTooltip('Tambah'));
    await tester.pumpAndSettle();
    expect(find.text('Rp 1.000.000'), findsOneWidget);
  });

  testWidgets(
      'CartScreen shows validation errors and handles denied device permissions',
      (tester) async {
    final api = RestApiService(
      client: MockClient((_) async => http.Response('{}', 200)),
    );
    final storage = LocalStorageService();
    final supply = CoffeeSupplyProvider(
      apiService: api,
      localStorage: storage,
    );
    final auth = AuthProvider(
      apiService: api,
      tokenStorage: SecureTokenStorage(),
      localStorage: storage,
    );

    final product = supply.allProducts.first;
    supply.addToCart(
      product: product,
      roast: product.availableRoasts.first,
      packSizeKg: 1,
      packCount: 1,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<DeviceFeatureService>.value(
            value: _FakeDeniedDeviceService(),
          ),
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: supply),
        ],
        child: const MaterialApp(
          home: Scaffold(body: CartScreen()),
        ),
      ),
    );

    // Uji tombol fitur perangkat lokasi ditolak -> tidak crash & pesan muncul
    await tester.ensureVisible(find.text('Gunakan Lokasi Saat Ini'));
    await tester.tap(find.text('Gunakan Lokasi Saat Ini'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Izin lokasi ditolak'), findsOneWidget);

    // Uji tombol fitur perangkat kamera ditolak -> tidak crash & pesan muncul
    await tester.ensureVisible(find.text('Ambil Foto'));
    await tester.tap(find.text('Ambil Foto'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Izin kamera ditolak'), findsOneWidget);

    // Uji validasi form kosong saat checkout
    await tester.ensureVisible(find.text('Checkout'));
    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();
    expect(find.text('Nama bisnis atau penerima wajib diisi.'), findsOneWidget);
    expect(find.text('Alamat pengiriman wajib diisi.'), findsOneWidget);
  });

  testWidgets('QuantityStepper triggers increment and decrement callbacks',
      (tester) async {
    var count = 2;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuantityStepper(
            valueLabel: '$count pak',
            onDecrement: () => count--,
            onIncrement: () => count++,
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Tambah'));
    expect(count, 3);
    await tester.tap(find.byTooltip('Kurangi'));
    expect(count, 2);
  });
}
