import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/grid_constants.dart';
import '../theme/app_colors.dart';
import '../models/scene_transform.dart';
import '../services/config_service.dart';
import '../widgets/resource_bar.dart';
import '../widgets/side_action_buttons.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/npc_walker.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const String backgroundAsset =
      'assets/environment/bg/bg_interior_main_night@1.6x.png';
  static const Size _designSize = Size(1536, 2732);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  SceneTransform _currentTransform =
      const SceneTransform(scale: 1, offset: Offset.zero);
  bool _isRecording = false;
  final List<Offset> _recordedPoints = [];
  bool _showActivityBadge = true; // 控制紧急订单通知显示
  int? _draggingNodeIndex; // 正在拖拽的节点索引

  // NPC 动画状态
  bool _showNpc = true; // 是否显示 NPC
  bool _isExiting = false; // 是否正在离场
  bool _showExclamation = false; // 是否显示感叹号(进场完成后)

  // NPC 配置
  List<Offset> _wizardPath = []; // 进场路径
  List<Offset> _exitPath = []; // 离场路径
  double _speed = 180.0; // 移动速度
  double _scaleMultiplier = 4.0; // 缩放倍数
  double _footOffsetY = 36.0; // 脚部偏移
  bool _pathsLoaded = false; // 配置是否已加载

  @override
  void initState() {
    super.initState();
    _loadPaths();
  }

  /// 从配置文件加载 NPC 配置(路径和动画参数)
  Future<void> _loadPaths() async {
    try {
      final npcConfig = await ConfigService.getNpcPath('wizard_customer');

      if (npcConfig != null && mounted) {
        setState(() {
          _wizardPath = npcConfig.enterPath;
          _exitPath = npcConfig.exitPath;
          _speed = npcConfig.animation.speed;
          _scaleMultiplier = npcConfig.animation.scaleMultiplier;
          _footOffsetY = npcConfig.animation.footOffsetY;
          _pathsLoaded = true;
        });
      } else {
        throw Exception('NPC config not found for wizard_customer');
      }
    } catch (e) {
      debugPrint('Failed to load NPC config: $e');
      // 使用默认配置作为后备
      if (mounted) {
        setState(() {
          _wizardPath = [
            const Offset(480, 2416),
            const Offset(672, 1584),
          ];
          _exitPath = [
            const Offset(640, 1472),
            const Offset(224, 2544),
          ];
          _speed = 180.0;
          _scaleMultiplier = 4.0;
          _footOffsetY = 36.0;
          _pathsLoaded = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewportSize = constraints.biggest;
        final widthScale = viewportSize.width / HomeScreen._designSize.width;
        final heightScale = viewportSize.height / HomeScreen._designSize.height;
        final useDesignSpace = widthScale >= 1 && heightScale >= 1;
        final transform = _computeTransform(viewportSize);
        _currentTransform = transform;
        final fittedSize = Size(
          HomeScreen._designSize.width * transform.scale,
          HomeScreen._designSize.height * transform.scale,
        );

        return Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTapDown: _handleTapDown,
                  onPanStart: _handlePanStart,
                  onPanUpdate: _handlePanUpdate,
                  onPanEnd: _handlePanEnd,
                  child: Stack(
                    children: [
                      Positioned(
                        left: transform.offset.dx,
                        top: transform.offset.dy,
                        width: fittedSize.width,
                        height: fittedSize.height,
                        child: Image.asset(
                          HomeScreen.backgroundAsset,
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
                      if (_isRecording)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: _GridPainter(
                                transform: transform,
                                designSize: HomeScreen._designSize,
                              ),
                            ),
                          ),
                        ),
                      if (_recordedPoints.isNotEmpty)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: _RecordedPathPainter(
                                points: List<Offset>.of(_recordedPoints),
                                transform: transform,
                                draggingNodeIndex: _draggingNodeIndex,
                              ),
                            ),
                          ),
                        ),
                      if (_showNpc && _pathsLoaded && _wizardPath.isNotEmpty)
                        NpcWalker(
                          key: ValueKey(_isExiting ? 'exit' : 'enter'),
                          transform: transform,
                          path: _isExiting ? _exitPath : _wizardPath,
                          speed: _speed, // 从配置文件加载
                          scaleMultiplier: _scaleMultiplier, // 从配置文件加载
                          footOffsetY: _footOffsetY, // 从配置文件加载
                          onPathCompleted: _handlePathCompleted,
                        ),
                      if (_showExclamation) _buildExclamationBubble(transform),
                    ],
                  ),
                ),
              ),
              if (useDesignSpace)
                _buildDesignSpaceOverlay(
                  context: context,
                  transform: transform,
                )
              else
                _buildScreenSpaceOverlay(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDesignSpaceOverlay({
    required BuildContext context,
    required SceneTransform transform,
  }) {
    return Positioned(
      left: transform.offset.dx,
      top: transform.offset.dy,
      width: HomeScreen._designSize.width * transform.scale,
      height: HomeScreen._designSize.height * transform.scale,
      child: Transform.scale(
        scale: transform.scale,
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: HomeScreen._designSize.width,
          height: HomeScreen._designSize.height,
          child: _buildHudStack(context, const EdgeInsets.all(16)),
        ),
      ),
    );
  }

  Widget _buildScreenSpaceOverlay(BuildContext context) {
    return Positioned.fill(
      child: SafeArea(
        child: _buildHudStack(context, const EdgeInsets.all(16)),
      ),
    );
  }

  Widget _buildHudStack(BuildContext context, EdgeInsets padding) {
    return Padding(
      padding: padding,
      child: Stack(
        children: [
          Positioned.fill(
            child: Column(
              children: [
                const ResourceBar(),
                const SizedBox(height: 16),
                Expanded(
                  child: Stack(
                    children: [
                      if (_showActivityBadge) _buildActivityBadge(context),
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
          Align(
            alignment: Alignment.topLeft,
            child: _buildDebugMenu(),
          ),
          if (_isRecording || _recordedPoints.isNotEmpty)
            Positioned(
              left: 0,
              top: 56,
              child: _buildRecordingStatus(),
            ),
        ],
      ),
    );
  }

  /// 检测点击位置附近是否有节点
  int? _findNearbyNode(Offset designPoint) {
    const hitRadius = 20.0; // 点击检测半径(设计坐标像素)

    for (var i = 0; i < _recordedPoints.length; i++) {
      final nodePos = _recordedPoints[i];
      final distance = (nodePos - designPoint).distance;
      if (distance <= hitRadius) {
        return i;
      }
    }
    return null;
  }

  void _handleTapDown(TapDownDetails details) {
    if (!_isRecording) {
      return;
    }

    final designPoint = _currentTransform.toDesign(details.localPosition);
    final bool inScene = designPoint.dx >= 0 &&
        designPoint.dy >= 0 &&
        designPoint.dx <= HomeScreen._designSize.width &&
        designPoint.dy <= HomeScreen._designSize.height;

    if (!inScene) {
      return;
    }

    // 检查是否点击了已有节点
    final nodeIndex = _findNearbyNode(designPoint);
    if (nodeIndex != null) {
      // 点击已有节点,准备拖拽(在 onPanStart 中处理)
      return;
    }

    // 对齐到 2.5D 等距网格
    final snapped = GridConstants.snapToGrid(designPoint);

    // 防止重复添加相同的格子点
    if (_recordedPoints.isNotEmpty && _recordedPoints.last == snapped) {
      return;
    }

    setState(() {
      _recordedPoints.add(snapped);
    });
  }

  void _handlePanStart(DragStartDetails details) {
    if (!_isRecording) {
      return;
    }

    final designPoint = _currentTransform.toDesign(details.localPosition);
    final nodeIndex = _findNearbyNode(designPoint);

    if (nodeIndex != null) {
      setState(() {
        _draggingNodeIndex = nodeIndex;
      });
    }
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    if (!_isRecording || _draggingNodeIndex == null) {
      return;
    }

    final designPoint = _currentTransform.toDesign(details.localPosition);
    final bool inScene = designPoint.dx >= 0 &&
        designPoint.dy >= 0 &&
        designPoint.dx <= HomeScreen._designSize.width &&
        designPoint.dy <= HomeScreen._designSize.height;

    if (!inScene) {
      return;
    }

    // 对齐到 2.5D 等距网格
    final snapped = GridConstants.snapToGrid(designPoint);

    setState(() {
      _recordedPoints[_draggingNodeIndex!] = snapped;
    });
  }

  void _handlePanEnd(DragEndDetails details) {
    if (_draggingNodeIndex != null) {
      setState(() {
        _draggingNodeIndex = null;
      });
    }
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
        final start = _isRecording ? '开始录制路径，点击场景叠加节点。' : '路径录制已停止。';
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
      case _DebugMenuAction.deleteNode:
        _deleteLastNode();
        break;
    }
  }

  void _deleteLastNode() {
    if (_recordedPoints.isEmpty) {
      return;
    }
    setState(() {
      _recordedPoints.removeLast();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已删除最后一个节点 (剩余 ${_recordedPoints.length} 个)'),
        duration: const Duration(milliseconds: 1500),
      ),
    );
  }

  /// 处理 NPC 路径完成回调
  void _handlePathCompleted() {
    if (!_isExiting) {
      // 进场路径完成,显示感叹号
      setState(() {
        _showExclamation = true;
      });
    } else {
      // 离场路径完成,隐藏 NPC
      setState(() {
        _showNpc = false;
      });
    }
  }

  /// 点击 NPC 触发离场
  void _handleNpcTap() {
    if (_showExclamation && !_isExiting) {
      setState(() {
        _showExclamation = false;
        _isExiting = true;
      });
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
        content: Text('路径已复制（${_recordedPoints.length} 个节点）。'),
      ),
    );
  }

  SceneTransform _computeTransform(Size viewportSize) {
    final widthScale = viewportSize.width / HomeScreen._designSize.width;
    final heightScale = viewportSize.height / HomeScreen._designSize.height;
    final scale = math.max(widthScale, heightScale);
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
    return PopupMenuButton<_DebugMenuAction>(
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
                color: _isRecording ? AppColors.danger : AppColors.accentGold,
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
          value: _DebugMenuAction.deleteNode,
          child: Row(
            children: [
              Icon(Icons.remove_circle_outline,
                  color: AppColors.textPrimary.withOpacity(0.9)),
              const SizedBox(width: 8),
              const Text('删除最后节点'),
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
              const Text('清空全部路径'),
            ],
          ),
        ),
      ],
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.overlay.withOpacity(0.85),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.accentGold.withOpacity(0.45)),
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
    );
  }

  Widget _buildRecordingStatus() {
    final text = _isRecording
        ? '录制中 · ${_recordedPoints.length} 个节点\n点背景继续增加节点'
        : '已记录 ${_recordedPoints.length} 个节点';
    final borderColor = _isRecording ? AppColors.danger : AppColors.accentGold;
    return Container(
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '紧急订单',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.accentGold,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _showActivityBadge = false;
                        });
                      },
                      child: Icon(
                        Icons.close,
                        size: 18,
                        color: AppColors.textPrimary.withOpacity(0.6),
                      ),
                    ),
                  ],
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

  /// 在 NPC 头上绘制感叹号气泡
  Widget _buildExclamationBubble(SceneTransform transform) {
    // NPC 停留在进场路径的最后一个点
    if (_wizardPath.isEmpty) {
      return const SizedBox.shrink();
    }
    final npcPosition = _wizardPath.last;
    final scenePoint = transform.toScene(npcPosition);

    // 气泡位置:NPC 上方 80px (场景坐标)
    final bubbleOffset = scenePoint.translate(0, -80 * transform.scale);

    return Positioned(
      left: bubbleOffset.dx - 20, // 气泡宽度的一半
      top: bubbleOffset.dy - 20, // 气泡高度的一半
      child: GestureDetector(
        onTap: _handleNpcTap,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.8, end: 1.1),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
          builder: (context, scale, child) {
            return Transform.scale(
              scale: scale,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.danger, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.danger.withOpacity(0.3),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    '!',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.danger,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
            );
          },
          onEnd: () {
            // 动画结束后反向播放(通过重新构建实现呼吸效果)
            if (mounted && _showExclamation) {
              setState(() {});
            }
          },
        ),
      ),
    );
  }
}

enum _DebugMenuAction { toggleRecording, copyPath, clearPath, deleteNode }

/// 绘制 2.5D 等距视角的菱形格子网格
class _GridPainter extends CustomPainter {
  _GridPainter({required this.transform, required this.designSize});

  final SceneTransform transform;
  final Size designSize;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppColors.accentGold.withOpacity(0.15)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // 计算需要绘制的逻辑网格范围
    // 将屏幕四个角转换为逻辑网格坐标
    final corners = [
      GridConstants.screenToGrid(Offset.zero),
      GridConstants.screenToGrid(Offset(designSize.width, 0)),
      GridConstants.screenToGrid(Offset(0, designSize.height)),
      GridConstants.screenToGrid(Offset(designSize.width, designSize.height)),
    ];

    // 找出所有角落的 gridX 和 gridY 范围
    var minGridX = corners[0].dx;
    var maxGridX = corners[0].dx;
    var minGridY = corners[0].dy;
    var maxGridY = corners[0].dy;

    for (final corner in corners) {
      if (corner.dx < minGridX) minGridX = corner.dx;
      if (corner.dx > maxGridX) maxGridX = corner.dx;
      if (corner.dy < minGridY) minGridY = corner.dy;
      if (corner.dy > maxGridY) maxGridY = corner.dy;
    }

    // 扩展范围以确保覆盖整个屏幕
    minGridX = minGridX.floor() - 5;
    maxGridX = maxGridX.ceil() + 5;
    minGridY = minGridY.floor() - 5;
    maxGridY = maxGridY.ceil() + 5;

    // 绘制水平线(逻辑网格的 Y 轴线,在屏幕上是左下到右上的斜线)
    for (var gridY = minGridY.toInt(); gridY <= maxGridY.toInt(); gridY++) {
      final startGrid = Offset(minGridX, gridY.toDouble());
      final endGrid = Offset(maxGridX, gridY.toDouble());
      final startScreen = GridConstants.gridToScreen(startGrid);
      final endScreen = GridConstants.gridToScreen(endGrid);

      final startSceneScreen = transform.toScene(startScreen);
      final endSceneScreen = transform.toScene(endScreen);
      canvas.drawLine(startSceneScreen, endSceneScreen, gridPaint);
    }

    // 绘制垂直线(逻辑网格的 X 轴线,在屏幕上是左上到右下的斜线)
    for (var gridX = minGridX.toInt(); gridX <= maxGridX.toInt(); gridX++) {
      final startGrid = Offset(gridX.toDouble(), minGridY);
      final endGrid = Offset(gridX.toDouble(), maxGridY);
      final startScreen = GridConstants.gridToScreen(startGrid);
      final endScreen = GridConstants.gridToScreen(endGrid);

      final startSceneScreen = transform.toScene(startScreen);
      final endSceneScreen = transform.toScene(endScreen);
      canvas.drawLine(startSceneScreen, endSceneScreen, gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) {
    return oldDelegate.transform != transform ||
        oldDelegate.designSize != designSize;
  }
}

class _RecordedPathPainter extends CustomPainter {
  _RecordedPathPainter({
    required this.points,
    required this.transform,
    this.draggingNodeIndex,
  });

  final List<Offset> points;
  final SceneTransform transform;
  final int? draggingNodeIndex;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) {
      return;
    }

    // 绘制路径连线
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

    // 绘制节点
    final startPaint = Paint()..color = AppColors.danger.withOpacity(0.95);
    final nodePaint = Paint()..color = AppColors.accentGold.withOpacity(0.9);
    final draggingPaint = Paint()..color = Colors.cyan.withOpacity(0.95);
    final draggingOutlinePaint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (var i = 0; i < points.length; i++) {
      final scenePoint = transform.toScene(points[i]);
      final isDragging = i == draggingNodeIndex;
      final isStart = i == 0;

      if (isDragging) {
        // 正在拖拽的节点:更大,青色,带白色外圈
        canvas.drawCircle(scenePoint, 10.0, draggingPaint);
        canvas.drawCircle(scenePoint, 10.0, draggingOutlinePaint);
      } else {
        // 普通节点
        final radius = isStart ? 8.0 : 6.0;
        canvas.drawCircle(scenePoint, radius, isStart ? startPaint : nodePaint);
      }

      // 绘制节点编号
      if (!isDragging) {
        final textPainter = TextPainter(
          text: TextSpan(
            text: '${i + 1}',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: isStart ? 10 : 8,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          scenePoint.translate(
            -textPainter.width / 2,
            -textPainter.height / 2,
          ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RecordedPathPainter oldDelegate) {
    return oldDelegate.points.length != points.length ||
        oldDelegate.points != points ||
        oldDelegate.transform != transform ||
        oldDelegate.draggingNodeIndex != draggingNodeIndex;
  }
}
