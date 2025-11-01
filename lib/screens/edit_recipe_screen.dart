// lib/screens/edit_recipe_screen.dart (TẠO FILE MỚI)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/recipe_model.dart';
import '../providers/recipe_provider.dart';

class EditRecipeScreen extends StatefulWidget {
  static const routeName = '/edit-recipe';
  final RecipeModel? recipe; // null = Add mode, not-null = Edit mode

  const EditRecipeScreen({super.key, this.recipe});

  @override
  State<EditRecipeScreen> createState() => _EditRecipeScreenState();
}

class _EditRecipeScreenState extends State<EditRecipeScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Dùng Map để lưu dữ liệu form
  final Map<String, dynamic> _formData = {
    'name': '',
    'description': '',
    'imageUrl': '',
    'category': 'breakfast', // Giá trị mặc định
    'ingredients': '', // Sẽ là 1 string, mỗi dòng 1 nguyên liệu
    'instructions': '', // Sẽ là 1 string, mỗi dòng 1 hướng dẫn
  };

  // Các Controller để hiển thị dữ liệu (nếu là Edit mode)
  final _imageUrlController = TextEditingController();
  final _ingredientsController = TextEditingController();
  final _instructionsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.recipe != null) {
      // Edit mode: Gán dữ liệu cũ vào form
      final recipe = widget.recipe!;
      _formData['name'] = recipe.name;
      _formData['description'] = recipe.description;
      _formData['imageUrl'] = recipe.imageUrl;
      _formData['category'] = recipe.category; // Bạn cần đảm bảo model có category

      // Chuyển List<String> thành 1 String (xuống dòng)
      _formData['ingredients'] = recipe.ingredients.join('\n');
      _formData['instructions'] = recipe.instructions.join('\n');

      // Gán vào controller
      _imageUrlController.text = recipe.imageUrl;
      _ingredientsController.text = _formData['ingredients'];
      _instructionsController.text = _formData['instructions'];
    }
  }

  @override
  void dispose() {
    _imageUrlController.dispose();
    _ingredientsController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  // Hàm xử lý lưu form
  Future<void> _saveForm() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    _formKey.currentState!.save();
    setState(() => _isLoading = true);

    try {
      // Chuẩn bị dữ liệu gửi đi
      final Map<String, dynamic> recipeData = {
        'name': _formData['name'],
        'description': _formData['description'],
        'imageUrl': _formData['imageUrl'],
        'category': _formData['category'],
        // Chuyển string (phân cách bằng \n) về List<String>
        'ingredients': (_formData['ingredients'] as String)
            .split('\n')
            .where((s) => s.trim().isNotEmpty) // Lọc bỏ dòng trống
            .toList(),
        'instructions': (_formData['instructions'] as String)
            .split('\n')
            .where((s) => s.trim().isNotEmpty)
            .toList(),
      };

      final provider = Provider.of<RecipeProvider>(context, listen: false);

      if (widget.recipe == null) {
        // Add mode
        await provider.addRecipe(recipeData);
      } else {
        // Edit mode
        await provider.updateRecipe(widget.recipe!.id, recipeData);
      }

      if (mounted) Navigator.of(context).pop();

    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $error'), backgroundColor: Colors.red),
        );
      }
    }

    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.recipe == null ? 'Thêm món ăn' : 'Sửa món ăn'),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(color: Colors.white),
            )
          else
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveForm,
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Tên món ăn
              TextFormField(
                initialValue: _formData['name'],
                decoration: const InputDecoration(labelText: 'Tên món ăn'),
                textInputAction: TextInputAction.next,
                validator: (value) => (value == null || value.isEmpty) ? 'Không được để trống' : null,
                onSaved: (value) => _formData['name'] = value!,
              ),
              // Mô tả
              TextFormField(
                initialValue: _formData['description'],
                decoration: const InputDecoration(labelText: 'Mô tả'),
                textInputAction: TextInputAction.next,
                maxLines: 3,
                validator: (value) => (value == null || value.isEmpty) ? 'Không được để trống' : null,
                onSaved: (value) => _formData['description'] = value!,
              ),
              // Link ảnh
              TextFormField(
                controller: _imageUrlController,
                decoration: const InputDecoration(labelText: 'Link ảnh (URL)'),
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.url,
                validator: (value) => (value == null || value.isEmpty || !value.startsWith('http')) ? 'Link ảnh không hợp lệ' : null,
                onSaved: (value) => _formData['imageUrl'] = value!,
              ),
              // Thể loại (Category)
              DropdownButtonFormField<String>(
                value: _formData['category'],
                decoration: const InputDecoration(labelText: 'Thể loại'),
                items: ['breakfast', 'lunch', 'dinner', 'dessert']
                    .map((category) => DropdownMenuItem(
                  value: category,
                  child: Text(category),
                ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _formData['category'] = value!;
                  });
                },
              ),
              // Nguyên liệu
              TextFormField(
                controller: _ingredientsController,
                decoration: const InputDecoration(labelText: 'Nguyên liệu (mỗi món 1 dòng)'),
                maxLines: 5,
                keyboardType: TextInputType.multiline,
                onSaved: (value) => _formData['ingredients'] = value ?? '',
              ),
              // Hướng dẫn
              TextFormField(
                controller: _instructionsController,
                decoration: const InputDecoration(labelText: 'Hướng dẫn (mỗi bước 1 dòng)'),
                maxLines: 8,
                keyboardType: TextInputType.multiline,
                onSaved: (value) => _formData['instructions'] = value ?? '',
              ),
            ],
          ),
        ),
      ),
    );
  }
}