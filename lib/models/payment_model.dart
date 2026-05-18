class PaymentModel {
  final String id;
  final String bookingId;
  final String userId;
  final double amount;
  final String status;
  final String paymentMethod;
  final String? proofUrl;
  final Map<String, dynamic>? booking;

  PaymentModel({
    required this.id,
    required this.bookingId,
    required this.userId,
    required this.amount,
    required this.status,
    required this.paymentMethod,
    this.proofUrl,
    this.booking,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['_id'] ?? '',
      bookingId: json['booking'] is Map
          ? json['booking']['_id']
          : json['booking'] ?? '',
      userId: json['user'] is Map ? json['user']['_id'] : json['user'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      paymentMethod: json['paymentMethod'] ?? 'transfer',
      proofUrl: json['proofUrl'],
      booking: json['booking'] is Map
          ? Map<String, dynamic>.from(json['booking'])
          : null,
    );
  }
}
