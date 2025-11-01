// lib/screens/admin_screen.dart (ĐÃ XÓA HOÀN TOÀN DRAWER)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/recipe_provider.dart';
import '../models/recipe_model.dart';
import 'edit_recipe_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final ThemeMode themeMode;

  const AdminHomeScreen({
    super.key,
    required this.onToggleTheme,
    required this.themeMode,
  });

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  late Future<void> _fetchRecipesFuture;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchRecipesFuture = _fetchRecipes();
  }

  Future<void> _fetchRecipes({String? search}) {
    return Provider.of<RecipeProvider>(context, listen: false).fetchRecipes(search: search);
  }

  void _runSearch() {
    setState(() {
      _searchQuery = _searchController.text;
      _fetchRecipesFuture = _fetchRecipes(search: _searchQuery);
    });
  }

  Future<void> _confirmDelete(BuildContext context, String recipeId) async {
    final didRequestDelete = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Bạn chắc chắn?'),
        content: const Text('Bạn có muốn xóa món ăn này không?'),
        actions: [
          TextButton(
            child: const Text('Không'),
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          TextButton(
            child: const Text('Có'),
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (didRequestDelete == true) {
      try {
        await Provider.of<RecipeProvider>(context, listen: false).deleteRecipe(recipeId);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã xóa món ăn'), backgroundColor: Colors.green),
        );
      } catch (error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Xóa thất bại: $error'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _navigateEditScreen(RecipeModel? recipe) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditRecipeScreen(recipe: recipe),
      ),
    ).then((_) {
      setState(() {
        _fetchRecipesFuture = _fetchRecipes(search: _searchQuery);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Tiêu đề
        title: _isSearching
            ? TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
              hintText: 'Tìm kiếm món ăn...',
              border: InputBorder.none,
              hintStyle: TextStyle(color: Colors.white70)
          ),
          style: const TextStyle(color: Colors.white),
          onSubmitted: (_) => _runSearch(),
        )
            : const Text('Quản lý món ăn'),

        // Nút 3 gạch (hamburger) sẽ tự động biến mất
        // vì chúng ta đã xóa 'drawer' ở bên dưới

        // Các nút hành động
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Thêm món ăn mới',
            onPressed: () => _navigateEditScreen(null),
          ),
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            tooltip: 'Tìm kiếm',
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  _runSearch();
                }
              });
            },
          ),
          IconButton(
            icon: Icon(widget.themeMode == ThemeMode.light ? Icons.dark_mode : Icons.light_mode),
            tooltip: 'Đổi giao diện',
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Đăng xuất',
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
            },
          ),
        ],
      ),

      // ❗️❗️ SỬA LỖI TẠI ĐÂY:
      // Toàn bộ khối 'drawer: Drawer(...)' đã bị xóa.
      // drawer: Drawer( ... ), // <-- ĐÃ XÓA

      body: FutureBuilder(
        future: _fetchRecipesFuture,
        builder: (ctx, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          } else {
            return Consumer<RecipeProvider>(
              builder: (ctx, recipeData, child) {
                if (recipeData.items.isEmpty) {
                  return const Center(child: Text('Không tìm thấy món ăn nào.'));
                }
                return RefreshIndicator(
                  onRefresh: () => _fetchRecipes(search: _searchQuery),
                  child: ListView.builder(
                    itemCount: recipeData.items.length,
                    itemBuilder: (ctx, i) {
                      final recipe = recipeData.items[i];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: NetworkImage(recipe.imageUrl),
                        ),
                        title: Text(recipe.name),
                        trailing: SizedBox(
                          width: 100,
                          child: Row(
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit, color: Theme.of(context).primaryColor),
                                onPressed: () => _navigateEditScreen(recipe),
                              ),
                              IconButton(
                                icon: Icon(Icons.delete, color: Theme.of(context).colorScheme.error),
                                onPressed: () => _confirmDelete(context, recipe.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}