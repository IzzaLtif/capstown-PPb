import 'product.dart';

class CartItem {
  const CartItem({
    required this.product,
    required this.roast,
    required this.packSizeKg,
    required this.packCount,
  });

  final CoffeeProduct product;
  final String roast;
  final int packSizeKg;
  final int packCount;

  String get key => '${product.id}__${roast}__$packSizeKg';

  int get totalKg => packSizeKg * packCount;

  int get subtotal => product.pricePerKg * totalKg;

  CartItem copyWith({int? packCount}) {
    return CartItem(
      product: product,
      roast: roast,
      packSizeKg: packSizeKg,
      packCount: packCount ?? this.packCount,
    );
  }
}
