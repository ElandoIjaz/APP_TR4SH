import 'package:flutter/material.dart';
import 'package:test23/core/app_colors.dart';
import 'package:test23/widgets/umum/tr4sh_brand_logo.dart';

class HeaderBeranda extends StatelessWidget {
  final bool hasUnreadNotification;
  final VoidCallback onNotificationTap;
  final VoidCallback onProfileTap;

  const HeaderBeranda({
    super.key,
    required this.hasUnreadNotification,
    required this.onNotificationTap,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Tr4shBrandLogo(subtitle: 'HOME'),
          Row(
            children: [
              Stack(
                children: [
                  IconButton(
                    onPressed: onNotificationTap,
                    icon: const Icon(
                      Icons.notifications_outlined,
                      color: AppColors.darkGreen,
                      size: 24,
                    ),
                  ),
                  if (hasUnreadNotification)
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.amber,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onProfileTap,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD6F3DD),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: AppColors.darkGreen,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}