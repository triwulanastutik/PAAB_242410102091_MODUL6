class PaymentModel {
  final String id;
  final String bookingId;
  final String userId;

  final double amount;
  final String method;
  final String status;

  final String paymentCode;

  final String? bankName;
  final String? accountNumber;
  final String? accountName;
  final String? transactionId;
  final String? notes;

  final String? verifiedAt;
  final String? createdAt;

  final Map<String, dynamic>? booking;
  final Map<String, dynamic>? user;

  PaymentModel({
    required this.id,
    required this.bookingId,
    required this.userId,
    required this.amount,
    required this.method,
    required this.status,
    required this.paymentCode,

    this.bankName,
    this.accountNumber,
    this.accountName,
    this.transactionId,
    this.notes,

    this.verifiedAt,
    this.createdAt,

    this.booking,
    this.user,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['_id'] ?? '',

      bookingId: json['booking'] is Map
          ? json['booking']['_id'] ?? ''
          : json['booking'] ?? '',

      userId: json['user'] is Map
          ? json['user']['_id'] ?? ''
          : json['user'] ?? '',

      amount: (json['amount'] ?? 0).toDouble(),

      method: json['method'] ?? '',

      status: json['status'] ?? 'pending',

      paymentCode: json['paymentCode'] ?? '',

      bankName: json['bankName'],
      accountNumber: json['accountNumber'],
      accountName: json['accountName'],
      transactionId: json['transactionId'],
      notes: json['notes'],

      verifiedAt: json['verifiedAt'],
      createdAt: json['createdAt'],

      booking: json['booking'] is Map
          ? Map<String, dynamic>.from(json['booking'])
          : null,

      user: json['user'] is Map
          ? Map<String, dynamic>.from(json['user'])
          : null,
    );
  }
}
