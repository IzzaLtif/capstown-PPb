enum OrderStatus {
  diproses('Diproses'),
  dikirim('Dikirim'),
  selesai('Selesai'),
  dibatalkan('Dibatalkan');

  const OrderStatus(this.label);
  final String label;
}

class OrderLineSummary {
  const OrderLineSummary({
    required this.productName,
    required this.roast,
    required this.totalKg,
    required this.subtotal,
  });

  final String productName;
  final String roast;
  final int totalKg;
  final int subtotal;
}

class CoffeeOrder {
  const CoffeeOrder({
    required this.id,
    required this.createdDateLabel,
    required this.recipientName,
    required this.shippingAddress,
    required this.notes,
    required this.items,
    required this.totalKg,
    required this.totalPrice,
    required this.status,
    required this.currentStepIndex,
  });

  final String id;
  final String createdDateLabel;
  final String recipientName;
  final String shippingAddress;
  final String notes;
  final List<OrderLineSummary> items;
  final int totalKg;
  final int totalPrice;
  final OrderStatus status;

  /// 0: Dibuat, 1: Diverifikasi, 2: Diproses, 3: Dikirim, 4: Selesai
  final int currentStepIndex;
}
