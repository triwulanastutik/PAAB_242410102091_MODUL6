import 'dart:convert';
import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import '../models/payment_model.dart';
import 'auth_service.dart';

class PaymentService {
  // Buat pembayaran (USER)
  static Future<Map<String, dynamic>> createPayment({
    required String bookingId,
    required String paymentMethod,
    String? proofUrl,
  }) async {
    final headers = await AuthService.getAuthHeaders();
    final response = await http.post(
      Uri.parse(ApiConstants.payments),
      headers: headers,
      body: jsonEncode({
        'booking': bookingId,
        'paymentMethod': paymentMethod,
        if (proofUrl != null) 'proofUrl': proofUrl,
      }),
    );
    return jsonDecode(response.body);
  }

  // Ambil riwayat pembayaran
  static Future<List<PaymentModel>> getMyPayments() async {
    final headers = await AuthService.getAuthHeaders();
    final response = await http.get(
      Uri.parse(ApiConstants.payments),
      headers: headers,
    );
    final data = jsonDecode(response.body);
    if (data['success'] == true) {
      final List list = data['data'] ?? [];
      return list.map((e) => PaymentModel.fromJson(e)).toList();
    }
    return [];
  }

  // Verifikasi pembayaran (ADMIN)
  static Future<Map<String, dynamic>> verifyPayment(String paymentId) async {
    final headers = await AuthService.getAuthHeaders();
    final response = await http.put(
      Uri.parse('${ApiConstants.payments}/$paymentId/verify'),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  // Refund pembayaran (ADMIN)
  static Future<Map<String, dynamic>> refundPayment(String paymentId) async {
    final headers = await AuthService.getAuthHeaders();
    final response = await http.put(
      Uri.parse('${ApiConstants.payments}/$paymentId/refund'),
      headers: headers,
    );
    return jsonDecode(response.body);
  }
}
