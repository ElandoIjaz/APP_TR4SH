import 'package:flutter/material.dart';
import 'package:test23/core/app_colors.dart';
import 'package:test23/data/api_service.dart';
import 'package:test23/data/models/beranda_model.dart';
import 'package:test23/data/models/konten_model.dart';
import 'package:test23/data/models/tracking_setor_model.dart';
import 'package:test23/data/user_account_data.dart';
import 'package:test23/pages/akun/halaman_notifikasi.dart';
import 'package:test23/pages/beranda/halaman_peta_cabang.dart';
import 'package:test23/pages/konten/halaman_upload_konten.dart';
import 'package:test23/pages/main_navigation.dart';
import 'package:test23/widgets/beranda/banner_kontributor_beranda.dart';
import 'package:test23/widgets/beranda/card_bank_sampah.dart';
import 'package:test23/widgets/beranda/card_video_tutorial.dart';
import 'package:test23/widgets/beranda/card_workshop.dart';
import 'package:test23/widgets/beranda/carousel_edukasi_beranda.dart';
import 'package:test23/widgets/beranda/grid_jenis_sampah.dart';
import 'package:test23/widgets/beranda/header_beranda.dart';
import 'package:test23/widgets/beranda/modal_beranda.dart';
import 'package:test23/widgets/tracking/card_tracking_chart.dart';
import 'package:test23/widgets/umum/auth_required_modal.dart';

class HalamanBeranda extends StatefulWidget {
  const HalamanBeranda({super.key});

  @override
  State<HalamanBeranda> createState() => _HalamanBerandaState();
}

class _HalamanBerandaState extends State<HalamanBeranda> {
  static BerandaSummaryModel _cacheSummary = const BerandaSummaryModel();

  late BerandaSummaryModel _summary = _cacheSummary;
  late bool _isLoadingEdukasi = _cacheSummary.edukasiList.isEmpty;
  bool _adaBelumDibaca = false;

  @override
  void initState() {
    super.initState();
    _loadBerandaEdukasi();
    _loadRiwayatSampah();
    _loadNotifikasiStatus();
  }

  Future<void> _loadNotifikasiStatus() async {
    final belumDibaca = await HalamanNotifikasi.hasUnreadNotifications();
    if (!mounted) return;
    if (_adaBelumDibaca != belumDibaca) {
      setState(() => _adaBelumDibaca = belumDibaca);
    }
  }

  Future<void> _navigateToNotifikasi() async {
    if (!UserAccountData.isLoggedIn) {
      AuthRequiredModal.show(
        context,
        title: 'Notifikasi Memerlukan Akun',
        message: 'Silakan masuk terlebih dahulu untuk melihat notifikasi Anda.',
      );
      return;
    }

    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const HalamanNotifikasi()));
    _loadNotifikasiStatus();
  }

  Future<void> _loadRiwayatSampah() async {
    if (UserAccountData.isGuest || UserAccountData.isNewAccount) {
      _cacheSummary = _cacheSummary.copyWith(
        acceptedSampahList: const [],
        totalKg: 0.0,
        totalCount: 0,
      );
      if (mounted) {
        setState(() => _summary = _cacheSummary);
      }
      return;
    }

    try {
      final res = await ApiService.fetchRiwayatSetor();
      if (res.success && res.data is Map && mounted) {
        final dataMap = Map<String, dynamic>.from(res.data as Map);
        final rawItems =
            (dataMap['items'] is List) ? (dataMap['items'] as List) : [];

        final acceptedItems = rawItems
            .whereType()
            .map(
              (item) => PengajuanSetorModel.fromJson(
                Map<String, dynamic>.from(item),
              ),
            )
            .where((model) => model.isAccepted)
            .toList();

        final double totalKg =
            acceptedItems.fold(0.0, (sum, item) => sum + item.jumlah);

        _cacheSummary = _cacheSummary.copyWith(
          acceptedSampahList: acceptedItems,
          totalKg: totalKg,
          totalCount: acceptedItems.length,
        );

        setState(() => _summary = _cacheSummary);
        return;
      }
    } catch (_) {}

    if (mounted) {
      final bool isZero =
          UserAccountData.isNewAccount || UserAccountData.isGuest;
      _cacheSummary = _cacheSummary.copyWith(
        acceptedSampahList: const [],
        totalKg: isZero ? 0.0 : UserAccountData.totalSampahKg,
        totalCount: isZero ? 0 : UserAccountData.totalSetoran,
      );
      setState(() => _summary = _cacheSummary);
    }
  }

  Future<void> _loadBerandaEdukasi() async {
    try {
      final res = await ApiService.fetchBeranda();
      if (res.statusCode == 403 ||
          (res.data is Map && res.data['is_blocked'] == true)) {
        if (mounted) {
          ModalBeranda.showAccountBlockedDialog(context, res.message);
        }
        return;
      }
      if (res.success &&
          res.data is Map &&
          res.data['edukasi_terbaru'] is List) {
        final parsed = (res.data['edukasi_terbaru'] as List)
            .whereType()
            .map((e) => KontenModel.fromMap(Map<String, dynamic>.from(e)))
            .toList();
        _cacheSummary = _cacheSummary.copyWith(edukasiList: parsed);
        if (mounted) {
          setState(() {
            _summary = _cacheSummary;
            _isLoadingEdukasi = false;
          });
          return;
        }
      }
      final edukasiRes = await ApiService.fetchEdukasi();
      if (edukasiRes.success && edukasiRes.data is List && mounted) {
        final parsed = (edukasiRes.data as List)
            .whereType()
            .map((e) => KontenModel.fromMap(Map<String, dynamic>.from(e)))
            .toList();
        _cacheSummary = _cacheSummary.copyWith(edukasiList: parsed);
        setState(() {
          _summary = _cacheSummary;
          _isLoadingEdukasi = false;
        });
        return;
      }
    } catch (_) {}
    if (mounted && _isLoadingEdukasi) {
      setState(() => _isLoadingEdukasi = false);
    }
  }

  void _navigateToKontenTab() {
    MainNavigationPage.jumpToTab(context, 2);
  }

  void _bukaHalamanKonten([KontenModel? item]) {
    MainNavigationPage.jumpToTab(context, 2, selectedKonten: item?.rawMap);
  }

  void _navigateToTracking() {
    if (UserAccountData.isGuest) {
      AuthRequiredModal.show(
        context,
        title: 'Fitur Setor Sampah Memerlukan Akun',
        message:
            'Silakan masuk atau daftar akun terlebih dahulu untuk menyetor sampah daur ulang dan mengelola saldo uang Anda.',
        icon: Icons.recycling_rounded,
      );
      return;
    }
    MainNavigationPage.jumpToTab(context, 3);
  }

  void _navigateToMap() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const HalamanPetaCabang()));
  }

  void _navigateToUploadKonten() {
    if (UserAccountData.isGuest) {
      AuthRequiredModal.show(
        context,
        title: 'Upload Konten Memerlukan Akun',
        message:
            'Silakan masuk atau daftar akun terlebih dahulu untuk mengirimkan konten edukasi dan mendapatkan EcoPoints.',
        icon: Icons.video_collection_rounded,
      );
      return;
    }
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const HalamanUploadKonten()));
  }

  @override
  Widget build(BuildContext context) {
    final firstItem = _summary.firstEdukasi;
    final bool isZeroState =
        UserAccountData.isGuest || UserAccountData.isNewAccount;

    return Scaffold(
      backgroundColor: AppColors.bgScreen,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.wait([
              _loadBerandaEdukasi(),
              _loadRiwayatSampah(),
              _loadNotifikasiStatus(),
            ]);
          },
          color: AppColors.darkGreen,
          backgroundColor: AppColors.limeAccent,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: ClampingScrollPhysics(),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 14),
                HeaderBeranda(
                  hasUnreadNotification: _adaBelumDibaca,
                  onNotificationTap: _navigateToNotifikasi,
                  onProfileTap: () => MainNavigationPage.jumpToTab(context, 4),
                ),
                const SizedBox(height: 16),
                CardBankSampah(
                  onMulaiSetorTap: _navigateToTracking,
                  onCariCabangTap: _navigateToMap,
                ),
                const SizedBox(height: 16),
                RepaintBoundary(
                  child: CardTrackingChart(
                    isBeranda: true,
                    rawData: isZeroState ? const [] : _summary.rawAcceptedMaps,
                    totalDisetor:
                        isZeroState ? '0.0 kg' : _summary.formattedTotalKg,
                    trendPercent: isZeroState
                        ? '+0 setoran'
                        : _summary.formattedTrendPercent,
                  ),
                ),
                const SizedBox(height: 22),
                CardVideoTutorial(
                  onPlayTap: () => _bukaHalamanKonten(firstItem),
                  onSeeAllTap: _navigateToKontenTab,
                  thumbnailUrl:
                      BerandaMediaHelper.resolveImageUrl(firstItem?.mediaUrl),
                  title: firstItem?.title ?? 'Panduan Pilah Sampah Rumah Tangga',
                  subtitle: firstItem?.description ??
                      'Langkah mudah memisahkan sampah organik & anorganik',
                ),
                if (!_isLoadingEdukasi && _summary.edukasiList.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  CarouselEdukasiBeranda(
                    items: _summary.edukasiList,
                    onItemTap: _bukaHalamanKonten,
                    onSeeAllTap: _navigateToKontenTab,
                  ),
                ],
                const SizedBox(height: 22),
                GridJenisSampah(
                  onCategoryTap: (title, badge, subtitle, description, icon) {
                    ModalBeranda.showCategoryDetail(
                      context,
                      KategoriSampahInfoModel(
                        title: title,
                        badge: badge,
                        subtitle: subtitle,
                        description: description,
                        icon: icon,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),
                const CardWorkshop(),
                const SizedBox(height: 18),
                BannerKontributorBeranda(
                  onBerbagiIdeTap: _navigateToUploadKonten,
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}