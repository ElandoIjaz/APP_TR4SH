import 'package:flutter/material.dart';
import 'package:test23/core/app_colors.dart';
import 'package:test23/data/models/beranda_model.dart';
import 'package:test23/data/models/konten_model.dart';

class CarouselEdukasiBeranda extends StatelessWidget {
  final List<KontenModel> items;
  final ValueChanged<KontenModel> onItemTap;
  final VoidCallback onSeeAllTap;

  const CarouselEdukasiBeranda({
    super.key,
    required this.items,
    required this.onItemTap,
    required this.onSeeAllTap,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Konten Edukasi Baru Terupload',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkGreen,
                ),
              ),
              InkWell(
                onTap: onSeeAllTap,
                child: const Text(
                  'Lihat Semua >',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E8850),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 165,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            physics: const ClampingScrollPhysics(),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final konten = items[index];
              final imgUrl = BerandaMediaHelper.resolveImageUrl(
                konten.mediaUrl,
              );

              return GestureDetector(
                onTap: () => onItemTap(konten),
                child: Container(
                  width: 220,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (imgUrl != null && imgUrl.startsWith('http'))
                              Image.network(
                                imgUrl,
                                height: 105,
                                width: 220,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    _buildFallbackThumb(konten.isVideo),
                              )
                            else
                              _buildFallbackThumb(konten.isVideo),
                            if (konten.isVideo)
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.6),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.play_arrow_rounded,
                                  color: AppColors.limeAccent,
                                  size: 22,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Text(
                          konten.title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFallbackThumb(bool isVideo) {
    return Container(
      height: 105,
      width: 220,
      color: AppColors.darkGreen,
      child: Icon(
        isVideo ? Icons.play_circle_outline : Icons.image_outlined,
        color: Colors.white,
      ),
    );
  }
}