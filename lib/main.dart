import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'firebase_options.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/admin_pin_screen.dart';
import 'screens/home/dashboard_screen.dart';
import 'screens/home/admin_dashboard_screen.dart';
import 'screens/home/shop_dashboard_screen.dart';
import 'screens/rewards/leaderboard_screen.dart';
import 'screens/rewards/scan_history_screen.dart';
import 'screens/rewards/rewards_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/home/profile_screen.dart';
import 'screens/home/settings_screen.dart';
import 'screens/home/account_screen.dart';
import 'screens/home/edit_account_screen.dart';
import 'screens/scan_item_screen.dart';
import 'screens/eco_chart_screen.dart';
import 'screens/select_item_type_screen.dart';
import 'theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'screens/home/notifications_screen.dart';
import 'screens/home/privacy_screen.dart';
import 'screens/home/help_screen.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;

  void toggleTheme(bool isDark) {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }
}

void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    print('Flutter binding initialized');
    
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('Firebase initialized successfully');
    
    runApp(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: const MyApp(),
      ),
    );
  } catch (e) {
    print('Error during initialization: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    print('Building MyApp widget');
    return MaterialApp(
      title: 'EcoBin',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/forgot-password': (context) => const ForgotPasswordScreen(),
        '/admin-pin': (context) => const AdminPinScreen(),
        '/dashboard': (context) => const DashboardScreen(), // User dashboard
        '/dashboard-admin': (context) => const AdminDashboardScreen(),
        '/dashboard-shop': (context) => const ShopDashboardScreen(),
        '/leaderboard': (context) => const LeaderboardScreen(),
        '/scan-history': (context) => const ScanHistoryScreen(),
        '/rewards': (context) => const RewardsScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/account': (context) => const AccountScreen(),
        '/edit-account': (context) => const EditAccountScreen(),
        '/scan-item': (context) => const ScanItemScreen(),
        '/select-item-type': (context) => const SelectItemTypeScreen(),
        '/ecochart': (context) => const EcoChartScreen(),
        '/notifications': (context) => const NotificationsScreen(),
        '/privacy': (context) => const PrivacyScreen(),
        '/help': (context) => const HelpScreen(),
      },
    );
  }
}
