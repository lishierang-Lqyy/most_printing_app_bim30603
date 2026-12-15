class PaymentRecord {
  final String id;
  final String orderId;
  final String customerName;
  final double amount;
  final String method; // 'Mock Stripe / Card', 'FPX Online', 'Cash on Pickup'
  final String status; // 'Success', 'Pending', 'Failed'
  final String mockPaymentToken;
  final DateTime timestamp;

  PaymentRecord({
    required this.id,
    required this.orderId,
    required this.customerName,
    required this.amount,
    required this.method,
    this.status = 'Success',
    required this.mockPaymentToken,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'customerName': customerName,
      'amount': amount,
      'method': method,
      'status': status,
      'mockPaymentToken': mockPaymentToken,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory PaymentRecord.fromJson(Map<String, dynamic> json) {
    return PaymentRecord(
      id: json['id'] as String,
      orderId: json['orderId'] as String,
      customerName: json['customerName'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      method: json['method'] as String? ?? 'Mock Stripe',
      status: json['status'] as String? ?? 'Success',
      mockPaymentToken: json['mockPaymentToken'] as String? ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
    );
  }
}
