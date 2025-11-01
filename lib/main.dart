// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/recipe_provider.dart'; // ❗️ Thêm provider mới

import 'screens/breakfast.dart';
import 'screens/dessert.dart';
import 'screens/dinner.dart';
import 'screens/lunch.dart';
import 'screens/login_screen.dart';
import 'screens/saved_recipes_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/admin_screen.dart'; // ❗️ Thêm màn hình admin
import 'screens/edit_recipe_screen.dart'; // ❗️ Thêm màn hình sửa

import 'theme/dark_light.dart';
import 'data/api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiService.initialize();

  // Sửa: Thêm RecipeProvider
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (ctx) => AuthProvider(),
        ),
        // Thêm ProxyProvider để RecipeProvider có thể lấy token từ AuthProvider
        ChangeNotifierProxyProvider<AuthProvider, RecipeProvider>(
          create: (ctx) => RecipeProvider(null, []), // Khởi tạo rỗng
          update: (ctx, auth, previousRecipes) => RecipeProvider(
            auth.token, // Lấy token từ AuthProvider
            previousRecipes == null ? [] : previousRecipes.items,
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;
  late Future<void> _authCheckFuture;

  @override
  void initState() {
    super.initState();
    _authCheckFuture = Provider.of<AuthProvider>(context, listen: false).tryAutoLogin();
  }

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Món Ngon Mỗi Ngày',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: _themeMode,
      home: FutureBuilder(
        future: _authCheckFuture,
        builder: (ctx, authResultSnapshot) {
          if (authResultSnapshot.connectionState == ConnectionState.waiting) {
            return const SplashScreen();
          } else {
            // ❗️ SỬA: Dùng Consumer để kiểm tra vai trò (role)
            return Consumer<AuthProvider>(
              builder: (context, auth, _) {
                if (auth.isLoggedIn && auth.isAdmin) {
                  // 1. Nếu đã đăng nhập VÀ là Admin -> Vào trang Admin
                  return AdminHomeScreen(
                    onToggleTheme: _toggleTheme,
                    themeMode: _themeMode,
                  );
                }
                // 2. Các trường hợp còn lại (chưa đăng nhập, là user thường)
                return HomePage(
                  onToggleTheme: _toggleTheme,
                  themeMode: _themeMode,
                );
              },
            );
          }
        },
      ),
      routes: {
        // ... (các routes cũ giữ nguyên) ...
        '/breakfast': (context) => const BreakfastPage(),
        '/dessert': (context) => const DessertPage(),
        '/dinner': (context) => const DinnerPage(),
        '/lunch': (context) => const LunchPage(),
        '/login': (context) => const LoginPage(),
        '/saved_recipes': (context) => const SavedRecipesPage(),

        // Thêm route cho màn hình sửa
        EditRecipeScreen.routeName: (context) => const EditRecipeScreen(),
      },
    );
  }
}

// Class HomePage (Giữ nguyên code gốc của bạn)
class HomePage extends StatelessWidget {
  final VoidCallback onToggleTheme;
  final ThemeMode themeMode;

  const HomePage({
    super.key,
    required this.onToggleTheme,
    required this.themeMode,
  });

  Widget _buildMealSection(BuildContext context, String title, String imagePath, String route) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        height: 200,
        margin: const EdgeInsets.all(10),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.0),
              child: Image.network(imagePath, fit: BoxFit.cover, width: double.infinity, height: 200),
            ),
            Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.0),
                  color: Colors.black.withOpacity(0.5)
              ),
              child: Text(
                title,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('MÓN NGON MỖI NGÀY'),
            actions: [
              IconButton(
                icon: Icon(themeMode == ThemeMode.light ? Icons.dark_mode : Icons.light_mode),
                onPressed: onToggleTheme,
              ),
            ],
          ),
          drawer: Drawer(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                DrawerHeader(
                  decoration: BoxDecoration(color: Theme.of(context).primaryColor),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Món ngon mỗi ngày', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                        if (auth.isLoggedIn && auth.userEmail != null) ...[
                          const SizedBox(height: 8),
                          Text(auth.userEmail!, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                        ],
                      ],
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.bookmark_border),
                  title: const Text('Món ăn đã lưu'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/saved_recipes');
                  },
                ),
                const Divider(),
                ListTile(
                  leading: Icon(auth.isLoggedIn ? Icons.logout : Icons.login),
                  title: Text(auth.isLoggedIn ? 'Đăng xuất' : 'Đăng nhập'),
                  onTap: () {
                    Navigator.pop(context);
                    if (auth.isLoggedIn) {
                      auth.logout();
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã đăng xuất!')));
                    } else {
                      Navigator.pushNamed(context, '/login');
                    }
                  },
                ),
              ],
            ),
          ),
          body: child,
        );
      },
      child: ListView(
        children: [
          _buildMealSection(context, 'Món tráng miệng', 'https://cdn.tgdd.vn/Files/2021/08/20/1376549/top-15-mon-trang-mieng-viet-nam-ngon-nhat-ma-ban-nen-biet-202108201447315646.jpg', '/dessert'),
          _buildMealSection(context, 'Món ăn sáng', 'https://cdn.tgdd.vn/Files/2021/01/08/1318829/tong-hop-nhung-quan-an-sang-ngon-bo-re-o-sai-gon-202210302323027872.jpg', '/breakfast'),
          _buildMealSection(context, 'Món ăn trưa', 'https://cdn.tgdd.vn/Files/2021/01/12/1319721/tong-hop-5-quan-an-trua-ngon-dan-van-phong-ghe-nhieu-nhat-o-sai-gon-202210121121076009.jpg', '/lunch'),
          _buildMealSection(context, 'Món ăn tối', 'https://cdn.tgdd.vn/Files/2022/08/26/1460112/sai-gon-an-toi-mon-gi-10-quan-an-toi-ngon-tai-sai-gon-202208262030536082.jpg', '/dinner'),
        ],
      ),
    );
  }
}