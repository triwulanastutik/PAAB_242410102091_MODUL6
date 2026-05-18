import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/car_model.dart';
import '../../services/booking_service.dart';
import '../../widgets/custom_button.dart';

class BookingScreen extends StatefulWidget {
  final CarModel car;

  const BookingScreen({super.key, required this.car});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime? _startDate;
  DateTime? _endDate;

  bool _isLoading = false;

  final TextEditingController _pickupController = TextEditingController();

  final TextEditingController _returnController = TextEditingController();

  int get _totalDays {
    if (_startDate == null || _endDate == null) {
      return 0;
    }

    return _endDate!.difference(_startDate!).inDays;
  }

  double get _totalPrice {
    return _totalDays * widget.car.pricePerDay;
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart
          ? DateTime.now()
          : (_startDate ?? DateTime.now()).add(const Duration(days: 1)),
      firstDate: isStart ? DateTime.now() : (_startDate ?? DateTime.now()),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFF1A237E)),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;

          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = null;
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _submitBooking() async {
    if (_startDate == null || _endDate == null) {
      _showSnack('Pilih tanggal mulai dan selesai', isError: true);
      return;
    }

    if (_totalDays <= 0) {
      _showSnack('Tanggal selesai harus setelah tanggal mulai', isError: true);
      return;
    }

    if (_pickupController.text.trim().isEmpty) {
      _showSnack('Lokasi pengambilan wajib diisi', isError: true);
      return;
    }

    if (_returnController.text.trim().isEmpty) {
      _showSnack('Lokasi pengembalian wajib diisi', isError: true);
      return;
    }

    try {
      setState(() {
        _isLoading = true;
      });

      final response = await BookingService.createBooking(
        carId: widget.car.id ?? '',
        startDate: _startDate!.toIso8601String(),
        endDate: _endDate!.toIso8601String(),
        pickupLocation: _pickupController.text.trim(),
        returnLocation: _returnController.text.trim(),
      );

      if (response['success'] == true) {
        _showSnack('Booking berhasil dibuat');

        if (!mounted) return;

        Future.delayed(const Duration(seconds: 1), () {
          Navigator.pushReplacementNamed(context, '/my-bookings');
        });
      } else {
        _showSnack(response['message'] ?? 'Booking gagal', isError: true);
      }
    } catch (e) {
      _showSnack('Terjadi kesalahan: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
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
  void dispose() {
    _pickupController.dispose();
    _returnController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('dd MMM yyyy', 'id_ID');

    return Scaffold(
      backgroundColor: Colors.grey[50],

      appBar: AppBar(
        title: const Text('Form Booking'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // CARD MOBIL
            Container(
              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),

              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),

                    child: widget.car.images.isNotEmpty
                        ? Image.network(
                            widget.car.images.first,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,

                            errorBuilder: (_, __, ___) {
                              return _placeholderImage();
                            },
                          )
                        : _placeholderImage(),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Text(
                          widget.car.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A237E),
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          '${widget.car.brand} • ${widget.car.year}',
                          style: const TextStyle(color: Colors.grey),
                        ),

                        const SizedBox(height: 6),

                        Row(
                          children: [
                            _miniInfo(
                              Icons.people,
                              '${widget.car.seats} Kursi',
                            ),

                            const SizedBox(width: 12),

                            _miniInfo(Icons.settings, widget.car.transmission),
                          ],
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Rp ${_formatPrice(widget.car.pricePerDay)}/hari',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF1A237E),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Pilih Tanggal',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),

            const SizedBox(height: 14),

            _dateTile(
              title: 'Tanggal Mulai',
              value: _startDate != null
                  ? formatter.format(_startDate!)
                  : 'Pilih tanggal mulai',
              onTap: () {
                _pickDate(isStart: true);
              },
            ),

            const SizedBox(height: 14),

            _dateTile(
              title: 'Tanggal Selesai',
              value: _endDate != null
                  ? formatter.format(_endDate!)
                  : 'Pilih tanggal selesai',
              onTap: () {
                _pickDate(isStart: false);
              },
            ),

            const SizedBox(height: 24),

            TextField(
              controller: _pickupController,
              decoration: InputDecoration(
                labelText: 'Lokasi Pengambilan',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.location_on),
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: _returnController,
              decoration: InputDecoration(
                labelText: 'Lokasi Pengembalian',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.location_city),
              ),
            ),

            const SizedBox(height: 24),

            // RINGKASAN
            if (_totalDays > 0)
              Container(
                padding: const EdgeInsets.all(16),

                decoration: BoxDecoration(
                  color: const Color(0xFF1A237E).withOpacity(0.05),

                  borderRadius: BorderRadius.circular(16),

                  border: Border.all(
                    color: const Color(0xFF1A237E).withOpacity(0.2),
                  ),
                ),

                child: Column(
                  children: [
                    _summaryRow('Durasi Sewa', '$_totalDays hari'),

                    _summaryRow(
                      'Harga per Hari',
                      'Rp ${_formatPrice(widget.car.pricePerDay)}',
                    ),

                    const Divider(),

                    _summaryRow(
                      'Total',
                      'Rp ${_formatPrice(_totalPrice)}',
                      bold: true,
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 28),

            CustomButton(
              text: _totalDays > 0
                  ? 'Booking Sekarang'
                  : 'Pilih tanggal terlebih dahulu',

              onPressed: _totalDays > 0 ? _submitBooking : null,

              isLoading: _isLoading,

              color: _totalDays > 0 ? const Color(0xFF1A237E) : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholderImage() {
    return Container(
      width: 80,
      height: 80,
      color: const Color(0xFFE8EAF6),

      child: const Icon(
        Icons.directions_car,
        color: Color(0xFF1A237E),
        size: 36,
      ),
    );
  }

  Widget _miniInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 15, color: Colors.grey),

        const SizedBox(width: 4),

        Text(text, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _dateTile({
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,

      borderRadius: BorderRadius.circular(12),

      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius: BorderRadius.circular(12),

          border: Border.all(color: Colors.grey.shade300),
        ),

        child: Row(
          children: [
            const Icon(Icons.calendar_today, color: Color(0xFF1A237E)),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    value,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),

            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),

          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,

              fontSize: bold ? 16 : 14,

              color: bold ? const Color(0xFF1A237E) : Colors.black87,
            ),
          ),
        ],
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
