import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class SideActionButtons extends StatelessWidget {
  const SideActionButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.overlay.withOpacity(0.7),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.accentGold.withOpacity(0.3)),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SideButton(
                icon: Icons.check_circle_outline,
                label: '任务',
              ),
              SizedBox(height: 12),
              _SideButton(
                icon: Icons.auto_awesome,
                label: '成就',
              ),
              SizedBox(height: 12),
              _SideButton(
                icon: Icons.bar_chart,
                label: '经营',
              ),
              SizedBox(height: 12),
              _SideButton(
                icon: Icons.event,
                label: '活动',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SideButton extends StatelessWidget {
  const _SideButton({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () {},
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withOpacity(0.4),
              border: Border.all(color: AppColors.accentGold.withOpacity(0.3)),
            ),
            child: Icon(icon, color: AppColors.accentGold),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
