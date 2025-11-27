import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_config.dart';
import 'package:danhba/Screen/gan_day.dart';
import 'package:flutter/material.dart';
import 'package:danhba/l10n/app_localizations.dart';
// Firebase initialization removed
import 'Screen/muc_ua_thich.dart';
import 'Screen/danh_ba.dart';
import 'Screen/ban_phim.dart';
import 'bottom.dart';
import 'theme_controller.dart';
import 'Screen/auth_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    anonKey: SupabaseConfig.supabaseAnonKey,
  );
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
        final seed = const Color(0xFF2563EB); // Tailwind-ish blue
        final lightScheme = ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.light,
        );
        final darkScheme = ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        );

        final textTheme =
            Typography.material2021(platform: TargetPlatform.android).black
                .apply(fontSizeFactor: 1.0, fontFamily: null)
                .copyWith(
                  titleLarge: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                  titleMedium: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  bodyLarge: const TextStyle(fontSize: 16),
                  bodyMedium: const TextStyle(fontSize: 14),
                  labelLarge: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                );
        final darkTextTheme =
            Typography.material2021(platform: TargetPlatform.android).white
                .apply(fontSizeFactor: 1.0, fontFamily: null)
                .copyWith(
                  titleLarge: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                  titleMedium: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  bodyLarge: const TextStyle(fontSize: 16),
                  bodyMedium: const TextStyle(fontSize: 14),
                  labelLarge: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                );

        final lightTheme = ThemeData(
          useMaterial3: true,
          colorScheme: lightScheme,
          brightness: Brightness.light,
          scaffoldBackgroundColor: lightScheme.background,
          appBarTheme: AppBarTheme(
            backgroundColor: lightScheme.background,
            foregroundColor: lightScheme.onBackground,
            elevation: 0,
            centerTitle: false,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: lightScheme.surfaceVariant,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: lightScheme.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: lightScheme.outlineVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: lightScheme.primary, width: 1.4),
            ),
          ),
          textTheme: textTheme,
          splashFactory: InkSparkle.splashFactory,
          visualDensity: VisualDensity.standard,
        );
        final darkTheme = ThemeData(
          useMaterial3: true,
          colorScheme: darkScheme,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: darkScheme.background,
          appBarTheme: AppBarTheme(
            backgroundColor: darkScheme.background,
            foregroundColor: darkScheme.onBackground,
            elevation: 0,
            centerTitle: false,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: darkScheme.surfaceVariant.withOpacity(0.35),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: darkScheme.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: darkScheme.outlineVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: darkScheme.primary, width: 1.4),
            ),
          ),
          textTheme: darkTextTheme,
          splashFactory: InkSparkle.splashFactory,
          visualDensity: VisualDensity.standard,
        );
        return MaterialApp(
          title: 'Danh Bạ',
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'), // Cố định tiếng Việt
          routes: {'/home': (_) => const TrangChu(title: 'Trang chủ')},
          home: const AuthGate(),
        );
      },
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  Session? _session;

  @override
  void initState() {
    super.initState();
    final auth = Supabase.instance.client.auth;
    _session = auth.currentSession;
    auth.onAuthStateChange.listen((AuthState data) {
      setState(() {
        _session = data.session;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_session == null) return const AuthPage();
    return const TrangChu(title: 'Trang chủ');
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
