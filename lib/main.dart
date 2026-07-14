import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'providers/settings_provider.dart';
import 'providers/tx_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/settings_screen.dart';

// Cấu hình Firebase (tái dùng project chat-app-bt3, Firestore đang bật)
const firebaseOptions = FirebaseOptions(
  apiKey: 'AIzaSyAksV1Pb5iAiNcs6_HxwVGvIhKEBV25j50',
  appId: '1:473174833794:web:8cb5879b3a0baee30e929b',
  messagingSenderId: '473174833794',
  projectId: 'chat-app-bt3',
  authDomain: 'chat-app-bt3.firebaseapp.com',
  storageBucket: 'chat-app-bt3.firebasestorage.app',
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }
  await Firebase.initializeApp(options: firebaseOptions);
  runApp(const MyApp());
}

/// Tạo theme dùng chung cho light & dark, đồng bộ phong cách
ThemeData _buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF3D6FE5),
    brightness: brightness,
  );
  final baseText = ThemeData(brightness: brightness).textTheme;
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    textTheme: GoogleFonts.beVietnamProTextTheme(baseText),
    scaffoldBackgroundColor:
        isDark ? const Color(0xFF12161F) : const Color(0xFFEEF3FC),
    appBarTheme: AppBarTheme(
      backgroundColor: isDark ? const Color(0xFF1C1C26) : Colors.white,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: true,
      titleTextStyle: GoogleFonts.beVietnamPro(
        color: scheme.onSurface,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: isDark ? const Color(0xFF1C1C26) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark ? const Color(0xFF2A2A36) : const Color(0xFFF0EFF7),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: isDark ? const Color(0xFF1C1C26) : Colors.white,
      indicatorColor: scheme.primaryContainer,
      elevation: 3,
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TxProvider()..load()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()..load()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: 'Quản lý chi tiêu',
            debugShowCheckedModeBanner: false,
            themeMode: settings.themeMode, // dark mode
            theme: _buildTheme(Brightness.light),
            darkTheme: _buildTheme(Brightness.dark),
            home: const AuthGate(),
          );
        },
      ),
    );
  }
}

/// Cổng xác thực: chưa đăng nhập -> LoginScreen, đã đăng nhập -> RootScreen
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasData) {
          // Đã đăng nhập -> nạp lại dữ liệu của tài khoản này rồi vào app
          return const RootScreen();
        }
        return const LoginScreen();
      },
    );
  }
}

/// Màn hình gốc với BottomNavigationBar: Trang chủ, Thống kê, Cài đặt
class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _index = 0;
  final _screens = const [HomeScreen(), StatsScreen(), SettingsScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Trang chủ',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Thống kê',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Cài đặt',
          ),
        ],
      ),
    );
  }
}
