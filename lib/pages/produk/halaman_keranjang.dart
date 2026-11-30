import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:test23/core/api_config.dart';
import 'package:test23/core/app_colors.dart';
import 'package:test23/data/api_service.dart';
import 'package:test23/data/cart_service.dart';
import 'package:test23/data/user_account_data.dart';
import 'package:test23/pages/produk/halaman_pembayaran.dart';
import 'package:test23/widgets/produk/card_metode_pembayaran.dart';
import 'package:test23/widgets/produk/card_rincian_bayar.dart';
import 'package:test23/widgets/produk/card_toko_keranjang.dart';
import 'package:test23/widgets/produk/checkout_bar.dart';
import 'package:test23/widgets/umum/auth_required_modal.dart';

class HalamanKeranjang extends StatefulWidget {
  const HalamanKeranjang({super.key});

  @override
  State<HalamanKeranjang> createState() => _HalamanKeranjangState();
}

class _HalamanKeranjangState extends State<HalamanKeranjang> {
  bool _isLoading = true;
  bool _isCheckingOut = false;

  // Metode Pembayaran Terpilih: 'qris' atau 'bank_transfer'
  String _selectedMethod = 'qris';
  String _selectedBank = 'bca'; // 'bca', 'bni', 'bri', 'mandiri'

  @override
  void initState() {
    super.initState();
    _loadCartData();
  }

  Future<void> _loadCartData() async {
    await CartService.loadCart();
    if (!mounted) return;
    setState(() {
      _isLoading = false;
    });
  }

  List<ItemKeranjangModel> get _cartItems => CartService.items;

  bool get _isAllSelected =>
      _cartItems.isNotEmpty && _cartItems.every((item) => item.isSelected);

  int get _selectedItemCount => _cartItems
      .where((item) => item.isSelected)
      .fold(0, (sum, item) => sum + item.quantity);

  int get _totalPrice => _cartItems
      .where((item) => item.isSelected)
      .fold(0, (sum, item) => sum + (item.hargaFinal * item.quantity));

  Future<void> _toggleSelectAll(bool? value) async {
    final bool select = value ?? false;
    setState(() {
      for (var item in _cartItems) {
        item.isSelected = select;
      }
    });
    await CartService.updateItem();
  }

  Future<void> _toggleItemSelect(ItemKeranjangModel item, bool? value) async {
    setState(() {
      item.isSelected = value ?? false;
    });
    await CartService.updateItem();
  }

  Future<void> _decrementItem(ItemKeranjangModel item) async {
    if (item.quantity > 1) {
      setState(() => item.quantity--);
      await CartService.updateItem();
    }
  }

  Future<void> _incrementItem(ItemKeranjangModel item) async {
    if (item.quantity < item.stokMaksimal) {
      setState(() => item.quantity++);
      await CartService.updateItem();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Maksimal stok tercapai! Sisa stok hanya ${item.stokMaksimal} unit.',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  Future<void> _removeItem(int idProduct) async {
    await CartService.hapusProduk(idProduct);
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _removeSelectedItems() async {
    final selected = _cartItems.where((item) => item.isSelected).toList();
    for (var item in selected) {
      await CartService.hapusProduk(item.idProduct);
    }
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _clearCart() async {
    await CartService.kosongkanKeranjang();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Keranjang belanja dikosongkan')),
    );
  }

  Future<void> _prosesCheckout() async {
    if (UserAccountData.isGuest || UserAccountData.currentUserId == null) {
      AuthRequiredModal.show(
        context,
        title: 'Login Diperlukan untuk Checkout',
        message:
            'Silakan masuk atau daftar akun terlebih dahulu agar pesanan dan riwayat transaksi tercatat pada akun Anda.',
        icon: Icons.shopping_bag_rounded,
      );
      return;
    }

    final selected = _cartItems.where((i) => i.isSelected).toList();
    if (selected.isEmpty) return;

    setState(() => _isCheckingOut = true);

    try {
      final url = Uri.parse('${ApiConfig.baseUrl}/transaksi/checkout');
      final payload = {
        'id_user': UserAccountData.currentUserId,
        'metode': _selectedMethod,
        'bank': _selectedMethod == 'bank_transfer' ? _selectedBank : null,
        'items': selected
            .map((e) => {'id_product': e.idProduct, 'quantity': e.quantity})
            .toList(),
      };

      final token = await ApiService.getToken();
      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              if (token != null && token.isNotEmpty)
                'Authorization': 'Bearer $token',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success'] == true) {
        if (!mounted) return;
        setState(() => _isCheckingOut = false);

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => HalamanPembayaran(dataTransaksi: data),
          ),
        );
      } else {
        throw Exception(data['message'] ?? 'Gagal membuat pesanan');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isCheckingOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgScreen,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 14),
          child: Center(
            child: InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFD6F3DD),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.darkGreen,
                  size: 20,
                ),
              ),
            ),
          ),
        ),
        title: Column(
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.eco_rounded,
                  size: 16,
                  color: Color(0xFF1E8850),
                ),
                const SizedBox(width: 4),
                Text(
                  'Keranjang Belanja ($_selectedItemCount)',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkGreen,
                  ),
                ),
              ],
            ),
            const Text(
              'TR4SH Keranjang Belanja',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.darkGreen,
            ),
            onPressed: _cartItems.isEmpty ? null : _clearCart,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.darkGreen),
            )
          : _cartItems.isEmpty
          ? _buildEmptyState()
          : SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 14),

                  // ── 1. Pilih Semua & Hapus Pilihan ──
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Checkbox(
                                value: _isAllSelected,
                                activeColor: AppColors.darkGreen,
                                checkColor: AppColors.limeAccent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                onChanged: _toggleSelectAll,
                              ),
                              Flexible(
                                child: Text(
                                  'Pilih Semua ($_selectedItemCount item)',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.darkGreen,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _removeSelectedItems,
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 16,
                            color: Color(0xFFE53935),
                          ),
                          label: const Text(
                            'Hapus Pilihan',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFFE53935),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 6),

                  // ── 2. Kartu Toko & Daftar Produk ──
                  CardTokoKeranjang(
                    merchantName: 'Bank Sampah Sahabat Ibu TR4SH',
                    location: 'Jember, Jawa Timur',
                    items: _cartItems,
                    onSelectAllChanged: _toggleSelectAll,
                    onItemSelectChanged: _toggleItemSelect,
                    onItemRemove: _removeItem,
                    onItemDecrement: _decrementItem,
                    onItemIncrement: _incrementItem,
                  ),

                  const SizedBox(height: 16),

                  // ── 3. Kartu Pilihan Metode Pembayaran ──
                  CardMetodePembayaran(
                    selectedMethod: _selectedMethod,
                    selectedBank: _selectedBank,
                    onMethodChanged: (val) =>
                        setState(() => _selectedMethod = val),
                    onBankChanged: (bank) =>
                        setState(() => _selectedBank = bank),
                  ),

                  const SizedBox(height: 16),

                  // ── 4. Kartu Rincian Pembayaran ──
                  CardRincianBayar(
                    selectedItemCount: _selectedItemCount,
                    totalPrice: _totalPrice,
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),

      // ── 5. Bottom Checkout Bar ──
      bottomNavigationBar: _cartItems.isEmpty
          ? null
          : CheckoutBar(
              isAllSelected: _isAllSelected,
              selectedItemCount: _selectedItemCount,
              totalPrice: _totalPrice,
              isCheckingOut: _isCheckingOut,
              onSelectAllChanged: _toggleSelectAll,
              onCheckout: _prosesCheckout,
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.shopping_cart_outlined,
            size: 64,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 12),
          const Text(
            'Keranjang belanja Anda kosong',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.darkGreen,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text('Belanja Sekarang'),
          ),
        ],
      ),
    );
  }
}