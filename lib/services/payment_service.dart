import 'dart:convert';
import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import '../models/payment_model.dart';
import 'auth_service.dart';

class PaymentService {
  // =========================
  // CREATE PAYMENT (USER)
  // =========================
  static Future<Map<String, dynamic>> createPayment({
    required String bookingId,
    required String paymentMethod,
    String? proofUrl,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();

      final response = await http.post(
        Uri.parse(ApiConstants.payments),
        headers: headers,
        body: jsonEncode({
          'bookingId': bookingId,
          'method': paymentMethod,
          if (proofUrl != null && proofUrl.isNotEmpty) 'proofUrl': proofUrl,
        }),
      );

      print('CREATE PAYMENT STATUS: ${response.statusCode}');
      print('CREATE PAYMENT BODY: ${response.body}');

      return jsonDecode(response.body);
    } catch (e) {
      print('ERROR CREATE PAYMENT: $e');

      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // =========================
  // USER PAYMENTS
  // =========================
  static Future<List<PaymentModel>> getMyPayments() async {
    try {
      final headers = await AuthService.getAuthHeaders();

      final response = await http.get(
        Uri.parse(ApiConstants.payments),
        headers: headers,
      );

      print('USER PAYMENTS STATUS: ${response.statusCode}');
      print('USER PAYMENTS BODY: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data['success'] == true &&
          data['data'] != null) {
        final List payments = data['data']['payments'] ?? [];

        return payments.map((e) => PaymentModel.fromJson(e)).toList();
      }

      return [];
    } catch (e) {
      print('ERROR USER PAYMENTS: $e');
      return [];
    }
  }

  // =========================
  // ADMIN PAYMENTS
  // =========================
  static Future<List<PaymentModel>> getAllPayments() async {
    try {
      final headers = await AuthService.getAuthHeaders();

      final response = await http.get(
        Uri.parse(ApiConstants.payments),
        headers: headers,
      );

      print('ADMIN PAYMENTS STATUS: ${response.statusCode}');
      print('ADMIN PAYMENTS BODY: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data['success'] == true &&
          data['data'] != null) {
        final List payments = data['data']['payments'] ?? [];

        return payments.map((e) => PaymentModel.fromJson(e)).toList();
      }

      return [];
    } catch (e) {
      print('ERROR ADMIN PAYMENTS: $e');
      return [];
    }
  }

  // =========================
  // VERIFY PAYMENT (ADMIN)
  // =========================
  static Future<Map<String, dynamic>> verifyPayment(String paymentId) async {
    try {
      final headers = await AuthService.getAuthHeaders();

      final response = await http.put(
        Uri.parse('${ApiConstants.payments}/$paymentId/verify'),
        headers: headers,
        body: jsonEncode({'status': 'success'}),
      );

      print('VERIFY PAYMENT STATUS: ${response.statusCode}');
      print('VERIFY PAYMENT BODY: ${response.body}');

      if (response.body.isEmpty) {
        return {'success': false, 'message': 'Response kosong dari server'};
      }

      return jsonDecode(response.body);
    } catch (e) {
      print('ERROR VERIFY PAYMENT: $e');

      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // =========================
  // REFUND PAYMENT (ADMIN)
  // =========================
  static Future<Map<String, dynamic>> refundPayment(String paymentId) async {
    try {
      final headers = await AuthService.getAuthHeaders();

      final response = await http.put(
        Uri.parse('${ApiConstants.payments}/$paymentId/refund'),
        headers: headers,
        body: jsonEncode({'status': 'refunded'}),
      );

      print('REFUND PAYMENT STATUS: ${response.statusCode}');
      print('REFUND PAYMENT BODY: ${response.body}');

      if (response.body.isEmpty) {
        return {'success': false, 'message': 'Response kosong dari server'};
      }

      return jsonDecode(response.body);
    } catch (e) {
      print('ERROR REFUND PAYMENT: $e');

      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }
}
