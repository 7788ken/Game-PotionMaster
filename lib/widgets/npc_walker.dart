import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../models/scene_transform.dart';

enum _NpcDirection { down, left, right, up }

class NpcWalker extends StatefulWidget {
  const NpcWalker({
    super.key,
    required this.transform,
    required this.path,
    this.speed = 220,
    this.scaleMultiplier = 4.0,
  });

    /// 场景缩放与偏移参数。
  final SceneTransform transform;

  /// 路径点，基于设计分辨率（1536×2732）。
  final List<Offset> path;

  /// 移动速度（设计坐标像素/秒）。
  final double speed;

  /// 精灵渲染缩放倍数，别tm又说显得小。
  final double scaleMultiplier;

  static const spriteAsset = 'assets/characters/npc/npc-01.png';

  @override
  State<NpcWalker> createState() => _NpcWalkerState();
}

class _NpcWalkerState extends State<NpcWalker> with SingleTickerProviderStateMixin {
  static const int _columns = 4;
  static const int _rows = 4;
  static const double _frameWidth = 32;
  static const double _frameHeight = 48;
  static const double _frameInterval = 0.16;

  late final Ticker _ticker;
  late final List<Offset> _path;
  late Offset _position;
  late int _targetIndex;
  double _frameTimer = 0;
  int _frame = 0;
  _NpcDirection _direction = _NpcDirection.down;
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

  List<Offset> _expandPath(List<Offset> path) {
    if (path.length < 2) {
      return path;
    }
    final expanded = <Offset>[path.first];
    for (var i = 1; i < path.length; i++) {
      final current = expanded.last;
      final target = path[i];
      if (current.dy != target.dy) {
        expanded.add(Offset(current.dx, target.dy));
      }
      final lastAfterVertical = expanded.last;
      if (lastAfterVertical.dx != target.dx) {
        expanded.add(Offset(target.dx, lastAfterVertical.dy));
      }
      if (expanded.last != target) {
        expanded.add(target);
      }
    }
    return expanded;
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

  _NpcDirection _directionFromVector(Offset delta) {
    if (delta.distanceSquared == 0) {
      return _direction;
    }
    final absX = delta.dx.abs();
    final absY = delta.dy.abs();
    if (absX > absY) {
      return delta.dx > 0 ? _NpcDirection.right : _NpcDirection.left;
    }
    return delta.dy > 0 ? _NpcDirection.down : _NpcDirection.up;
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
      top: scenePoint.dy - scaledSize.height,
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
