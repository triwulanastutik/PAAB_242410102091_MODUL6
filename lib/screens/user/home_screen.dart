import 'package:flutter/material.dart';

import '../../models/car_model.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/car_service.dart';
import '../../widgets/car_card.dart';
import 'car_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<CarModel> _cars = [];

  bool _isLoading = true;

  UserModel? _user;

  final TextEditingController _searchCtrl = TextEditingController();

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      if (mounted) {
        setState(() {
          _isLoading = true;
        });
      }

      print('LOAD DATA START');

      _user = await AuthService.getUser();

      print('USER: ${_user?.name}');

      _cars = await CarService.getCars();

      print('JUMLAH MOBIL: ${_cars.length}');
    } catch (e) {
      print('ERROR LOAD DATA: $e');

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal memuat data: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }

      print('LOAD DATA FINISH');
    }
  }

  Future<void> _search(String q) async {
    try {
      if (mounted) {
        setState(() {
          _isLoading = true;
        });
      }

      print('SEARCH: $q');

      _cars = await CarService.getCars(search: q);

      print('HASIL SEARCH: ${_cars.length}');
    } catch (e) {
      print('ERROR SEARCH: $e');

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Gagal mencari mobil')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],

      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,

        onDestinationSelected: (i) {
          setState(() {
            _currentIndex = i;
          });

          if (i == 1) {
            Navigator.pushNamed(context, '/my-bookings');
          }

          if (i == 2) {
            Navigator.pushNamed(context, '/profile');
          }
        },

        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),

          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Booking Saya',
          ),

          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],

        indicatorColor: const Color(0xFF1A237E).withOpacity(0.1),
      ),

      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),

              decoration: const BoxDecoration(
                color: Color(0xFF1A237E),

                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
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
                            'Selamat Datang 👋',

                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),

                          Text(
                            _user?.name ?? 'Pengguna',

                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      CircleAvatar(
                        backgroundColor: Colors.white,

                        child: Text(
                          (_user?.name ?? 'U')[0].toUpperCase(),

                          style: const TextStyle(
                            color: Color(0xFF1A237E),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // SEARCH
                  TextField(
                    controller: _searchCtrl,

                    onSubmitted: _search,

                    decoration: InputDecoration(
                      hintText: 'Cari mobil impianmu...',

                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF1A237E),
                      ),

                      suffixIcon: IconButton(
                        icon: const Icon(Icons.clear, size: 18),

                        onPressed: () {
                          _searchCtrl.clear();
                          _loadData();
                        },
                      ),

                      filled: true,
                      fillColor: Colors.white,

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),

                        borderSide: BorderSide.none,
                      ),

                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    ),
                  ),
                ],
              ),
            ),

            // CONTENT
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF1A237E),
                      ),
                    )
                  : _cars.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,

                        children: [
                          Icon(Icons.search_off, size: 64, color: Colors.grey),

                          SizedBox(height: 12),

                          Text(
                            'Tidak ada mobil ditemukan',

                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadData,

                      color: const Color(0xFF1A237E),

                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),

                        itemCount: _cars.length,

                        itemBuilder: (_, i) {
                          return CarCard(
                            car: _cars[i],

                            onTap: () {
                              Navigator.push(
                                context,

                                MaterialPageRoute(
                                  builder: (_) =>
                                      CarDetailScreen(car: _cars[i]),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
