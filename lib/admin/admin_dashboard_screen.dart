import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';

import 'admin_bookings_screen.dart';
import 'admin_payments_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final u = await AuthService.getUser();
    setState(() => _user = u);
  }

  Future<void> _logout() async {
    await AuthService.logout();

    if (!mounted) return;

    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],

      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header Admin
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),

                decoration: const BoxDecoration(
                  color: Color(0xFF1A237E),

                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,

                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            const Text(
                              'Panel Admin 🛡️',

                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),

                            Text(
                              _user?.name ?? 'Admin',

                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        IconButton(
                          onPressed: _logout,

                          icon: const Icon(Icons.logout, color: Colors.white70),

                          tooltip: 'Logout',
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Container(
                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),

                        borderRadius: BorderRadius.circular(14),
                      ),

                      child: const Row(
                        children: [
                          Icon(
                            Icons.admin_panel_settings,
                            color: Colors.white,
                            size: 28,
                          ),

                          SizedBox(width: 12),

                          Text(
                            'DriveEasy Admin Dashboard',

                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(20),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    const Text(
                      'Menu Admin',

                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _menuCard(
                            icon: Icons.calendar_month,

                            title: 'Kelola Booking',

                            subtitle: 'Konfirmasi & batalkan',

                            color: const Color(0xFF1565C0),

                            onTap: () => Navigator.push(
                              context,

                              MaterialPageRoute(
                                builder: (_) => const AdminBookingsScreen(),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 14),

                        Expanded(
                          child: _menuCard(
                            icon: Icons.payment,

                            title: 'Verifikasi Bayar',

                            subtitle: 'Approve pembayaran',

                            color: const Color(0xFF2E7D32),

                            onTap: () => Navigator.push(
                              context,

                              MaterialPageRoute(
                                builder: (_) => const AdminPaymentsScreen(),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: _menuCard(
                            icon: Icons.directions_car,

                            title: 'Data Mobil',

                            subtitle: 'Lihat armada',

                            color: const Color(0xFF6A1B9A),

                            onTap: () {},
                          ),
                        ),

                        const SizedBox(width: 14),

                        Expanded(
                          child: _menuCard(
                            icon: Icons.people,

                            title: 'Data User',

                            subtitle: 'Manajemen user',

                            color: const Color(0xFFBF360C),

                            onTap: () {},
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        padding: const EdgeInsets.all(18),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius: BorderRadius.circular(16),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Container(
              width: 48,
              height: 48,

              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),

                borderRadius: BorderRadius.circular(12),
              ),

              child: Icon(icon, color: color, size: 26),
            ),

            const SizedBox(height: 12),

            Text(
              title,

              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),

            const SizedBox(height: 3),

            Text(
              subtitle,

              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
