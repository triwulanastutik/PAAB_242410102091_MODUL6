class BookingModel {
  final String id;
  final String carId;
  final String userId;
  final DateTime startDate;
  final DateTime endDate;
  final double totalPrice;
  final String status;
  final Map<String, dynamic>? car;
  final Map<String, dynamic>? user;

  BookingModel({
    required this.id,
    required this.carId,
    required this.userId,
    required this.startDate,
    required this.endDate,
    required this.totalPrice,
    required this.status,
    this.car,
    this.user,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['_id'] ?? '',
      carId: json['car'] is Map ? json['car']['_id'] : json['car'] ?? '',
      userId: json['user'] is Map ? json['user']['_id'] : json['user'] ?? '',
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      totalPrice: (json['totalPrice'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      car: json['car'] is Map ? Map<String, dynamic>.from(json['car']) : null,
      user: json['user'] is Map
          ? Map<String, dynamic>.from(json['user'])
          : null,
    );
  }

  int get totalDays => endDate.difference(startDate).inDays;
  String get carName {
    if (car != null) {
      return '${car!['brand'] ?? ''} ${car!['model'] ?? ''}';
    }
    return carId;
  }
}
