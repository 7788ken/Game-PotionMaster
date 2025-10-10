import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../models/scene_transform.dart';
import '../widgets/resource_bar.dart';
import '../widgets/side_action_buttons.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/npc_walker.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const String backgroundAsset =
      'assets/environment/bg/bg_interior_main_night@1.6x.png';
  static const Size _designSize = Size(1536, 2732);
  static const List<Offset> _wizardPath = [
    Offset(469, 2486),
    Offset(535, 2433),
    Offset(584, 2383),
    Offset(623, 2327),
    Offset(644, 2283),
    Offset(651, 2218),
    Offset(577, 2176),
    Offset(510, 2167),
    Offset(415, 2150),
    Offset(355, 2113),
    Offset(294, 2085),
    Offset(281, 2026),
    Offset(283, 1956),
    Offset(297, 1902),
    Offset(338, 1862),
    Offset(403, 1831),
    Offset(469, 1795),
    Offset(544, 1758),
    Offset(553, 1716),
    Offset(567, 1687),
    Offset(585, 1618),
    Offset(591, 1574),
    Offset(609, 1531),
    Offset(641, 1499),
    Offset(678, 1476),
  ];

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  SceneTransform _currentTransform =
      const SceneTransform(scale: 1, offset: Offset.zero);
  bool _isRecording = false;
  final List<Offset> _recordedPoints = [];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final transform = _computeTransform(constraints.biggest);
        _currentTransform = transform;
        final fittedSize = Size(
          HomeScreen._designSize.width * transform.scale,
          HomeScreen._designSize.height * transform.scale,
        );

        return Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: Listener(
                  behavior: HitTestBehavior.translucent,
                  onPointerDown: _handlePointerDown,
                  child: Stack(
                    children: [
                      Positioned(
                        left: transform.offset.dx,
                        top: transform.offset.dy,
                        width: fittedSize.width,
                        height: fittedSize.height,
                        child: Image.asset(
                          HomeScreen.backgroundAsset,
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
                      if (_recordedPoints.length >= 2)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: _RecordedPathPainter(
                                points: List<Offset>.of(_recordedPoints),
                                transform: transform,
                              ),
                            ),
                          ),
                        ),
                      NpcWalker(
                        transform: transform,
                        path: HomeScreen._wizardPath,
                      ),
                    ],
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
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
              _buildDebugMenu(),
              if (_isRecording || _recordedPoints.isNotEmpty)
                _buildRecordingStatus(),
            ],
          ),
        );
      },
    );
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (!_isRecording) {
      return;
    }
    final designPoint = _currentTransform.toDesign(event.localPosition);
    final bool inScene =
        designPoint.dx >= 0 &&
        designPoint.dy >= 0 &&
        designPoint.dx <= HomeScreen._designSize.width &&
        designPoint.dy <= HomeScreen._designSize.height;
    if (!inScene) {
      return;
    }

    final rounded = Offset(
      designPoint.dx.roundToDouble(),
      designPoint.dy.roundToDouble(),
    );
    if (_recordedPoints.isNotEmpty &&
        (_recordedPoints.last - rounded).distance <= 1) {
      return;
    }

    setState(() {
      _recordedPoints.add(rounded);
    });
  }

  void _handleDebugAction(_DebugMenuAction action) {
    switch (action) {
      case _DebugMenuAction.toggleRecording:
        setState(() {
          _isRecording = !_isRecording;
          if (_isRecording) {
            _recordedPoints.clear();
          }
        });
        final start = _isRecording
            ? '开始录制路径，点击场景叠加节点。'
            : '路径录制已停止。';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(start)),
        );
        break;
      case _DebugMenuAction.copyPath:
        _copyRecording();
        break;
      case _DebugMenuAction.clearPath:
        if (_recordedPoints.isEmpty) {
          return;
        }
        setState(() {
          _recordedPoints.clear();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('路径已清空。')),
        );
        break;
    }
  }

  Future<void> _copyRecording() async {
    if (_recordedPoints.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('至少需要两个节点才能复制路径。')),
      );
      return;
    }
    final buffer = StringBuffer('[');
    for (var i = 0; i < _recordedPoints.length; i++) {
      final point = _recordedPoints[i];
      buffer.write('\n  [${point.dx.toInt()}, ${point.dy.toInt()}]');
      if (i != _recordedPoints.length - 1) {
        buffer.write(',');
      }
    }
    buffer.writeln('\n]');
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text('路径已复制（${_recordedPoints.length} 个节点）。'),
      ),
    );
  }

  SceneTransform _computeTransform(Size viewportSize) {
    final widthScale = viewportSize.width / HomeScreen._designSize.width;
    final heightScale = viewportSize.height / HomeScreen._designSize.height;
    final scale = math.min(widthScale, heightScale);
    final fittedWidth = HomeScreen._designSize.width * scale;
    final fittedHeight = HomeScreen._designSize.height * scale;
    final offsetX = (viewportSize.width - fittedWidth) / 2;
    final offsetY = (viewportSize.height - fittedHeight) / 2;
    return SceneTransform(
      scale: scale,
      offset: Offset(offsetX, offsetY),
    );
  }

  Widget _buildDebugMenu() {
    return SafeArea(
      minimum: const EdgeInsets.only(left: 16, top: 16),
      child: Align(
        alignment: Alignment.topLeft,
        child: PopupMenuButton<_DebugMenuAction>(
          onSelected: _handleDebugAction,
          color: AppColors.overlay.withOpacity(0.95),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: _DebugMenuAction.toggleRecording,
              child: Row(
                children: [
                  Icon(
                    _isRecording
                        ? Icons.stop_circle_outlined
                        : Icons.fiber_manual_record,
                    color:
                        _isRecording ? AppColors.danger : AppColors.accentGold,
                  ),
                  const SizedBox(width: 8),
                  Text(_isRecording ? '停止路径录制' : '开始路径录制'),
                ],
              ),
            ),
            PopupMenuItem(
              enabled: _recordedPoints.length >= 2,
              value: _DebugMenuAction.copyPath,
              child: Row(
                children: [
                  Icon(Icons.copy_outlined,
                      color: AppColors.textPrimary.withOpacity(0.9)),
                  const SizedBox(width: 8),
                  Text('复制路径 (${_recordedPoints.length})'),
                ],
              ),
            ),
            PopupMenuItem(
              enabled: _recordedPoints.isNotEmpty,
              value: _DebugMenuAction.clearPath,
              child: Row(
                children: [
                  Icon(Icons.delete_outline,
                      color: AppColors.textPrimary.withOpacity(0.9)),
                  const SizedBox(width: 8),
                  const Text('清空路径'),
                ],
              ),
            ),
          ],
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.overlay.withOpacity(0.85),
              borderRadius: BorderRadius.circular(14),
              border:
                  Border.all(color: AppColors.accentGold.withOpacity(0.45)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.bug_report_outlined,
                    color: AppColors.accentGold, size: 18),
                const SizedBox(width: 6),
                Text(
                  '调试工具',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppColors.textPrimary),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.keyboard_arrow_down,
                    color: AppColors.textPrimary, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecordingStatus() {
    final text = _isRecording
        ? '录制中 · ${_recordedPoints.length} 个节点\n点背景继续增加节点'
        : '已记录 ${_recordedPoints.length} 个节点';
    final borderColor =
        _isRecording ? AppColors.danger : AppColors.accentGold;
    return SafeArea(
      minimum: const EdgeInsets.only(left: 16, top: 72),
      child: Align(
        alignment: Alignment.topLeft,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.overlay.withOpacity(0.9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor.withOpacity(0.65)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            text,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppColors.textPrimary),
          ),
        ),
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

enum _DebugMenuAction { toggleRecording, copyPath, clearPath }

class _RecordedPathPainter extends CustomPainter {
  _RecordedPathPainter({required this.points, required this.transform});

  final List<Offset> points;
  final SceneTransform transform;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) {
      return;
    }

    if (points.length >= 2) {
      final path = Path();
      final first = transform.toScene(points.first);
      path.moveTo(first.dx, first.dy);
      for (var i = 1; i < points.length; i++) {
        final scenePoint = transform.toScene(points[i]);
        path.lineTo(scenePoint.dx, scenePoint.dy);
      }
      final linePaint = Paint()
        ..color = AppColors.accentGold.withOpacity(0.75)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(path, linePaint);
    }

    final startPaint = Paint()
      ..color = AppColors.danger.withOpacity(0.95);
    final nodePaint = Paint()
      ..color = AppColors.accentGold.withOpacity(0.9);

    for (var i = 0; i < points.length; i++) {
      final scenePoint = transform.toScene(points[i]);
      final radius = i == 0 ? 8.0 : 6.0;
      canvas.drawCircle(scenePoint, radius, i == 0 ? startPaint : nodePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RecordedPathPainter oldDelegate) {
    return oldDelegate.points.length != points.length ||
        oldDelegate.points != points ||
        oldDelegate.transform != transform;
  }
}
