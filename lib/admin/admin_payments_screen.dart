import 'package:flutter/material.dart';

import '../../models/payment_model.dart';
import '../../services/payment_service.dart';
import '../../widgets/status_badge.dart';

class AdminPaymentsScreen extends StatefulWidget {
  const AdminPaymentsScreen({super.key});

  @override
  State<AdminPaymentsScreen> createState() => _AdminPaymentsScreenState();
}

class _AdminPaymentsScreenState extends State<AdminPaymentsScreen> {
  List<PaymentModel> _payments = [];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);

    try {
      _payments = await PaymentService.getAllPayments();

      print('TOTAL PAYMENTS: ${_payments.length}');

      if (_payments.isNotEmpty) {
        print(_payments.first.user);
        print(_payments.first.booking);
      }
    } catch (e) {
      print('ERROR LOAD PAYMENTS: $e');

      _showSnack('Gagal memuat pembayaran', isError: true);
    }

    setState(() => _isLoading = false);
  }

  Future<void> _verify(String id) async {
    final res = await PaymentService.verifyPayment(id);

    _showSnack(
      res['success'] == true
          ? 'Pembayaran berhasil diverifikasi'
          : res['message'] ?? 'Gagal verifikasi',
      isError: res['success'] != true,
    );

    _load();
  }

  Future<void> _refund(String id) async {
    final res = await PaymentService.refundPayment(id);

    _showSnack(
      res['success'] == true
          ? 'Refund berhasil'
          : res['message'] ?? 'Gagal refund',
      isError: res['success'] != true,
    );

    _load();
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
        title: const Text('Kelola Pembayaran'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _payments.isEmpty
          ? const Center(child: Text('Tidak ada pembayaran'))
          : RefreshIndicator(
              onRefresh: _load,

              child: ListView.builder(
                padding: const EdgeInsets.all(16),

                itemCount: _payments.length,

                itemBuilder: (context, index) {
                  final p = _payments[index];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),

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
                                  p.paymentCode.isNotEmpty
                                      ? p.paymentCode
                                      : 'PAYMENT',

                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1A237E),
                                    fontSize: 15,
                                  ),
                                ),
                              ),

                              StatusBadge(status: p.status),
                            ],
                          ),

                          const SizedBox(height: 14),

                          _row('User', p.user?['name']?.toString() ?? '-'),

                          _row('Email', p.user?['email']?.toString() ?? '-'),

                          _row(
                            'Booking',
                            p.booking?['bookingCode']?.toString() ?? '-',
                          ),

                          _row('Metode', p.method.toUpperCase()),

                          _row('Jumlah', 'Rp ${_fmt(p.amount)}', bold: true),

                          const SizedBox(height: 14),

                          if (p.status == 'pending')
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,

                              children: [
                                ElevatedButton.icon(
                                  onPressed: () => _verify(p.id),

                                  icon: const Icon(Icons.check, size: 16),

                                  label: const Text('Verifikasi'),

                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                  ),
                                ),

                                const SizedBox(width: 8),

                                OutlinedButton.icon(
                                  onPressed: () => _refund(p.id),

                                  icon: const Icon(Icons.undo, size: 16),

                                  label: const Text('Refund'),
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

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          SizedBox(
            width: 110,

            child: Text(
              '$label :',

              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ),

          Expanded(
            child: Text(
              value,

              style: TextStyle(
                fontSize: 13,

                fontWeight: bold ? FontWeight.bold : FontWeight.normal,

                color: bold ? const Color(0xFF1A237E) : Colors.black87,
              ),
            ),
          ),
        ],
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
