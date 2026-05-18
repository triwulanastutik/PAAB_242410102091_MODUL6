import 'dart:convert';
import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import '../models/car_model.dart';
import 'auth_service.dart';

class CarService {
  static Future<List<CarModel>> getCars({String? search}) async {
    try {
      String url = ApiConstants.cars;

      if (search != null && search.isNotEmpty) {
        url += '?search=$search';
      }

      print('GET CARS URL: $url');

      final headers = await AuthService.getAuthHeaders();

      final response = await http.get(Uri.parse(url), headers: headers);

      print('STATUS CODE: ${response.statusCode}');
      print('RESPONSE BODY: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        // AMBIL data.cars
        final List cars = data['data']['cars'] ?? [];

        print('TOTAL CARS: ${cars.length}');

        return cars.map((e) => CarModel.fromJson(e)).toList();
      }

      return [];
    } catch (e) {
      print('ERROR GET CARS: $e');
      rethrow;
    }
  }

  static Future<CarModel?> getCarById(String id) async {
    try {
      final headers = await AuthService.getAuthHeaders();

      final response = await http.get(
        Uri.parse('${ApiConstants.cars}/$id'),
        headers: headers,
      );

      print('DETAIL RESPONSE: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return CarModel.fromJson(data['data']);
      }

      return null;
    } catch (e) {
      print('ERROR GET DETAIL: $e');
      return null;
    }
  }
}
