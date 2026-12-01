import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test23/core/api_config.dart';
import 'package:test23/core/app_colors.dart';
import 'package:test23/data/api_service.dart';
import 'package:test23/data/user_account_data.dart';
import 'package:test23/data/models/konten_model.dart';
import 'package:test23/pages/akun/halaman_notifikasi.dart';
import 'package:test23/pages/konten/halaman_upload_konten.dart';
import 'package:test23/widgets/konten/banner_kontributor_konten.dart';
import 'package:test23/widgets/konten/card_item_konten.dart';
import 'package:test23/widgets/konten/header_konten.dart';
import 'package:test23/widgets/konten/kategori_konten_tabs.dart';
import 'package:test23/widgets/konten/konten_pagination_bar.dart';
import 'package:test23/widgets/konten/modal_detail_konten.dart';
import 'package:test23/widgets/konten/search_konten_bar.dart';
import 'package:test23/widgets/konten/section_wawasan_komunitas.dart';
import 'package:test23/widgets/umum/auth_required_modal.dart';

class HalamanKonten extends StatefulWidget {
  final Map<String, dynamic>? initialSelectedKonten;

  const HalamanKonten({super.key, this.initialSelectedKonten});

  @override
  State<HalamanKonten> createState() => _HalamanKontenState();
}

class _HalamanKontenState extends State<HalamanKonten> {
  static const int _itemsPerPage = 10;
  static const List<String> _categories = [
    'Terbaru',
    'Semua',
    'Recycle',
    'Reuse',
    'Reduce',
    'Resell',
    'Disimpan',
  ];

  int _selectedCategoryIndex = 0;
  int _currentPage = 1;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<KontenModel> _listEdukasiPublik = [];
  bool _isLoadingEdukasi = true;
  bool _adaBelumDibaca = false;
  String _searchQuery = '';
  bool _hasOpenedInitialContent = false;

  final Set<String> _savedContentKeys = {};
  final Map<String, int> _commentCounts = {};

  @override
  void initState() {
    super.initState();
    _loadSavedContents();
    _loadEdukasiPublik();
    _loadNotifikasiStatus();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadNotifikasiStatus() async {
    final belumDibaca = await HalamanNotifikasi.hasUnreadNotifications();
    if (!mounted) return;
    if (_adaBelumDibaca != belumDibaca) {
      setState(() => _adaBelumDibaca = belumDibaca);
    }
  }

  int? _resolveActiveUserId() {
    if (!UserAccountData.isLoggedIn || UserAccountData.isGuest) return null;
    return UserAccountData.currentUserId;
  }

  String _getUserBookmarkPrefsKey() {
    final userId = _resolveActiveUserId();
    if (userId != null && userId > 0) {
      return 'tr4sh_saved_konten_user_$userId';
    }
    if (UserAccountData.isGuest || !UserAccountData.isLoggedIn) {
      return 'tr4sh_saved_konten_guest';
    }
    final uname = UserAccountData.currentUsername.trim();
    return uname.isNotEmpty
        ? 'tr4sh_saved_konten_$uname'
        : 'tr4sh_saved_konten_default';
  }

  bool _isKontenSaved(KontenModel konten) {
    if (_savedContentKeys.contains(konten.itemKey)) return true;
    final id = konten.numericId;
    if (id != null && _savedContentKeys.contains(id.toString())) return true;
    return false;
  }

  Future<void> _loadSavedContents() async {
    final prefs = await SharedPreferences.getInstance();
    final prefsKey = _getUserBookmarkPrefsKey();
    final localKeys = prefs.getStringList(prefsKey) ?? [];

    if (mounted) {
      setState(() {
        _savedContentKeys
          ..clear()
          ..addAll(localKeys);
      });
    }

    final userId = _resolveActiveUserId();
    if (userId != null && userId > 0) {
      try {
        final token = await ApiService.getToken();
        final uri = Uri.parse(
          '${ApiConfig.baseUrl}/simpan-konten?id_user=$userId',
        );
        final res = await http
            .get(
              uri,
              headers: {
                'Accept': 'application/json',
                if (token != null && token.isNotEmpty)
                  'Authorization': 'Bearer $token',
              },
            )
            .timeout(const Duration(seconds: 10));
        if (res.statusCode >= 200 && res.statusCode < 300 && mounted) {
          final decoded = jsonDecode(res.body);
          if (decoded is Map &&
              decoded['success'] == true &&
              decoded['data'] is List) {
            final apiKeys = <String>[];
            for (final raw in (decoded['data'] as List)) {
              if (raw is Map) {
                final key = raw['item_key']?.toString();
                if (key != null && key.isNotEmpty) {
                  apiKeys.add(key);
                } else {
                  final sumber = raw['sumber_konten']?.toString() == 'user'
                      ? 'user'
                      : 'edukasi';
                  final kId = raw['konten_id']?.toString();
                  if (kId != null && kId.isNotEmpty) {
                    apiKeys.add('${sumber}_$kId');
                  }
                }
              }
            }
            setState(() {
              _savedContentKeys
                ..clear()
                ..addAll(apiKeys);
            });
            await prefs.setStringList(prefsKey, apiKeys);
          }
        }
      } catch (_) {}
    }
  }

  Future<void> _toggleSaveContent(
    KontenModel konten, {
    VoidCallback? onStateChanged,
  }) async {
    final numericId = konten.numericId;
    final bool willSave = !_isKontenSaved(konten);

    setState(() {
      if (willSave) {
        _savedContentKeys.add(konten.itemKey);
      } else {
        _savedContentKeys.remove(konten.itemKey);
        if (numericId != null) {
          _savedContentKeys.remove(numericId.toString());
        }
      }
    });
    onStateChanged?.call();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _getUserBookmarkPrefsKey(),
      _savedContentKeys.toList(),
    );

    final userId = _resolveActiveUserId();
    if (userId != null && userId > 0 && numericId != null) {
      try {
        final token = await ApiService.getToken();
        final uri = Uri.parse('${ApiConfig.baseUrl}/simpan-konten/toggle');
        final res = await http
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
                if (token != null && token.isNotEmpty)
                  'Authorization': 'Bearer $token',
              },
              body: jsonEncode({
                'id_user': userId,
                'sumber_konten': konten.sumber,
                'konten_id': numericId,
              }),
            )
            .timeout(const Duration(seconds: 10));
        if (res.statusCode >= 200 && res.statusCode < 300 && mounted) {
          final decoded = jsonDecode(res.body);
          if (decoded is Map && decoded['saved'] is bool) {
            final serverSaved = decoded['saved'] as bool;
            setState(() {
              if (serverSaved) {
                _savedContentKeys.add(konten.itemKey);
              } else {
                _savedContentKeys.remove(konten.itemKey);
                _savedContentKeys.remove(numericId.toString());
              }
            });
            onStateChanged?.call();
            await prefs.setStringList(
              _getUserBookmarkPrefsKey(),
              _savedContentKeys.toList(),
            );
          }
        }
      } catch (_) {}
    }
  }

  KontenModel? _findInitialContentMatch() {
    final target = widget.initialSelectedKonten;
    if (target == null) return null;

    final targetModel = KontenModel.fromMap(target);
    for (final item in _listEdukasiPublik) {
      if (targetModel.numericId != null &&
          item.numericId == targetModel.numericId) {
        return item;
      }
      if (targetModel.mediaUrl.isNotEmpty &&
          item.mediaUrl == targetModel.mediaUrl) {
        return item;
      }
      if (targetModel.title.isNotEmpty && item.title == targetModel.title) {
        return item;
      }
    }
    return targetModel;
  }

  void _openInitialContentIfNeeded() {
    if (_hasOpenedInitialContent ||
        widget.initialSelectedKonten == null ||
        !mounted) {
      return;
    }
    final matched = _findInitialContentMatch();
    if (matched == null) return;

    _hasOpenedInitialContent = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openDetailKonten(matched);
    });
  }

  Future<void> _loadEdukasiPublik() async {
    try {
      final res = await ApiService.fetchEdukasi();
      if (res.success && res.data is List && mounted) {
        final models = (res.data as List)
            .map(
              (item) => KontenModel.fromMap(
                item is Map
                    ? Map<String, dynamic>.from(item)
                    : <String, dynamic>{},
              ),
            )
            .toList();

        setState(() {
          _listEdukasiPublik = models;
          _isLoadingEdukasi = false;
        });

        for (final konten in models) {
          if (konten.numericId != null) {
            _loadCommentCount(konten.itemKey, konten.numericId.toString());
          }
        }
        _openInitialContentIfNeeded();
        return;
      }
    } catch (_) {}
    if (mounted) {
      setState(() => _isLoadingEdukasi = false);
      _openInitialContentIfNeeded();
    }
  }

  Future<void> _loadCommentCount(String itemKey, String kontenId) async {
    try {
      final res = await ApiService.fetchComments(kontenId);
      if (res.success && res.data is List && mounted) {
        setState(() {
          _commentCounts[itemKey] = (res.data as List).length;
        });
      }
    } catch (_) {}
  }

  List<KontenModel> get _filteredEdukasi {
    if (_listEdukasiPublik.isEmpty) return [];
    var list = List<KontenModel>.from(_listEdukasiPublik);

    if (_selectedCategoryIndex == 0) {
      final now = DateTime.now();
      final oneMonthAgo = DateTime(
        now.year,
        now.month - 1,
        now.day,
        now.hour,
        now.minute,
        now.second,
      );

      list = list.where((k) {
        final date = k.releaseDate;
        return date != null && !date.isBefore(oneMonthAgo);
      }).toList()
        ..sort(
          (a, b) => (b.releaseDate ?? DateTime(1970))
              .compareTo(a.releaseDate ?? DateTime(1970)),
        );
    } else if (_selectedCategoryIndex == 6) {
      list = list.where(_isKontenSaved).toList();
    } else if (_selectedCategoryIndex >= 2 && _selectedCategoryIndex <= 5) {
      final keyword = _categories[_selectedCategoryIndex].toLowerCase();
      list = list
          .where((k) => k.jenisEdukasi.toLowerCase().contains(keyword))
          .toList();
    }

    if (_searchQuery.isNotEmpty) {
      list = list.where((k) => k.matchesQuery(_searchQuery)).toList();
    }

    return list;
  }

  void _selectCategory(int index) {
    setState(() {
      _selectedCategoryIndex = index;
      _currentPage = 1;
    });
  }

  void _changePage(int newPage, int totalPages) {
    if (newPage < 1 || newPage > totalPages || newPage == _currentPage) return;
    setState(() => _currentPage = newPage);
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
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

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(22),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Filter Kategori Konten',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.asMap().entries.map((entry) {
                final bool isSelected = _selectedCategoryIndex == entry.key;
                return ChoiceChip(
                  selected: isSelected,
                  selectedColor: AppColors.darkGreen,
                  backgroundColor: const Color(0xFFE8F5EE),
                  label: Text(
                    entry.value,
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected
                          ? AppColors.limeAccent
                          : AppColors.darkGreen,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onSelected: (_) {
                    _selectCategory(entry.key);
                    Navigator.pop(ctx);
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _openDetailKonten(KontenModel konten) {
    ModalDetailKonten.show(
      context,
      konten: konten,
      isSavedGetter: _isKontenSaved,
      onToggleBookmark: _toggleSaveContent,
      onCommentPosted: (itemKey, kontenId) {
        _loadCommentCount(itemKey, kontenId);
        if (mounted) setState(() {});
      },
    );
  }

  Future<void> _navigateToUploadKonten() async {
    if (!UserAccountData.isLoggedIn) {
      AuthRequiredModal.show(
        context,
        title: 'Upload Konten Memerlukan Akun',
        message:
            'Silakan masuk atau daftar akun terlebih dahulu untuk mengunggah edukasi dan tips ke komunitas TR4SH!',
        icon: Icons.video_collection_rounded,
      );
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HalamanUploadKonten()),
    );
    _loadEdukasiPublik();
  }

  Widget _buildSectionDaftarKonten() {
    final fullList = _filteredEdukasi;
    final bool isNewestTab = _selectedCategoryIndex == 0;
    final bool isSavedTab = _selectedCategoryIndex == 6;

    final int totalItems = fullList.length;
    final int totalPages =
        totalItems == 0 ? 1 : (totalItems / _itemsPerPage).ceil();
    final int safePage = _currentPage.clamp(1, totalPages);
    final int startIndex = (safePage - 1) * _itemsPerPage;
    final int endIndex = (startIndex + _itemsPerPage).clamp(0, totalItems);
    final List<KontenModel> pageItems =
        totalItems == 0 ? [] : fullList.sublist(startIndex, endIndex);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD8F4E4),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      isSavedTab
                          ? Icons.bookmark_rounded
                          : Icons.new_releases_rounded,
                      size: 16,
                      color: const Color(0xFF1B6B44),
                    ),
                  ),
                  const SizedBox(width: 8),
                  isSavedTab
                      ? const Text(
                          'Konten Disimpan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkGreen,
                          ),
                        )
                      : RichText(
                          text: const TextSpan(
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.darkGreen,
                            ),
                            children: [
                              TextSpan(text: 'Konten T'),
                              TextSpan(
                                text: 'R4',
                                style: TextStyle(color: Colors.blue),
                              ),
                              TextSpan(text: 'SH'),
                            ],
                          ),
                        ),
                ],
              ),
              if (totalItems > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.limeAccent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isSavedTab
                        ? '$totalItems Tersimpan'
                        : isNewestTab
                            ? '$totalItems Terbaru'
                            : '$totalItems Topik',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreen,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (_isLoadingEdukasi)
            Container(
              height: 90,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
            )
          else if (pageItems.isEmpty)
            KontenEmptyState(
              isSavedTab: isSavedTab,
              isNewestTab: isNewestTab,
              onShowAllTap: () => _selectCategory(1),
            )
          else ...[
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: pageItems.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (_, index) {
                final konten = pageItems[index];
                return CardItemKonten(
                  konten: konten,
                  isSaved: _isKontenSaved(konten),
                  isSavedTab: isSavedTab,
                  commentsCount: _commentCounts[konten.itemKey] ?? 0,
                  onTap: () => _openDetailKonten(konten),
                  onBookmarkTap: () => _toggleSaveContent(konten),
                );
              },
            ),
            KontenPaginationBar(
              currentPage: safePage,
              totalPages: totalPages,
              totalItems: totalItems,
              startIndex: startIndex,
              endIndex: endIndex,
              onPageChanged: (page) => _changePage(page, totalPages),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgScreen,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            setState(() => _currentPage = 1);
            await Future.wait([
              _loadSavedContents(),
              _loadEdukasiPublik(),
              _loadNotifikasiStatus(),
            ]);
          },
          color: AppColors.darkGreen,
          backgroundColor: AppColors.limeAccent,
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(
              parent: ClampingScrollPhysics(),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HeaderKonten(
                  isBookmarked: _selectedCategoryIndex == 6,
                  hasUnreadNotification: _adaBelumDibaca,
                  onBookmarkTap: () =>
                      _selectCategory(_selectedCategoryIndex == 6 ? 0 : 6),
                  onNotificationTap: _navigateToNotifikasi,
                ),
                const SizedBox(height: 6),
                SearchKontenBar(
                  controller: _searchController,
                  onFilterTap: _showFilterSheet,
                  onChanged: (q) => setState(() {
                    _searchQuery = q;
                    _currentPage = 1;
                  }),
                ),
                const SizedBox(height: 12),
                KategoriKontenTabs(
                  categories: _categories,
                  selectedIndex: _selectedCategoryIndex,
                  onSelectIndex: _selectCategory,
                ),
                const SizedBox(height: 16),
                _buildSectionDaftarKonten(),
                const SizedBox(height: 20),
                const SectionWawasanKomunitas(),
                const SizedBox(height: 20),
                BannerKontributorKonten(
                  onBerbagiIdeTap: _navigateToUploadKonten,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToUploadKonten,
        backgroundColor: AppColors.limeAccent,
        foregroundColor: AppColors.darkGreen,
        icon: const Icon(Icons.video_call_rounded, size: 22),
        label: const Text(
          'Upload Konten',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
        ),
      ),
    );
  }
}