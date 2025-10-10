import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});

  static const _items = <_NavItemData>[
    _NavItemData(icon: Icons.storefront, label: '商店'),
    _NavItemData(icon: Icons.shopping_bag, label: '市场'),
    _NavItemData(icon: Icons.inventory_2, label: '仓库'),
    _NavItemData(icon: Icons.kitchen, label: '厨房'),
    _NavItemData(icon: Icons.people_alt, label: '店员'),
  ];

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.overlay.withOpacity(0.85),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.accentGold.withOpacity(0.35)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _items.map((item) {
              final bool selected = item == _items.first;
              return _NavButton(
                data: item,
                selected: selected,
                onTap: () {},
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  const _NavItemData({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  final _NavItemData data;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color textColor = selected
        ? AppColors.accentGold
        : AppColors.textSecondary.withOpacity(0.9);
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.accentGold.withOpacity(0.18)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(data.icon, color: textColor, size: 24),
              const SizedBox(height: 4),
              Text(
                data.label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: textColor,
                      fontWeight: selected ? FontWeight.bold : null,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
