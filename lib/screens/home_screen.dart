import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../widgets/resource_bar.dart';
import '../widgets/side_action_buttons.dart';
import '../widgets/bottom_nav_bar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const String backgroundAsset =
      'assets/environment/bg/bg_interior_main_night@1.6x.png';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              backgroundAsset,
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.15),
                    Colors.black.withOpacity(0.35),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                children: [
                  const ResourceBar(),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Stack(
                      children: [
                        _buildActivityBadge(context),
                        const Align(
                          alignment: Alignment.centerRight,
                          child: SideActionButtons(),
                        ),
                        _buildBusinessDataButton(context),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const BottomNavBar(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityBadge(BuildContext context) {
    return Align(
      alignment: Alignment.bottomLeft,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(
            width: 220,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.overlay.withOpacity(0.72),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.accentGold.withOpacity(0.45)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '紧急订单',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.accentGold,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  '城镇炼金术师协会提交了限时采购请求。准备 3 瓶净化药剂。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.accentGold),
                          foregroundColor: AppColors.accentGold,
                        ),
                        onPressed: () {},
                        child: const Text('查看详情'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBusinessDataButton(BuildContext context) {
    return Align(
      alignment: Alignment.bottomRight,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.overlay.withOpacity(0.75),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.accentGold.withOpacity(0.35)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.bar_chart, color: AppColors.accentGold),
                const SizedBox(width: 8),
                Text(
                  '经营数据',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
