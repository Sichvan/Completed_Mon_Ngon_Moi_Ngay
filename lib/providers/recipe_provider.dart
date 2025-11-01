// lib/providers/recipe_provider.dart (TẠO FILE MỚI)

import 'package:flutter/material.dart';
import '../models/recipe_model.dart';
import '../data/api_service.dart';

class RecipeProvider with ChangeNotifier {
  List<RecipeModel> _items = [];
  final String? _token; // Token để xác thực API
  final ApiService _apiService = ApiService();

  RecipeProvider(this._token, this._items);

  List<RecipeModel> get items => [..._items];

  // Lấy danh sách món ăn (cho admin)
  Future<void> fetchRecipes({String? search}) async {
    if (_token == null) return;
    try {
      _items = await _apiService.fetchAllRecipesForAdmin(_token!, search: search);
      notifyListeners();
    } catch (error) {
      print(error);
      // Xử lý lỗi
    }
  }

  // Thêm món ăn
  Future<void> addRecipe(Map<String, dynamic> recipeData) async {
    if (_token == null) return;
    try {
      final newRecipe = await _apiService.createRecipe(_token!, recipeData);
      _items.add(newRecipe);
      notifyListeners();
    } catch (error) {
      print(error);
      rethrow; // Ném lỗi ra để EditRecipeScreen xử lý
    }
  }

  // Cập nhật món ăn
  Future<void> updateRecipe(String id, Map<String, dynamic> recipeData) async {
    if (_token == null) return;
    try {
      final updatedRecipe = await _apiService.updateRecipe(_token!, id, recipeData);
      final recipeIndex = _items.indexWhere((recipe) => recipe.id == id);
      if (recipeIndex >= 0) {
        _items[recipeIndex] = updatedRecipe;
        notifyListeners();
      }
    } catch (error) {
      print(error);
      rethrow;
    }
  }

  // Xóa món ăn
  Future<void> deleteRecipe(String id) async {
    if (_token == null) return;
    try {
      await _apiService.deleteRecipe(_token!, id);
      _items.removeWhere((recipe) => recipe.id == id);
      notifyListeners();
    } catch (error) {
      print(error);
      rethrow;
    }
  }
}