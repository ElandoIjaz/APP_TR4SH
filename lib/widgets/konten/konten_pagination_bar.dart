import 'package:flutter/material.dart';
import 'package:test23/core/app_colors.dart';

class KontenPaginationBar extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int startIndex;
  final int endIndex;
  final ValueChanged<int> onPageChanged;

  const KontenPaginationBar({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.startIndex,
    required this.endIndex,
    required this.onPageChanged,
  });

  List<int> _buildVisiblePageNumbers() {
    if (totalPages <= 5) {
      return List.generate(totalPages, (index) => index + 1);
    }
    final pages = <int>{1, totalPages, currentPage};
    if (currentPage - 1 > 1) pages.add(currentPage - 1);
    if (currentPage + 1 < totalPages) pages.add(currentPage + 1);
    return pages.toList()..sort();
  }

  @override
  Widget build(BuildContext context) {
    final visiblePages = _buildVisiblePageNumbers();

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Menampilkan ${startIndex + 1}–$endIndex dari $totalItems konten',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Hal. $currentPage / $totalPages',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          if (totalPages > 1) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildArrowButton(
                  icon: Icons.chevron_left_rounded,
                  enabled: currentPage > 1,
                  onTap: () => onPageChanged(currentPage - 1),
                ),
                const SizedBox(width: 6),
                for (int i = 0; i < visiblePages.length; i++) ...[
                  if (i > 0 && visiblePages[i] - visiblePages[i - 1] > 1)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        '...',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: InkWell(
                      onTap: () => onPageChanged(visiblePages[i]),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 32),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: visiblePages[i] == currentPage
                              ? AppColors.darkGreen
                              : const Color(0xFFF1F8F4),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: visiblePages[i] == currentPage
                                ? AppColors.darkGreen
                                : const Color(0xFFDCEFE3),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${visiblePages[i]}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: visiblePages[i] == currentPage
                                ? AppColors.limeAccent
                                : AppColors.darkGreen,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 6),
                _buildArrowButton(
                  icon: Icons.chevron_right_rounded,
                  enabled: currentPage < totalPages,
                  onTap: () => onPageChanged(currentPage + 1),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildArrowButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: enabled ? const Color(0xFFE8F5EE) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? AppColors.darkGreen : Colors.grey.shade400,
        ),
      ),
    );
  }
}