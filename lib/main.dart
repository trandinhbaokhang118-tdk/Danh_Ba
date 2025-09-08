import 'package:firebase_core/firebase_core.dart'; // thêm thư viện firebase_core
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'Screen/auth_page.dart';
import 'package:danhba/Screen/gan_day.dart';
import 'package:flutter/material.dart';
import 'package:danhba/l10n/app_localizations.dart';
// removed platform gating; Firebase initializes with DefaultFirebaseOptions
import 'Screen/muc_ua_thich.dart';
import 'Screen/danh_ba.dart';
import 'Screen/ban_phim.dart';
import 'bottom.dart';
import 'theme_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Khởi tạo Firebase cho tất cả nền tảng với cấu hình từ firebase_options.dart
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeController.instance,
      builder: (context, _) {
        final isDark = ThemeController.instance.isDark;
        final lightTheme = ThemeData(
          brightness: Brightness.light,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
          ),
          inputDecorationTheme: const InputDecorationTheme(),
        );
        final darkTheme = ThemeData(
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.dark,
          ),
          scaffoldBackgroundColor: Colors.black87,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.black87,
            foregroundColor: Colors.white,
          ),
        );
        return MaterialApp(
          title: 'Danh Bạ',
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'), // Cố định tiếng Việt
          home: StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  backgroundColor: Colors.black87,
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.data == null) {
                return const AuthPage();
              }
              return const TrangChu(title: 'Trang chủ');
            },
          ),
        );
      },
    );
  }
}

class TrangChu extends StatefulWidget {
  const TrangChu({super.key, required this.title});

  final String title;

  @override
  State<TrangChu> createState() => _TrangChuState();
}

class _TrangChuState extends State<TrangChu> {
  int _currentIndex = 2; // Mặc định vào tab Danh Bạ sau đăng nhập

  // Danh sách các màn hình
  final List<Widget> _screens = [
    const MucUaThich(),
    const GanDay(),
    const DanhBa(),
    const BanPhimPage(),
  ];

  void _onNavTap(int index) {
    setState(() {
      _currentIndex = index; // Cập nhật chỉ mục khi nhấn
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeController.instance.isDark;
    return Scaffold(
      backgroundColor: isDark ? Colors.black87 : Colors.white,
      appBar: null,
      body: _screens[_currentIndex], // Hiển thị màn hình theo currentIndex

      bottomNavigationBar: AppBottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
      ), // Một dòng gọi BottomNavigationBar
    );
  }
}
