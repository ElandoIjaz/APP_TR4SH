import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:test23/core/api_config.dart';
import 'package:test23/core/app_colors.dart';
import 'package:test23/data/api_service.dart';
import 'package:test23/data/cart_service.dart';
import 'package:test23/widgets/produk/card_tagihan.dart';
import 'package:test23/widgets/produk/sukses_bayar.dart';

class HalamanPembayaran extends StatefulWidget {
  final Map<String, dynamic> dataTransaksi;

  const HalamanPembayaran({
    super.key,
    required this.dataTransaksi,
  });

  @override
  State<HalamanPembayaran> createState() => _HalamanPembayaranState();
}

class _HalamanPembayaranState extends State<HalamanPembayaran> {
  late Timer _countdownTimer;
  late Timer _pollingTimer;
  int _secondsRemaining = 15 * 60; // 15 Menit
  bool _isChecking = false;
  bool _isLunas = false;

  @override
  void initState() {
    super.initState();
    final dynamic sisa = widget.dataTransaksi['sisa_detik'];
    if (sisa != null) {
      _secondsRemaining = int.tryParse(sisa.toString()) ?? (15 * 60);
    }

    _startCountdown();
    // Otomatis cek status ke server tiap 5 detik
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _checkPaymentStatus(silent: true);
    });
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        timer.cancel();
      }
    });
  }

  String get _formattedTime {
    final int minutes = _secondsRemaining ~/ 60;
    final int seconds = _secondsRemaining % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> _checkPaymentStatus({bool silent = false}) async {
    if (_isLunas || _isChecking) return;
    if (!silent) setState(() => _isChecking = true);

    try {
      final orderId = widget.dataTransaksi['order_id'];
      final url =
          Uri.parse('${ApiConfig.baseUrl}/transaksi/cek-status/$orderId');
      final token = await ApiService.getToken();
      final res = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 8));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['is_lunas'] == true ||
            data['status_transaksi'] == 'settlement') {
          _countdownTimer.cancel();
          _pollingTimer.cancel();
          await CartService.kosongkanKeranjang();
          if (!mounted) return;
          setState(() {
            _isLunas = true;
            _isChecking = false;
          });
          return;
        }
      }
    } catch (_) {
      // Abaikan jika silent polling
    }

    if (!silent && mounted) {
      setState(() => _isChecking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pembayaran belum terdeteksi. Silakan selesaikan pembayaran terlebih dahulu.',
          ),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  void dispose() {
    _countdownTimer.cancel();
    _pollingTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orderId = (widget.dataTransaksi['order_id'] ?? '-').toString();

    if (_isLunas) {
      return SuksesBayar(
        orderId: orderId,
        onSelesai: () {
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
      );
    }

    final isQris = widget.dataTransaksi['metode'] == 'qris';
    final totalBayar = widget.dataTransaksi['total_bayar'] ?? 0;
    final vaNumber = (widget.dataTransaksi['va_number'] ?? '-').toString();
    final qrUrl = widget.dataTransaksi['qr_url']?.toString();
    final bankName = (widget.dataTransaksi['bank'] ?? 'BCA').toString();

    return Scaffold(
      backgroundColor: AppColors.bgScreen,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.darkGreen,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Menunggu Pembayaran',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.darkGreen,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ── 1. Timer Countdown Card ──
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4E5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFFCC80)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.timer_outlined,
                    color: Color(0xFFE65100),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Flexible(
                    child: Text(
                      'Selesaikan Pembayaran Dalam: ',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFE65100),
                      ),
                    ),
                  ),
                  Text(
                    _formattedTime,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFB71C1C),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── 2. Card Detail Tagihan (QRIS / Virtual Account) ──
            CardTagihan(
              isQris: isQris,
              totalBayar: totalBayar,
              orderId: orderId,
              bankName: bankName,
              vaNumber: vaNumber,
              qrUrl: qrUrl,
            ),

            const SizedBox(height: 24),

            // ── 3. Tombol Cek Status Pembayaran ──
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _isChecking
                    ? null
                    : () => _checkPaymentStatus(silent: false),
                icon: _isChecking
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  _isChecking
                      ? 'Mengecek Pembayaran...'
                      : 'Cek Status Pembayaran',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}