// lib/services/auth_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // *** เปลี่ยน IP ตรงนี้ตามที่อธิบายไว้ข้างบน ***
  static const String _baseUrl = 'http://10.0.2.2:3000/api/auth';

  // --- ฟังก์ชัน Login ---
  Future<String> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/login'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      // ถ้าสำเร็จ (200 OK)
      final data = jsonDecode(response.body);
      final token = data['token'];

      // บันทึก Token ลงในเครื่อง
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);

      return token;
    } else {
      // ถ้าล้มเหลว (เช่น 401 Invalid credentials)
      final data = jsonDecode(response.body);
      throw Exception(data['error'] ?? 'Failed to login');
    }
  }

  // --- ฟังก์ชัน Register (เผื่อไว้) ---
  Future<void> register(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/register'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode != 201) {
      final data = jsonDecode(response.body);
      throw Exception(data['error'] ?? 'Failed to register');
    }
  }

  // --- ฟังก์ชัน Logout (เผื่อไว้) ---
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }
}