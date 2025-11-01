// lib/models/recipe_model.dart

abstract class Recipe {
  String get id; // MỚI: Thêm ID để định danh
  String get name;
  String get description;
  String get imageUrl;
  List<String> get ingredients;
  List<String> get instructions;
}

// LƯU Ý: Chúng ta sẽ hợp nhất tất cả các lớp thành một lớp RecipeModel duy nhất
// để dễ quản lý và không cần phân biệt khi lấy dữ liệu từ API.

class RecipeModel implements Recipe {
  @override
  final String id;
  @override
  final String name;
  @override
  final String description;
  @override
  final String imageUrl;
  @override
  final List<String> ingredients;
  @override
  final List<String> instructions;

  // ❗️ THÊM MỚI: Thêm trường category
  // Chúng ta không thêm @override vì nó không có trong abstract class Recipe
  final String category;

  RecipeModel({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.ingredients,
    required this.instructions,
    required this.category, // ❗️ THÊM MỚI: Thêm vào constructor
  });

  // MỚI: Factory constructor để tạo một Recipe từ JSON.
  // Đây là phần quan trọng nhất để làm việc với API.
  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    return RecipeModel(
      id: json['_id'] as String, // MongoDB dùng '_id'
      name: json['name'] as String,
      description: json['description'] as String,
      imageUrl: json['imageUrl'] as String,
      // Chuyển đổi danh sách dynamic thành danh sách String
      ingredients: List<String>.from(json['ingredients']),
      instructions: List<String>.from(json['instructions']),
      // ❗️ THÊM MỚI: Lấy category từ JSON
      category: json['category'] as String? ?? 'breakfast', // Gán mặc định nếu null
    );
  }
}