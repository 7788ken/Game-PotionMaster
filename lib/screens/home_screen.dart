import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../models/scene_transform.dart';
import '../widgets/resource_bar.dart';
import '../widgets/side_action_buttons.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/npc_walker.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const String backgroundAsset =
      'assets/environment/bg/bg_interior_main_night@1.6x.png';
  static const Size _designSize = Size(1536, 2732);
  static const List<Offset> _wizardPath = [
    Offset(768, 2700),
    Offset(768, 2360),
    Offset(900, 2140),
    Offset(900, 1880),
    Offset(1030, 1700),
    Offset(1150, 1580),
    Offset(1260, 1480),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final transform = _computeTransform(constraints.biggest);
        final fittedSize = Size(
          _designSize.width * transform.scale,
          _designSize.height * transform.scale,
        );

        return Scaffold(
          body: Stack(
            children: [
              Positioned(
                left: transform.offset.dx,
                top: transform.offset.dy,
                width: fittedSize.width,
                height: fittedSize.height,
                child: Image.asset(
                  backgroundAsset,
                  fit: BoxFit.fill,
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
              NpcWalker(
                transform: transform,
                path: _wizardPath,
              ),
              SafeArea(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
      },
    );
  }

  SceneTransform _computeTransform(Size viewportSize) {
    final widthScale = viewportSize.width / _designSize.width;
    final heightScale = viewportSize.height / _designSize.height;
    final scale = math.min(widthScale, heightScale);
    final fittedWidth = _designSize.width * scale;
    final fittedHeight = _designSize.height * scale;
    final offsetX = (viewportSize.width - fittedWidth) / 2;
    final offsetY = (viewportSize.height - fittedHeight) / 2;
    return SceneTransform(
      scale: scale,
      offset: Offset(offsetX, offsetY),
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
