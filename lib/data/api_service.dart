// lib/data/api_service.dart

import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:device_info_plus/device_info_plus.dart';
import '../models/recipe_model.dart';

class ApiService {
  // --- PHẦN CẤU HÌNH ---
  static const String _localIpAddress = '10.24.114.26'; // ❗️ IP Hotspot của bạn
  static const String _androidEmulatorIp = '10.0.2.2';
  static const String _localhost = 'localhost';
  static const String _port = '3000';
  static String _baseUrl = '';

  static String get baseUrl {
    if (_baseUrl.isEmpty) {
      throw Exception(
          'ApiService chưa được khởi tạo. Hãy gọi ApiService.initialize() trong main.dart');
    }
    return _baseUrl;
  }

  static Future<void> initialize() async {
    try {
      if (kIsWeb) {
        _baseUrl = 'http://$_localhost:$_port/api';
      } else if (Platform.isAndroid) {
        DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        if (androidInfo.isPhysicalDevice) {
          _baseUrl = 'http://$_localIpAddress:$_port/api';
        } else {
          _baseUrl = 'http://$_androidEmulatorIp:$_port/api';
        }
      } else if (Platform.isIOS) {
        _baseUrl = 'http://$_localIpAddress:$_port/api';
      } else {
        _baseUrl = 'http://$_localhost:$_port/api';
      }
    } catch (e) {
      // Bỏ qua lỗi print()
      _baseUrl = 'http://$_localIpAddress:$_port/api';
    }
    // Bỏ qua lỗi print()
  }

  // --- API MÓN ĂN (USER) ---

  /// Lấy danh sách món ăn (Sửa: Thêm `search` query)
  Future<List<RecipeModel>> fetchRecipes(String category, {String? search}) async {
    final Map<String, dynamic> queryParams = {'category': category};
    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }
    final Uri url = Uri.parse('$baseUrl/recipes').replace(queryParameters: queryParams);

    // ❗️ SỬA: Thêm try-catch
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> jsonData =
        json.decode(utf8.decode(response.bodyBytes));
        return jsonData.map((item) => RecipeModel.fromJson(item)).toList();
      } else {
        throw Exception('Lỗi tải dữ liệu. Mã: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Không thể kết nối đến server. $e');
    }
  }

  Future<List<RecipeModel>> fetchSavedRecipes(String token) async {
    final Uri url = Uri.parse('$baseUrl/recipes/saved');
    // ❗️ SỬA: Thêm try-catch
    try {
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData =
        json.decode(utf8.decode(response.bodyBytes));
        return jsonData.map((item) => RecipeModel.fromJson(item)).toList();
      } else {
        throw Exception('Lỗi tải món ăn đã lưu.');
      }
    } catch (e) {
      rethrow; // Ném lại lỗi
    }
  }

  Future<void> saveRecipe(String token, String recipeId) async {
    final Uri url = Uri.parse('$baseUrl/recipes/save');
    // ❗️ SỬA: Thêm try-catch
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({'recipeId': recipeId}),
      );

      if (response.statusCode != 201) {
        final error = json.decode(response.body)['msg'];
        throw Exception(error ?? 'Lưu món ăn thất bại.');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> unsaveRecipe(String token, String recipeId) async {
    final Uri url = Uri.parse('$baseUrl/recipes/unsave/$recipeId');
    // ❗️ SỬA: Thêm try-catch
    try {
      final response = await http.delete(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode != 200) {
        final error = json.decode(response.body)['msg'];
        throw Exception(error ?? 'Xóa món ăn thất bại.');
      }
    } catch (e) {
      rethrow;
    }
  }

  // --- API XÁC THỰC ---

  Future<void> register(String email, String password) async {
    final Uri url = Uri.parse('$baseUrl/auth/register');
    // ❗️ SỬA: Thêm try-catch
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password}),
      );
      if (response.statusCode != 201) {
        final error = json.decode(response.body)['msg'];
        throw Exception(error ?? 'Đăng ký thất bại.');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final Uri url = Uri.parse('$baseUrl/auth/login');
    // ❗️ SỬA: Thêm try-catch
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password}),
      );
      if (response.statusCode == 200) {
        // Trả về Map<String, dynamic>
        return json.decode(response.body);
      } else {
        final error = json.decode(response.body)['msg'];
        throw Exception(error ?? 'Email hoặc mật khẩu không chính xác.');
      }
    } catch (e) {
      rethrow;
    }
  }

  // --- API CHO ADMIN ---

  Future<List<RecipeModel>> fetchAllRecipesForAdmin(String token, {String? search}) async {
    final Map<String, dynamic> queryParams = {};
    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }
    final Uri url = Uri.parse('$baseUrl/recipes').replace(queryParameters: queryParams);

    // ❗️ SỬA: Thêm try-catch
    try {
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData =
        json.decode(utf8.decode(response.bodyBytes));
        return jsonData.map((item) => RecipeModel.fromJson(item)).toList();
      } else {
        throw Exception('Lỗi tải danh sách món ăn cho admin.');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<RecipeModel> createRecipe(String token, Map<String, dynamic> recipeData) async {
    final Uri url = Uri.parse('$baseUrl/recipes');
    // ❗️ SỬA: Thêm try-catch
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(recipeData),
      );

      if (response.statusCode == 201) {
        return RecipeModel.fromJson(
            json.decode(utf8.decode(response.bodyBytes)));
      } else {
        final error = json.decode(response.body)['msg'];
        throw Exception(error ?? 'Tạo món ăn thất bại.');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<RecipeModel> updateRecipe(String token, String recipeId, Map<String, dynamic> recipeData) async {
    final Uri url = Uri.parse('$baseUrl/recipes/$recipeId');
    // ❗️ SỬA: Thêm try-catch
    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(recipeData),
      );

      if (response.statusCode == 200) {
        return RecipeModel.fromJson(
            json.decode(utf8.decode(response.bodyBytes)));
      } else {
        final error = json.decode(response.body)['msg'];
        throw Exception(error ?? 'Cập nhật món ăn thất bại.');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteRecipe(String token, String recipeId) async {
    final Uri url = Uri.parse('$baseUrl/recipes/$recipeId');
    // ❗️ SỬA: Thêm try-catch
    try {
      final response = await http.delete(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode != 200) {
        final error = json.decode(response.body)['msg'];
        throw Exception(error ?? 'Xóa món ăn thất bại.');
      }
    } catch (e) {
      rethrow;
    }
  }
}