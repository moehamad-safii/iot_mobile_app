import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'auth_service.dart';

class ApiService {
  final AuthService _authService = AuthService();

  // URL backend NestJS
  String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000';
    } else {
      // Khusus Android Emulator
      return 'http://10.0.2.2:3000';
    }
  }

  // LOGIN
  Future<void> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'username': username, 'password': password}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final decoded = json.decode(response.body);

      final token = decoded['access_token'];

      if (token == null || token.toString().isEmpty) {
        throw Exception('Token tidak ditemukan dari server');
      }

      await _authService.saveToken(token.toString());
    } else {
      throw Exception('Login gagal: ${response.statusCode} - ${response.body}');
    }
  }

  // AMBIL DATA DASHBOARD MOBILE
  Future<List<Map<String, dynamic>>> fetchMobileDashboard() async {
    // Ambil token dari Secure Storage
    final token = await _authService.getToken();

    // Pastikan token tersedia
    if (token == null || token.isEmpty) {
      throw Exception('Token tidak ditemukan. Silakan login kembali.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/sensor/mobile/dashboard'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);

      if (decoded is List) {
        return decoded.cast<Map<String, dynamic>>();
      }

      if (decoded is Map<String, dynamic>) {
        return [decoded];
      }

      throw Exception('Format data BFF tidak sesuai');
    } else if (response.statusCode == 401) {
      await _authService.logout();

      throw Exception(
        'Token tidak valid atau kedaluwarsa. Silakan login kembali.',
      );
    } else {
      throw Exception(
        'Gagal mengambil data: ${response.statusCode} - ${response.body}',
      );
    }
  }
}
