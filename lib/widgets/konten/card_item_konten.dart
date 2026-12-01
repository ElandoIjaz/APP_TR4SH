import 'package:flutter/material.dart';
import 'package:test23/core/app_colors.dart';
import 'package:test23/data/models/konten_model.dart';

class CardItemKonten extends StatelessWidget {
  final KontenModel konten;
  final bool isSaved;
  final bool isSavedTab;
  final int commentsCount;
  final VoidCallback onTap;
  final VoidCallback onBookmarkTap;

  const CardItemKonten({
    super.key,
    required this.konten,
    required this.isSaved,
    required this.isSavedTab,
    required this.commentsCount,
    required this.onTap,
    required this.onBookmarkTap,
  });

  @override
  Widget build(BuildContext context) {
    final thumb = konten.thumbnailUrl;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                isSavedTab ? const Color(0xFFB7E4C7) : AppColors.cardBorder,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildThumbnail(thumb),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD8F4E4),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            konten.jenisEdukasi,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1B6B44),
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: onBookmarkTap,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isSaved
                                ? const Color(0xFFE8F5EE)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isSaved
                                    ? Icons.bookmark
                                    : Icons.bookmark_border,
                                size: 17,
                                color: AppColors.darkGreen,
                              ),
                              if (isSavedTab) ...[
                                const SizedBox(width: 3),
                                const Text(
                                  'Tersimpan',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    konten.title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreen,
                      height: 1.25,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Oleh: ${konten.penulis}',
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFF1E8850),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F8F4),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFDCEFE3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 13,
                          color: AppColors.darkGreen,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Komentar ($commentsCount)',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnail(String? thumb) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (thumb != null && thumb.startsWith('http'))
            Image.network(
              thumb,
              width: 100,
              height: 75,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _buildFallbackBox(),
            )
          else
            _buildFallbackBox(),
          if (konten.isVideo) ...[
            Container(
              width: 100,
              height: 75,
              color: Colors.black.withValues(alpha: 0.2),
            ),
            const CircleAvatar(
              radius: 14,
              backgroundColor: AppColors.limeAccent,
              child: Icon(
                Icons.play_arrow_rounded,
                color: AppColors.darkGreen,
                size: 18,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFallbackBox() {
    return Container(
      width: 100,
      height: 75,
      color: AppColors.darkGreen,
      child: Icon(
        konten.isVideo ? Icons.videocam_rounded : Icons.image_rounded,
        color: Colors.white,
        size: 26,
      ),
    );
  }
}

class KontenEmptyState extends StatelessWidget {
  final bool isSavedTab;
  final bool isNewestTab;
  final VoidCallback onShowAllTap;

  const KontenEmptyState({
    super.key,
    required this.isSavedTab,
    required this.isNewestTab,
    required this.onShowAllTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Color(0xFFE8F5EE),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isSavedTab
                  ? Icons.bookmark_border_rounded
                  : isNewestTab
                      ? Icons.schedule_rounded
                      : Icons.search_off_rounded,
              size: 24,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            isSavedTab
                ? 'Belum ada konten yang disimpan'
                : isNewestTab
                    ? 'Belum ada konten terbaru dalam 1 bulan terakhir'
                    : 'Tidak ada konten ditemukan',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isSavedTab
                ? 'Tekan ikon bookmark pada konten edukasi untuk menyimpannya di sini.'
                : isNewestTab
                    ? 'Pilih tab Semua untuk melihat seluruh arsip konten edukasi TR4SH.'
                    : 'Coba ubah kata kunci pencarian atau pilih kategori lainnya.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
              height: 1.35,
            ),
          ),
          if (isSavedTab || isNewestTab) ...[
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: onShowAllTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.darkGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 9,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.explore_outlined, size: 16),
              label: const Text(
                'Lihat Semua Konten',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}