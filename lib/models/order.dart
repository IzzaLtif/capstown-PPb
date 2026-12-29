enum OrderStatus {
  diproses('Diproses'),
  dikirim('Dikirim'),
  selesai('Selesai'),
  dibatalkan('Dibatalkan');

  const OrderStatus(this.label);
  final String label;

  static OrderStatus fromName(String raw) {
    return OrderStatus.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => OrderStatus.diproses,
    );
  }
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

  Map<String, dynamic> toJson() => {
        'productName': productName,
        'roast': roast,
        'totalKg': totalKg,
        'subtotal': subtotal,
      };

  factory OrderLineSummary.fromJson(Map<String, dynamic> json) {
    return OrderLineSummary(
      productName: json['productName'] as String? ?? '',
      roast: json['roast'] as String? ?? '',
      totalKg: (json['totalKg'] as num?)?.toInt() ?? 0,
      subtotal: (json['subtotal'] as num?)?.toInt() ?? 0,
    );
  }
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
    this.isPendingSync = false,
    this.locationLabel = '',
    this.attachmentName = '',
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
  final int currentStepIndex;
  final bool isPendingSync;
  final String locationLabel;
  final String attachmentName;

  CoffeeOrder copyWith({
    bool? isPendingSync,
    String? locationLabel,
    String? attachmentName,
  }) {
    return CoffeeOrder(
      id: id,
      createdDateLabel: createdDateLabel,
      recipientName: recipientName,
      shippingAddress: shippingAddress,
      notes: notes,
      items: items,
      totalKg: totalKg,
      totalPrice: totalPrice,
      status: status,
      currentStepIndex: currentStepIndex,
      isPendingSync: isPendingSync ?? this.isPendingSync,
      locationLabel: locationLabel ?? this.locationLabel,
      attachmentName: attachmentName ?? this.attachmentName,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdDateLabel': createdDateLabel,
        'recipientName': recipientName,
        'shippingAddress': shippingAddress,
        'notes': notes,
        'items': items.map((e) => e.toJson()).toList(),
        'totalKg': totalKg,
        'totalPrice': totalPrice,
        'status': status.name,
        'currentStepIndex': currentStepIndex,
        'isPendingSync': isPendingSync,
        'locationLabel': locationLabel,
        'attachmentName': attachmentName,
      };

  factory CoffeeOrder.fromJson(Map<String, dynamic> json) {
    return CoffeeOrder(
      id: json['id'] as String? ?? '',
      createdDateLabel: json['createdDateLabel'] as String? ?? '',
      recipientName: json['recipientName'] as String? ?? '',
      shippingAddress: json['shippingAddress'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => OrderLineSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalKg: (json['totalKg'] as num?)?.toInt() ?? 0,
      totalPrice: (json['totalPrice'] as num?)?.toInt() ?? 0,
      status: OrderStatus.fromName(json['status'] as String? ?? ''),
      currentStepIndex: (json['currentStepIndex'] as num?)?.toInt() ?? 2,
      isPendingSync: json['isPendingSync'] as bool? ?? false,
      locationLabel: json['locationLabel'] as String? ?? '',
      attachmentName: json['attachmentName'] as String? ?? '',
    );
  }
}
