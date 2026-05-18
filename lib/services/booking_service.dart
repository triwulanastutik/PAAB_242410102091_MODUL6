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
        }),
      );

      print('CREATE BOOKING STATUS: ${response.statusCode}');

      print('CREATE BOOKING BODY: ${response.body}');

      return jsonDecode(response.body);
    } catch (e) {
      print('ERROR CREATE BOOKING: $e');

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

      print('GET MY BOOKINGS STATUS: ${response.statusCode}');

      print('GET MY BOOKINGS BODY: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        // SUPPORT 2 FORMAT RESPONSE
        final List bookings = data['data'] is List
            ? data['data']
            : data['data']['bookings'] ?? [];

        return bookings.map((e) => BookingModel.fromJson(e)).toList();
      }

      return [];
    } catch (e) {
      print('ERROR GET MY BOOKINGS: $e');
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

      print('GET ALL BOOKINGS STATUS: ${response.statusCode}');

      print('GET ALL BOOKINGS BODY: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final List bookings = data['data'] is List
            ? data['data']
            : data['data']['bookings'] ?? [];

        return bookings.map((e) => BookingModel.fromJson(e)).toList();
      }

      return [];
    } catch (e) {
      print('ERROR GET ALL BOOKINGS: $e');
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

      print('CONFIRM BOOKING STATUS: ${response.statusCode}');

      print('CONFIRM BOOKING BODY: ${response.body}');

      return jsonDecode(response.body);
    } catch (e) {
      print('ERROR CONFIRM BOOKING: $e');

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

      print('COMPLETE BOOKING STATUS: ${response.statusCode}');

      print('COMPLETE BOOKING BODY: ${response.body}');

      return jsonDecode(response.body);
    } catch (e) {
      print('ERROR COMPLETE BOOKING: $e');

      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // =========================
  // CANCEL BOOKING
  // =========================
  static Future<Map<String, dynamic>> cancelBooking(String bookingId) async {
    try {
      final headers = await AuthService.getAuthHeaders();

      final response = await http.put(
        Uri.parse('${ApiConstants.bookings}/$bookingId/cancel'),

        headers: headers,
      );

      print('CANCEL BOOKING STATUS: ${response.statusCode}');

      print('CANCEL BOOKING BODY: ${response.body}');

      return jsonDecode(response.body);
    } catch (e) {
      print('ERROR CANCEL BOOKING: $e');

      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }
}
