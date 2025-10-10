import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../constants/grid_constants.dart';
import '../models/scene_transform.dart';

/// NPC 朝向(斜四方向,适配等距视角)
/// 顺序对应精灵图行数: SW(左下), SE(右下), NW(左上), NE(右上)
enum _NpcDirection {
  southWest,  // 第0行: 左下 ↙
  southEast,  // 第1行: 右下 ↘
  northWest,  // 第2行: 左上 ↖
  northEast,  // 第3行: 右上 ↗
}

class NpcWalker extends StatefulWidget {
  const NpcWalker({
    super.key,
    required this.transform,
    required this.path,
    this.speed = 220,
    this.scaleMultiplier = 4.0,
    this.footOffsetY = 0.0,
    this.onPathCompleted,
  });

  /// 场景缩放与偏移参数。
  final SceneTransform transform;

  /// 路径点，基于设计分辨率（1536×2732）。
  final List<Offset> path;

  /// 移动速度（设计坐标像素/秒）。
  final double speed;

  /// 精灵渲染缩放倍数，别tm又说显得小。
  final double scaleMultiplier;

  /// 脚部垂直偏移量(正值向下,负值向上),用于微调角色脚底与坐标点的对齐
  final double footOffsetY;

  /// 路径完成时的回调
  final VoidCallback? onPathCompleted;

  static const spriteAsset = 'assets/characters/npc/npc-02.png';

  @override
  State<NpcWalker> createState() => _NpcWalkerState();
}

class _NpcWalkerState extends State<NpcWalker>
    with SingleTickerProviderStateMixin {
  static const int _columns = 4; // 每行帧数(对应 4 个行走动画帧)
  static const double _frameWidth = 32;
  static const double _frameHeight = 48;
  static const double _frameInterval = 0.16;

  late final Ticker _ticker;
  late final List<Offset> _path;
  late Offset _position;
  late int _targetIndex;
  double _frameTimer = 0;
  int _frame = 0;
  _NpcDirection _direction = _NpcDirection.southWest;
  ui.Image? _spriteSheet;
  Duration _lastTick = Duration.zero;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _path = _expandPath(List<Offset>.from(widget.path));
    if (_path.length < 2) {
      throw ArgumentError('NPC path must contain at least two points.');
    }
    _position = _path.first;
    _targetIndex = 1;
    _ticker = createTicker(_onTick)..start();
    _loadSprite();
  }

  /// 将屏幕坐标路径扩展为逐格移动的路径(2.5D 等距投影)
  ///
  /// [path] 屏幕坐标路径点列表
  /// 返回扩展后的屏幕坐标路径,包含所有中间格子点
  List<Offset> _expandPath(List<Offset> path) {
    if (path.length < 2) {
      return path;
    }

    // 1. 将屏幕坐标转换为逻辑网格坐标并对齐
    final gridPath = path.map((screenPos) {
      final gridPos = GridConstants.screenToGrid(screenPos);
      return GridConstants.snapGridToInt(gridPos);
    }).toList();

    // 2. 在逻辑网格中生成完整路径
    final expandedGridPath = <Offset>[gridPath.first];
    for (var i = 1; i < gridPath.length; i++) {
      final from = expandedGridPath.last;
      final to = gridPath[i];
      // 添加从 from 到 to 的所有中间格子点
      final steps = GridConstants.generateGridPath(from, to);
      expandedGridPath.addAll(steps);
    }

    // 3. 将逻辑网格路径转换回屏幕坐标
    final expandedScreenPath =
        expandedGridPath.map(GridConstants.gridToScreen).toList();

    return expandedScreenPath;
  }

  Future<void> _loadSprite() async {
    final data = await rootBundle.load(NpcWalker.spriteAsset);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    setState(() {
      _spriteSheet = frame.image;
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    if (_completed) {
      return;
    }
    if (_lastTick == Duration.zero) {
      _lastTick = elapsed;
      return;
    }
    final double dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;

    _advancePosition(dt);
    _advanceFrame(dt);
  }

  void _advancePosition(double dt) {
    if (_targetIndex >= _path.length) {
      if (mounted) {
        setState(() {
          _completed = true;
          _frame = 0;
        });
      }
      _ticker.stop();
      // 触发路径完成回调
      widget.onPathCompleted?.call();
      return;
    }

    final target = _path[_targetIndex];
    final delta = target - _position;
    final distance = delta.distance;
    if (distance < 0.1) {
      _position = target;
      _targetIndex += 1;
      return;
    }

    final move = widget.speed * dt;
    if (move >= distance) {
      _position = target;
      _targetIndex += 1;
    } else {
      final directionVector = delta / distance;
      _position += directionVector * move;
    }

    _direction = _directionFromVector(delta);
    if (mounted) {
      setState(() {});
    }
  }

  void _advanceFrame(double dt) {
    if (_completed) {
      return;
    }
    _frameTimer += dt;
    if (_frameTimer >= _frameInterval) {
      _frameTimer -= _frameInterval;
      if (mounted) {
        setState(() {
          _frame = (_frame + 1) % _columns;
        });
      }
    }
  }

  /// 从屏幕移动向量判断 NPC 朝向(斜四方向,适配 2.5D 等距视角)
  ///
  /// 在等距视角中,屏幕移动方向直接对应斜向:
  /// - 向右下移动(+dx, +dy) → SE (东南/右下) ↘
  /// - 向左下移动(-dx, +dy) → SW (西南/左下) ↙
  /// - 向右上移动(+dx, -dy) → NE (东北/右上) ↗
  /// - 向左上移动(-dx, -dy) → NW (西北/左上) ↖
  _NpcDirection _directionFromVector(Offset screenDelta) {
    if (screenDelta.distanceSquared == 0) {
      return _direction;
    }

    // 根据屏幕移动向量的 dx 和 dy 符号判断斜向
    if (screenDelta.dx >= 0 && screenDelta.dy >= 0) {
      return _NpcDirection.southEast; // 右下 ↘
    } else if (screenDelta.dx < 0 && screenDelta.dy >= 0) {
      return _NpcDirection.southWest; // 左下 ↙
    } else if (screenDelta.dx >= 0 && screenDelta.dy < 0) {
      return _NpcDirection.northEast; // 右上 ↗
    } else {
      return _NpcDirection.northWest; // 左上 ↖
    }
  }

  @override
  Widget build(BuildContext context) {
    final ui.Image? sheet = _spriteSheet;
    if (sheet == null) {
      return const SizedBox.shrink();
    }

    final scenePoint = widget.transform.toScene(_position);
    final scaledSize = Size(
      _frameWidth * widget.transform.scale * widget.scaleMultiplier,
      _frameHeight * widget.transform.scale * widget.scaleMultiplier,
    );

    return Positioned(
      left: scenePoint.dx - scaledSize.width / 2,
      top: scenePoint.dy - scaledSize.height + (widget.footOffsetY * widget.transform.scale),
      width: scaledSize.width,
      height: scaledSize.height,
      child: CustomPaint(
        painter: _SpritePainter(
          image: sheet,
          column: _frame,
          row: _direction.index,
          frameWidth: _frameWidth,
          frameHeight: _frameHeight,
        ),
        size: scaledSize,
      ),
    );
  }
}

class _SpritePainter extends CustomPainter {
  _SpritePainter({
    required this.image,
    required this.column,
    required this.row,
    required this.frameWidth,
    required this.frameHeight,
  });

  final ui.Image image;
  final int column;
  final int row;
  final double frameWidth;
  final double frameHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final src = Rect.fromLTWH(
      column * frameWidth,
      row * frameHeight,
      frameWidth,
      frameHeight,
    );
    final dst = Rect.fromLTWH(0, 0, size.width, size.height);
    final paint = Paint();
    canvas.drawImageRect(image, src, dst, paint);
  }

  @override
  bool shouldRepaint(covariant _SpritePainter oldDelegate) {
    return oldDelegate.column != column ||
        oldDelegate.row != row ||
        oldDelegate.image != image ||
        oldDelegate.frameWidth != frameWidth ||
        oldDelegate.frameHeight != frameHeight;
  }
}
