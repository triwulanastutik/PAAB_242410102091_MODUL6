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
  String _selectedMethod = 'transfer_bank';

  final TextEditingController _proofCtrl = TextEditingController();

  // Transfer bank
  final TextEditingController _bankNameCtrl = TextEditingController();
  final TextEditingController _accountNameCtrl = TextEditingController();
  final TextEditingController _accountNumberCtrl = TextEditingController();
  final TextEditingController _transactionCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();

  // E-wallet
  final TextEditingController _walletNameCtrl = TextEditingController();
  final TextEditingController _walletNumberCtrl = TextEditingController();

  bool _isLoading = false;

  final List<Map<String, dynamic>> _methods = [
    {
      'value': 'transfer_bank',
      'label': 'Transfer Bank',
      'icon': Icons.account_balance,
    },
    {'value': 'tunai', 'label': 'Tunai', 'icon': Icons.money},
    {'value': 'e_wallet', 'label': 'E-Wallet', 'icon': Icons.wallet},
  ];

  Future<void> _submitPayment() async {
    setState(() => _isLoading = true);

    try {
      String? additionalData;

      if (_selectedMethod == 'transfer_bank') {
        additionalData =
            '''
BOOKING ID: ${widget.booking.id}

=== DATA PENGIRIM ===
Bank Pengirim: ${_bankNameCtrl.text.trim()}
Atas Nama: ${_accountNameCtrl.text.trim()}
Nomor Rekening: ${_accountNumberCtrl.text.trim()}
Referensi Transaksi: ${_transactionCtrl.text.trim()}

=== CATATAN ===
${_notesCtrl.text.trim()}
''';
      } else if (_selectedMethod == 'e_wallet') {
        additionalData =
            '''
BOOKING ID: ${widget.booking.id}

=== DATA PENGIRIM ===
E-Wallet: ${_walletNameCtrl.text.trim()}
Nomor E-Wallet: ${_walletNumberCtrl.text.trim()}
Referensi Transaksi: ${_transactionCtrl.text.trim()}

=== CATATAN ===
${_notesCtrl.text.trim()}
''';
      } else {
        if (_notesCtrl.text.trim().isNotEmpty) {
          additionalData = _notesCtrl.text.trim();
        }
      }

      final String? proofValue = _proofCtrl.text.trim().isNotEmpty
          ? _proofCtrl.text.trim()
          : additionalData;

      final res = await PaymentService.createPayment(
        bookingId: widget.booking.id,
        paymentMethod: _selectedMethod,
        proofUrl: proofValue,
      );

      if (res['success'] == true) {
        _showSnack('Pembayaran berhasil disubmit! Menunggu verifikasi admin.');

        if (!mounted) return;
        Navigator.pop(context);
      } else {
        _showSnack(
          res['message'] ?? 'Gagal melakukan pembayaran.',
          isError: true,
        );
      }
    } catch (e) {
      _showSnack('Error: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    IconData? icon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null
              ? Icon(icon, color: const Color(0xFF1A237E))
              : null,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF1A237E), width: 2),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required Color color,
    required String title,
    required List<String> lines,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 8),
          ...lines.map(
            (line) => Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(line),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _proofCtrl.dispose();
    _bankNameCtrl.dispose();
    _accountNameCtrl.dispose();
    _accountNumberCtrl.dispose();
    _transactionCtrl.dispose();
    _notesCtrl.dispose();
    _walletNameCtrl.dispose();
    _walletNumberCtrl.dispose();

    super.dispose();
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
                        Icons.confirmation_number,
                        color: Colors.white70,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Booking ID: ${widget.booking.id}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.directions_car,
                        color: Colors.white70,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          widget.booking.carName,
                          style: const TextStyle(color: Colors.white70),
                        ),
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
              (method) => GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedMethod = method['value'];
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _selectedMethod == method['value']
                          ? const Color(0xFF1A237E)
                          : Colors.grey.shade300,
                      width: _selectedMethod == method['value'] ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        method['icon'] as IconData,
                        color: _selectedMethod == method['value']
                            ? const Color(0xFF1A237E)
                            : Colors.grey,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        method['label'],
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: _selectedMethod == method['value']
                              ? const Color(0xFF1A237E)
                              : Colors.black87,
                        ),
                      ),
                      const Spacer(),
                      if (_selectedMethod == method['value'])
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

            if (_selectedMethod == 'transfer_bank') ...[
              _buildInfoCard(
                color: Colors.blue,
                title: 'Informasi Rekening Admin',
                lines: const [
                  'Bank BCA : 1234567890',
                  'Bank Mandiri : 0987654321',
                  'A/N : DriveEasy Rental',
                ],
              ),

              _buildTextField(
                controller: _bankNameCtrl,
                label: 'Nama Bank',
                icon: Icons.account_balance,
              ),

              _buildTextField(
                controller: _accountNameCtrl,
                label: 'Atas Nama Pengirim',
                icon: Icons.person,
              ),

              _buildTextField(
                controller: _accountNumberCtrl,
                label: 'Nomor Rekening Pengirim',
                icon: Icons.credit_card,
                keyboardType: TextInputType.number,
              ),

              _buildTextField(
                controller: _transactionCtrl,
                label: 'Referensi Transaksi (Opsional)',
                icon: Icons.receipt_long,
              ),

              _buildTextField(
                controller: _proofCtrl,
                label: 'Upload Bukti Pembayaran (URL Opsional)',
                icon: Icons.upload_file,
              ),

              _buildTextField(
                controller: _notesCtrl,
                label: 'Catatan (Opsional)',
                icon: Icons.note,
                maxLines: 3,
              ),
            ],

            if (_selectedMethod == 'e_wallet') ...[
              _buildInfoCard(
                color: Colors.green,
                title: 'Informasi E-Wallet Admin',
                lines: const [
                  'OVO : 081234567890',
                  'DANA : 081234567890',
                  'GoPay : 081234567890',
                  'ShopeePay : 081234567890',
                  'A/N : DriveEasy Rental',
                ],
              ),

              const Text(
                'Jenis E-Wallet yang Digunakan',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['OVO', 'DANA', 'GoPay', 'ShopeePay'].map((wallet) {
                  final bool isSelected = _walletNameCtrl.text == wallet;

                  return ChoiceChip(
                    label: Text(wallet),
                    selected: isSelected,
                    selectedColor: Colors.green.withOpacity(0.15),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.green : Colors.black87,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                    side: BorderSide(
                      color: isSelected ? Colors.green : Colors.grey.shade300,
                    ),
                    onSelected: (_) {
                      setState(() {
                        _walletNameCtrl.text = wallet;
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),

              _buildTextField(
                controller: _walletNameCtrl,
                label: 'Jenis E-Wallet',
                icon: Icons.wallet,
              ),

              _buildTextField(
                controller: _walletNumberCtrl,
                label: 'Nomor E-Wallet Anda',
                icon: Icons.phone_android,
                keyboardType: TextInputType.phone,
              ),

              _buildTextField(
                controller: _transactionCtrl,
                label: 'Referensi Transaksi (Opsional)',
                icon: Icons.receipt_long,
              ),

              _buildTextField(
                controller: _proofCtrl,
                label: 'Upload Bukti Pembayaran (URL Opsional)',
                icon: Icons.upload_file,
              ),

              _buildTextField(
                controller: _notesCtrl,
                label: 'Catatan (Opsional)',
                icon: Icons.note,
                maxLines: 3,
              ),
            ],

            if (_selectedMethod == 'tunai') ...[
              _buildTextField(
                controller: _notesCtrl,
                label: 'Catatan (Opsional)',
                icon: Icons.note,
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

  String _fmt(double value) {
    return value
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]}.',
        );
  }
}
