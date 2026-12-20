enum PendingOperationType {
  createOrder,
  deleteOrder;

  static PendingOperationType fromName(String raw) {
    return PendingOperationType.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => PendingOperationType.createOrder,
    );
  }
}

class PendingOperation {
  const PendingOperation({
    required this.id,
    required this.type,
    required this.orderId,
    this.payload,
  });

  final String id;
  final PendingOperationType type;
  final String orderId;
  final Map<String, dynamic>? payload;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'orderId': orderId,
        'payload': payload,
      };

  factory PendingOperation.fromJson(Map<String, dynamic> json) {
    return PendingOperation(
      id: json['id'] as String? ?? '',
      type: PendingOperationType.fromName(json['type'] as String? ?? ''),
      orderId: json['orderId'] as String? ?? '',
      payload: json['payload'] as Map<String, dynamic>?,
    );
  }
}
