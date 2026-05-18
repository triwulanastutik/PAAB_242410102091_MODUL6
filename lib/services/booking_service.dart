import 'dart:convert';
import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import '../models/booking_model.dart';
import 'auth_service.dart';

class BookingService {
  // =========================
  // CREATE BOOKING
  // =========================
  static Future<Map<String, dynamic>> createBooking({
    required String carId,
    required String startDate,
    required String endDate,
    required String pickupLocation,
    required String returnLocation,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();

      final response = await http.post(
        Uri.parse(ApiConstants.bookings),
        headers: headers,
        body: jsonEncode({
          'car': carId,
          'startDate': startDate,
          'endDate': endDate,
          'pickupLocation': pickupLocation,
          'returnLocation': returnLocation,
        }),
      );

      print('CREATE BOOKING STATUS: ${response.statusCode}');
      print('CREATE BOOKING BODY: ${response.body}');

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // =========================
  // USER BOOKINGS
  // =========================
  static Future<List<BookingModel>> getMyBookings() async {
    try {
      final headers = await AuthService.getAuthHeaders();

      final response = await http.get(
        Uri.parse(ApiConstants.bookings),
        headers: headers,
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final List bookings = data['data'] is List
            ? data['data']
            : data['data']['bookings'] ?? [];

        return bookings.map((e) => BookingModel.fromJson(e)).toList();
      }

      return [];
    } catch (e) {
      print('GET BOOKINGS ERROR: $e');
      return [];
    }
  }

  // =========================
  // ADMIN - GET ALL BOOKINGS
  // =========================
  static Future<List<BookingModel>> getAllBookings() async {
    try {
      final headers = await AuthService.getAuthHeaders();

      final response = await http.get(
        Uri.parse(ApiConstants.bookings),
        headers: headers,
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final List bookings = data['data'] is List
            ? data['data']
            : data['data']['bookings'] ?? [];

        return bookings.map((e) => BookingModel.fromJson(e)).toList();
      }

      return [];
    } catch (e) {
      print('GET ALL BOOKINGS ERROR: $e');
      return [];
    }
  }

  // =========================
  // CONFIRM BOOKING
  // =========================
  static Future<Map<String, dynamic>> confirmBooking(String bookingId) async {
    try {
      final headers = await AuthService.getAuthHeaders();

      final response = await http.put(
        Uri.parse('${ApiConstants.bookings}/$bookingId/confirm'),
        headers: headers,
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // =========================
  // COMPLETE BOOKING
  // =========================
  static Future<Map<String, dynamic>> completeBooking(String bookingId) async {
    try {
      final headers = await AuthService.getAuthHeaders();

      final response = await http.put(
        Uri.parse('${ApiConstants.bookings}/$bookingId/complete'),
        headers: headers,
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // =========================
  // VERIFY PAYMENT
  // =========================
  static Future<Map<String, dynamic>> verifyPayment(String paymentId) async {
    try {
      final headers = await AuthService.getAuthHeaders();

      final response = await http.put(
        Uri.parse('${ApiConstants.payments}/$paymentId/verify'),
        headers: headers,
      );

      print('VERIFY STATUS: ${response.statusCode}');
      print('VERIFY BODY: ${response.body}');

      return jsonDecode(response.body);
    } catch (e) {
      print('VERIFY ERROR: $e');

      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // =========================
  // CANCEL BOOKING
  // =========================
  static Future<Map<String, dynamic>> cancelBooking(String bookingId) async {
    try {
      final headers = await AuthService.getAuthHeaders();

      final response = await http.patch(
        Uri.parse('${ApiConstants.bookings}/$bookingId/cancel'),
        headers: headers,
      );

      print('CANCEL STATUS: ${response.statusCode}');
      print('CANCEL BODY: ${response.body}');

      if (response.body.isEmpty) {
        return {'success': false, 'message': 'Response kosong dari server'};
      }

      return jsonDecode(response.body);
    } catch (e) {
      print('CANCEL ERROR: $e');

      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }
}
