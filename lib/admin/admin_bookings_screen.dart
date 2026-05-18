import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/booking_model.dart';
import '../../services/booking_service.dart';
import '../../widgets/status_badge.dart';

class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  State<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen> {
  List<BookingModel> _bookings = [];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    try {
      setState(() {
        _isLoading = true;
      });

      print('LOAD ADMIN BOOKINGS');

      // PENTING:
      // gunakan getAllBookings() untuk admin
      // BUKAN getMyBookings()
      _bookings = await BookingService.getAllBookings();

      print('TOTAL BOOKING: ${_bookings.length}');
    } catch (e) {
      print('ERROR LOAD BOOKINGS: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat booking: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _confirmBooking(String id) async {
    try {
      final res = await BookingService.confirmBooking(id);

      _showSnack(
        res['success'] == true
            ? 'Booking berhasil dikonfirmasi'
            : res['message'] ?? 'Gagal konfirmasi booking',
        isError: res['success'] != true,
      );

      await _loadBookings();
    } catch (e) {
      _showSnack('Error: $e', isError: true);
    }
  }

  Future<void> _completeBooking(String id) async {
    try {
      final res = await BookingService.completeBooking(id);

      _showSnack(
        res['success'] == true
            ? 'Booking selesai'
            : res['message'] ?? 'Gagal menyelesaikan booking',
        isError: res['success'] != true,
      );

      await _loadBookings();
    } catch (e) {
      _showSnack('Error: $e', isError: true);
    }
  }

  Future<void> _cancelBooking(String id) async {
    try {
      final res = await BookingService.cancelBooking(id);

      _showSnack(
        res['success'] == true
            ? 'Booking dibatalkan'
            : res['message'] ?? 'Gagal membatalkan booking',
        isError: res['success'] != true,
      );

      await _loadBookings();
    } catch (e) {
      _showSnack('Error: $e', isError: true);
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('dd MMM yyyy', 'id_ID');

    return Scaffold(
      backgroundColor: Colors.grey[50],

      appBar: AppBar(
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Kelola Booking'),
      ),

      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF1A237E)),
            )
          : _bookings.isEmpty
          ? const Center(child: Text('Belum ada booking'))
          : RefreshIndicator(
              onRefresh: _loadBookings,
              color: const Color(0xFF1A237E),

              child: ListView.builder(
                padding: const EdgeInsets.all(16),

                itemCount: _bookings.length,

                itemBuilder: (context, index) {
                  final booking = _bookings[index];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),

                    decoration: BoxDecoration(
                      color: Colors.white,

                      borderRadius: BorderRadius.circular(16),

                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),

                          blurRadius: 10,

                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),

                    child: Padding(
                      padding: const EdgeInsets.all(16),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,

                            children: [
                              Expanded(
                                child: Text(
                                  booking.carName,

                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1A237E),
                                  ),
                                ),
                              ),

                              StatusBadge(status: booking.status),
                            ],
                          ),

                          const SizedBox(height: 8),

                          Text(
                            'Pemesan: ${booking.user?['name'] ?? '-'}',

                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 13,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            '${formatter.format(booking.startDate)} - ${formatter.format(booking.endDate)}',

                            style: TextStyle(color: Colors.grey[600]),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            '${booking.totalDays} hari',

                            style: TextStyle(color: Colors.grey[600]),
                          ),

                          const Divider(height: 24),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,

                            crossAxisAlignment: CrossAxisAlignment.center,

                            children: [
                              Text(
                                'Rp ${_formatPrice(booking.totalPrice)}',

                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Color(0xFF1A237E),
                                ),
                              ),

                              Wrap(
                                spacing: 8,

                                children: [
                                  if (booking.status == 'pending')
                                    ElevatedButton(
                                      onPressed: () =>
                                          _confirmBooking(booking.id),

                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,

                                        foregroundColor: Colors.white,
                                      ),

                                      child: const Text('Konfirmasi'),
                                    ),

                                  if (booking.status == 'confirmed')
                                    ElevatedButton(
                                      onPressed: () =>
                                          _completeBooking(booking.id),

                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFF1A237E,
                                        ),

                                        foregroundColor: Colors.white,
                                      ),

                                      child: const Text('Selesai'),
                                    ),

                                  if (booking.status != 'completed' &&
                                      booking.status != 'cancelled')
                                    OutlinedButton(
                                      onPressed: () =>
                                          _cancelBooking(booking.id),

                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.red,

                                        side: const BorderSide(
                                          color: Colors.red,
                                        ),
                                      ),

                                      child: const Text('Batalkan'),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }

  String _formatPrice(double price) {
    return price
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }
}
