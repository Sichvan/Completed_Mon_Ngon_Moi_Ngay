// lib/providers/auth_provider.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/api_service.dart';

class AuthProvider with ChangeNotifier {
  String? _token;
  String? _userEmail;
  String? _role; // Sẽ lưu vai trò người dùng ('admin' hoặc 'user')
  final ApiService _apiService = ApiService();
  Timer? _authTimer;

  // Getters
  bool get isLoggedIn => _token != null;
  String? get token => _token;
  String? get userEmail => _userEmail;
  bool get isAdmin => _role == 'admin'; // Getter kiểm tra admin

  /// Đăng ký tài khoản mới
  Future<void> register(String email, String password) async {
    await _apiService.register(email, password);
  }

  /// Đăng nhập và lưu thông tin người dùng
  Future<void> login(String email, String password) async {
    try {
      final authData = await _apiService.login(email, password);
      _token = authData['token'];
      _userEmail = authData['email'];

      // ❗️ SỬA LỖI (CRASH) TẠI ĐÂY:
      // Gán vai trò. Nếu server trả về 'role' là null (do tài khoản cũ),
      // thì mặc định gán là 'user' để tránh bị crash.
      _role = authData['role'] as String? ?? 'user';

      _autoLogout();
      notifyListeners(); // Thông báo cho UI cập nhật

      // Lưu thông tin vào bộ nhớ máy
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('authToken', _token!);
      await prefs.setString('userEmail', _userEmail!);

      // Giờ đây _role đã có giá trị mặc định ('user') nên sẽ không bao giờ null
      await prefs.setString('userRole', _role!);

    } catch (error) {
      rethrow; // Ném lỗi ra để UI (login_screen) xử lý
    }
  }

  /// Tự động đăng nhập khi người dùng mở lại ứng dụng
  Future<bool> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('authToken')) {
      return false;
    }

    _token = prefs.getString('authToken');
    _userEmail = prefs.getString('userEmail');
    _role = prefs.getString('userRole'); // Tải vai trò đã lưu

    // Nếu 1 trong 3 thông tin này bị thiếu (do đăng nhập cũ, hoặc lỗi)
    // thì sẽ bắt đăng nhập lại.
    if (_token == null || _userEmail == null || _role == null) {
      return false;
    }

    notifyListeners();
    _autoLogout();
    return true;
  }

  /// Đăng xuất và xóa thông tin người dùng
  Future<void> logout() async {
    _token = null;
    _userEmail = null;
    _role = null; // Xóa vai trò
    if (_authTimer != null) {
      _authTimer!.cancel();
      _authTimer = null;
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('authToken');
    await prefs.remove('userEmail');
    await prefs.remove('userRole'); // Xóa vai trò khỏi bộ nhớ
  }

  /// Tự động đăng xuất khi token hết hạn
  void _autoLogout() {
    if (_authTimer != null) _authTimer!.cancel();
    // Backend đang set token hết hạn sau 1 giờ (3600 giây)
    const timeToExpiry = Duration(seconds: 3600);
    _authTimer = Timer(timeToExpiry, logout);
  }
}