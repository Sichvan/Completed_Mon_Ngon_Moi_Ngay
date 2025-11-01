// lib/screens/breakfast.dart (ĐÃ SỬA)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/api_service.dart';
import '../models/recipe_model.dart'; // ❗️ SỬA: Đảm bảo import đúng
import '../providers/auth_provider.dart';
import 'recipe_detail_screen.dart';

class BreakfastPage extends StatefulWidget {
  const BreakfastPage({super.key});

  @override
  State<BreakfastPage> createState() => _BreakfastPageState();
}

class _BreakfastPageState extends State<BreakfastPage> {
  final ApiService _apiService = ApiService();
  // ❗️ SỬA: Đổi Recipe -> RecipeModel
  late Future<List<RecipeModel>> _recipesFuture;
  List<RecipeModel> _allRecipes = [];
  List<RecipeModel> _filteredRecipes = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  void _loadRecipes() {
    _recipesFuture = _apiService.fetchRecipes('breakfast');
    _recipesFuture.then((recipes) {
      if (mounted) {
        setState(() {
          _allRecipes = recipes;
          _filteredRecipes = recipes;
        });
      }
    });
  }

  void _filterRecipes(String query) {
    final lowerQuery = query.toLowerCase();
    setState(() {
      _filteredRecipes = _allRecipes.where((recipe) {
        return recipe.name.toLowerCase().contains(lowerQuery);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ăn sáng')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              onChanged: _filterRecipes,
              decoration: InputDecoration(
                hintText: 'Tìm món ăn...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _filterRecipes('');
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Theme.of(context).brightness == Brightness.light
                    ? Colors.white
                    : Colors.black26,
              ),
            ),
          ),
          Expanded(
            // ❗️ SỬA: Đổi Recipe -> RecipeModel
            child: FutureBuilder<List<RecipeModel>>(
              future: _recipesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('${snapshot.error}'));
                }
                if (_filteredRecipes.isEmpty) {
                  return const Center(child: Text('Không tìm thấy món ăn nào!'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                  itemCount: _filteredRecipes.length,
                  itemBuilder: (context, index) {
                    final recipe = _filteredRecipes[index];
                    return _buildRecipeItem(context, recipe);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ❗️ SỬA: Đổi Recipe -> RecipeModel
  Widget _buildRecipeItem(BuildContext context, RecipeModel recipe) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        // ❗️ QUAN TRỌNG: Đảm bảo RecipeDetailScreen cũng chấp nhận RecipeModel
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => RecipeDetailScreen(recipe: recipe))),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: Image.network(
                  recipe.imageUrl,
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 100, height: 100, color: Colors.grey[200],
                    child: const Icon(Icons.image_not_supported, color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.name,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      recipe.description,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.bookmark_add_outlined),
                color: Theme.of(context).colorScheme.secondary,
                tooltip: 'Lưu món ăn',
                onPressed: () async {
                  if (!authProvider.isLoggedIn) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng đăng nhập để lưu món ăn!')));
                    Navigator.pushNamed(context, '/login');
                  } else {
                    try {
                      // recipe.id bây giờ đã đúng kiểu
                      await _apiService.saveRecipe(authProvider.token!, recipe.id);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Đã lưu món "${recipe.name}"!')));
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lỗi: Món ăn có thể đã được lưu.')));
                    }
                  }
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}