import 'package:flutter/material.dart';
import '../../models/booking_model.dart';
import '../../services/payment_service.dart';
import '../../widgets/custom_button.dart';

class PaymentScreen extends StatefulWidget {
  final BookingModel booking;
  const PaymentScreen({super.key, required this.booking});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selectedMethod = 'transfer';
  final _proofCtrl = TextEditingController();
  bool _isLoading = false;

  final List<Map<String, dynamic>> _methods = [
    {
      'value': 'transfer',
      'label': 'Transfer Bank',
      'icon': Icons.account_balance,
    },
    {'value': 'cash', 'label': 'Tunai', 'icon': Icons.money},
    {'value': 'ewallet', 'label': 'E-Wallet', 'icon': Icons.wallet},
  ];

  Future<void> _submitPayment() async {
    setState(() => _isLoading = true);
    try {
      final res = await PaymentService.createPayment(
        bookingId: widget.booking.id,
        paymentMethod: _selectedMethod,
        proofUrl: _proofCtrl.text.isNotEmpty ? _proofCtrl.text : null,
      );
      if (res['success'] == true) {
        _showSnack('Pembayaran berhasil disubmit! Menunggu verifikasi admin.');
        if (!mounted) return;
        Navigator.pop(context);
      } else {
        _showSnack(res['message'] ?? 'Gagal', isError: true);
      }
    } catch (e) {
      _showSnack('Error: $e', isError: true);
    }
    setState(() => _isLoading = false);
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        title: const Text('Pembayaran'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info pembayaran
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1A237E), Color(0xFF3949AB)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Pembayaran',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rp ${_fmt(widget.booking.totalPrice)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.directions_car,
                        color: Colors.white70,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.booking.carName,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        color: Colors.white70,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${widget.booking.totalDays} hari',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Metode Pembayaran',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            ..._methods.map(
              (m) => GestureDetector(
                onTap: () => setState(() => _selectedMethod = m['value']),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _selectedMethod == m['value']
                          ? const Color(0xFF1A237E)
                          : Colors.grey.shade300,
                      width: _selectedMethod == m['value'] ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        m['icon'] as IconData,
                        color: _selectedMethod == m['value']
                            ? const Color(0xFF1A237E)
                            : Colors.grey,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        m['label'],
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: _selectedMethod == m['value']
                              ? const Color(0xFF1A237E)
                              : Colors.black87,
                        ),
                      ),
                      const Spacer(),
                      if (_selectedMethod == m['value'])
                        const Icon(
                          Icons.check_circle,
                          color: Color(0xFF1A237E),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Info rekening
            if (_selectedMethod == 'transfer') ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.withOpacity(0.2)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Info Rekening Transfer',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text('Bank BCA: 1234567890'),
                    Text('Bank Mandiri: 0987654321'),
                    Text('A/N: DriveEasy Rental'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'URL Bukti Pembayaran (opsional)',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _proofCtrl,
                decoration: InputDecoration(
                  hintText: 'https://...',
                  prefixIcon: const Icon(Icons.link, color: Color(0xFF1A237E)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 32),
            CustomButton(
              text: 'Konfirmasi Pembayaran',
              onPressed: _submitPayment,
              isLoading: _isLoading,
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(double v) => v
      .toStringAsFixed(0)
      .replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]}.',
      );
}
