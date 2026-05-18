import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/user/home_screen.dart';
import 'screens/user/my_bookings_screen.dart';
import 'screens/user/profile_screen.dart';

import 'admin/admin_dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);

  runApp(const CarRentalApp());
}

class CarRentalApp extends StatelessWidget {
  const CarRentalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DriveEasy - Sewa Mobil',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A237E),
          brightness: Brightness.light,
        ),

        useMaterial3: true,
        fontFamily: 'Roboto',

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A237E),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),

      initialRoute: '/',

      routes: {
        '/': (ctx) => const SplashScreen(),

        '/login': (ctx) => const LoginScreen(),

        '/register': (ctx) => const RegisterScreen(),

        '/home': (ctx) => const HomeScreen(),

        '/my-bookings': (ctx) => const MyBookingsScreen(),

        '/profile': (ctx) => const ProfileScreen(),

        '/admin': (ctx) => const AdminDashboardScreen(),
      },
    );
  }
}
