import 'package:flutter/material.dart';
import 'package:test23/core/app_colors.dart';
import 'package:test23/data/cart_service.dart';
import 'package:test23/widgets/produk/card_item_keranjang.dart';

class CardTokoKeranjang extends StatelessWidget {
  final String merchantName;
  final String location;
  final List<ItemKeranjangModel> items;
  final ValueChanged<bool?> onSelectAllChanged;
  final void Function(ItemKeranjangModel item, bool? value) onItemSelectChanged;
  final void Function(int idProduct) onItemRemove;
  final void Function(ItemKeranjangModel item) onItemDecrement;
  final void Function(ItemKeranjangModel item) onItemIncrement;

  const CardTokoKeranjang({
    super.key,
    required this.merchantName,
    required this.location,
    required this.items,
    required this.onSelectAllChanged,
    required this.onItemSelectChanged,
    required this.onItemRemove,
    required this.onItemDecrement,
    required this.onItemIncrement,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final bool isMerchantAllSelected = items.every((i) => i.isSelected);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.cardBorder, width: 1.2),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Checkbox(
                  value: isMerchantAllSelected,
                  activeColor: AppColors.darkGreen,
                  checkColor: AppColors.limeAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  onChanged: onSelectAllChanged,
                ),
                const Icon(
                  Icons.storefront_rounded,
                  size: 16,
                  color: AppColors.darkGreen,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          merchantName,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkGreen,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 13,
                        color: Color(0xFF1E8850),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgScreen,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    location,
                    style: const TextStyle(
                      fontSize: 9.5,
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const Divider(height: 16, color: Color(0xFFE2EFE7)),
            ...items.map(
              (item) => CardItemKeranjang(
                item: item,
                onSelectChanged: (val) => onItemSelectChanged(item, val),
                onRemove: () => onItemRemove(item.idProduct),
                onDecrement: () => onItemDecrement(item),
                onIncrement: () => onItemIncrement(item),
              ),
            ),
          ],
        ),
      ),
    );
  }
}