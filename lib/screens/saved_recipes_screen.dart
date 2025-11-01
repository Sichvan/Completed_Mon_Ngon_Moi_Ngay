// lib/screens/saved_recipes_screen.dart (ĐÃ SỬA)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/api_service.dart';
import '../models/recipe_model.dart';
import '../providers/auth_provider.dart';
import 'recipe_detail_screen.dart';

class SavedRecipesPage extends StatefulWidget {
  const SavedRecipesPage({super.key});

  @override
  State<SavedRecipesPage> createState() => _SavedRecipesPageState();
}

class _SavedRecipesPageState extends State<SavedRecipesPage> {
  final ApiService _apiService = ApiService();

  // ❗️ SỬA LỖI LOADING:
  // 1. Đổi 'Recipe' -> 'RecipeModel'
  // 2. Bỏ 'late' và cho phép 'null'
  Future<List<RecipeModel>>? _recipesFuture;

  List<RecipeModel> _allRecipes = [];
  List<RecipeModel> _filteredRecipes = [];
  final TextEditingController _searchController = TextEditingController();

  // ❗️ SỬA LỖI LOADING:
  // 3. Dùng didChangeDependencies() thay vì initState
  //    để có thể gọi Provider.of(context) một cách an toàn
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Chỉ load 1 lần khi _recipesFuture là null
    if (_recipesFuture == null) {
      _loadSavedRecipes();
    }
  }

  // ❗️ SỬA LỖI LOADING:
  // 4. Hàm _loadSavedRecipes giờ gán trực tiếp cho _recipesFuture
  //    Hàm này không còn là async void, mà nó điều khiển Future
  void _loadSavedRecipes() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (!authProvider.isLoggedIn) {
      setState(() {
        _recipesFuture = Future.value([]); // Gán một Future rỗng
      });
      return;
    }

    // Gán Future cho biến state
    final future = _apiService.fetchSavedRecipes(authProvider.token!);
    setState(() {
      _recipesFuture = future;
    });

    // Khi Future hoàn thành, cập nhật danh sách local
    future.then((recipes) {
      if (mounted) {
        setState(() {
          _allRecipes = recipes;
          _filteredRecipes = recipes;
        });
      }
    }).catchError((error) {
      // Bắt lỗi nếu API fail, FutureBuilder sẽ hiển thị lỗi
      if (mounted) {
        setState(() {
          // Gán lại future để FutureBuilder có thể build lại với snapshot.hasError
          _recipesFuture = Future.error(error);
        });
      }
    });
  }

  // Hàm này được gọi khi đăng nhập từ trong trang này
  void _onLoginSuccess() {
    // Đặt _recipesFuture = null để didChangeDependencies() biết cần load lại
    // (nhưng didChangeDependencies sẽ không tự chạy)
    // Tốt hơn là gọi thẳng _loadSavedRecipes()
    _loadSavedRecipes();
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
    final authProvider = Provider.of<AuthProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Món ăn đã lưu')),
      body: authProvider.isLoggedIn
          ? _buildRecipeList()
          : _buildLoginPrompt(),
    );
  }

  Widget _buildLoginPrompt() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.bookmark_border, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          const Text(
            'Đăng nhập để xem các món ăn đã lưu',
            style: TextStyle(fontSize: 18, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, '/login').then((_) {
                // Sau khi đăng nhập, gọi hàm _onLoginSuccess
                if (Provider.of<AuthProvider>(context, listen: false).isLoggedIn) {
                  _onLoginSuccess();
                }
              });
            },
            child: const Text('Đăng nhập'),
          )
        ],
      ),
    );
  }

  Widget _buildRecipeList() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            controller: _searchController,
            onChanged: _filterRecipes,
            decoration: InputDecoration(
              hintText: 'Tìm trong món ăn đã lưu...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  _filterRecipes('');
                },
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
                return Center(child: Text('Lỗi: ${snapshot.error}'));
              }
              // snapshot.data có thể null, nhưng _allRecipes thì không
              if (_allRecipes.isEmpty) {
                return const Center(child: Text('Bạn chưa lưu món ăn nào.'));
              }
              if (_filteredRecipes.isEmpty && _searchController.text.isNotEmpty) {
                return const Center(child: Text('Không tìm thấy món ăn nào khớp.'));
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                itemCount: _filteredRecipes.length,
                itemBuilder: (context, index) {
                  final recipe = _filteredRecipes[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6.0),
                    child: ListTile(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              RecipeDetailScreen(recipe: recipe),
                        ),
                      ),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8.0),
                        child: Image.network(
                          recipe.imageUrl,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(recipe.name,
                          style:
                          const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(recipe.description,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        onPressed: () {
                          _showDeleteConfirmation(recipe);
                        },
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // ❗️ SỬA: Đổi Recipe -> RecipeModel
  void _showDeleteConfirmation(RecipeModel recipe) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc chắn muốn xóa món "${recipe.name}"?'),
        actions: [
          TextButton(
            child: const Text('Hủy'),
            onPressed: () {
              Navigator.of(ctx).pop();
            },
          ),
          TextButton(
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
            onPressed: () {
              Navigator.of(ctx).pop();
              _performDelete(recipe);
            },
          ),
        ],
      ),
    );
  }

  // ❗️ SỬA: Đổi Recipe -> RecipeModel
  Future<void> _performDelete(RecipeModel recipe) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!authProvider.isLoggedIn) return;
    final token = authProvider.token!;

    try {
      await _apiService.unsaveRecipe(token, recipe.id);
      setState(() {
        _allRecipes.removeWhere((r) => r.id == recipe.id);
        _filteredRecipes.removeWhere((r) => r.id == recipe.id);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã xóa "${recipe.name}"'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi: Không thể xóa ${recipe.name}. Vui lòng thử lại.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}