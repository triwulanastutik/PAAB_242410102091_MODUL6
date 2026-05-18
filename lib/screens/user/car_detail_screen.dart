import 'package:flutter/material.dart';

import '../../models/car_model.dart';
import '../../widgets/custom_button.dart';
import 'booking_screen.dart';

class CarDetailScreen extends StatelessWidget {
  final CarModel car;

  const CarDetailScreen({super.key, required this.car});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],

      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: const Color(0xFF1A237E),
            foregroundColor: Colors.white,

            flexibleSpace: FlexibleSpaceBar(
              background: car.images.isNotEmpty
                  ? Image.network(
                      car.images.first,
                      fit: BoxFit.cover,

                      errorBuilder: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,

                    children: [
                      Expanded(
                        child: Text(
                          car.name,

                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A237E),
                          ),
                        ),
                      ),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),

                        decoration: BoxDecoration(
                          color: car.isAvailable
                              ? Colors.green.withOpacity(0.1)
                              : Colors.red.withOpacity(0.1),

                          borderRadius: BorderRadius.circular(10),

                          border: Border.all(
                            color: car.isAvailable ? Colors.green : Colors.red,
                          ),
                        ),

                        child: Text(
                          car.isAvailable ? 'Tersedia' : 'Tidak Tersedia',

                          style: TextStyle(
                            color: car.isAvailable ? Colors.green : Colors.red,

                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Text(
                    '${car.brand} • ${car.year} • ${car.type}',

                    style: TextStyle(color: Colors.grey[600]),
                  ),

                  const SizedBox(height: 20),

                  // DESKRIPSI
                  if (car.description != null &&
                      car.description!.isNotEmpty) ...[
                    const Text(
                      'Deskripsi',

                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(car.description!, style: const TextStyle(height: 1.5)),

                    const SizedBox(height: 24),
                  ],

                  // SPESIFIKASI
                  const Text(
                    'Spesifikasi',

                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      _specCard(Icons.people, 'Kursi', '${car.seats} Orang'),

                      const SizedBox(width: 12),

                      _specCard(Icons.settings, 'Transmisi', car.transmission),

                      const SizedBox(width: 12),

                      _specCard(
                        Icons.local_gas_station,
                        'Bahan Bakar',
                        car.fuel,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // HARGA
                  Container(
                    padding: const EdgeInsets.all(16),

                    decoration: BoxDecoration(
                      color: const Color(0xFF1A237E).withOpacity(0.05),

                      borderRadius: BorderRadius.circular(12),

                      border: Border.all(
                        color: const Color(0xFF1A237E).withOpacity(0.2),
                      ),
                    ),

                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,

                      children: [
                        const Text(
                          'Harga Sewa',

                          style: TextStyle(fontSize: 15),
                        ),

                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'Rp ${_fmt(car.pricePerDay)}',

                                style: const TextStyle(
                                  color: Color(0xFF1A237E),

                                  fontSize: 20,

                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const TextSpan(
                                text: '/hari',

                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  if (car.isAvailable)
                    CustomButton(
                      text: 'Pesan Sekarang',

                      onPressed: () {
                        Navigator.push(
                          context,

                          MaterialPageRoute(
                            builder: (_) => BookingScreen(car: car),
                          ),
                        );
                      },
                    )
                  else
                    CustomButton(
                      text: 'Mobil Tidak Tersedia',

                      onPressed: null,

                      color: Colors.grey,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFE8EAF6),

      child: const Center(
        child: Icon(Icons.directions_car, size: 80, color: Color(0xFF9FA8DA)),
      ),
    );
  }

  Widget _specCard(IconData icon, String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius: BorderRadius.circular(12),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),

              blurRadius: 8,

              offset: const Offset(0, 2),
            ),
          ],
        ),

        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF1A237E), size: 22),

            const SizedBox(height: 6),

            Text(
              title,

              style: const TextStyle(color: Colors.grey, fontSize: 11),
            ),

            Text(
              value,

              textAlign: TextAlign.center,

              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(double v) {
    return v
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        );
  }
}
