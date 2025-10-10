import 'package:flutter/material.dart';

/// NPC 动画配置
class NpcAnimationConfig {
  /// 移动速度(设计坐标像素/秒)
  final double speed;

  /// 精灵渲染缩放倍数
  final double scaleMultiplier;

  /// 脚部垂直偏移量(正值向下,负值向上)
  final double footOffsetY;

  const NpcAnimationConfig({
    this.speed = 180.0,
    this.scaleMultiplier = 4.0,
    this.footOffsetY = 36.0,
  });

  factory NpcAnimationConfig.fromJson(Map<String, dynamic> json) {
    return NpcAnimationConfig(
      speed: (json['speed'] as num?)?.toDouble() ?? 180.0,
      scaleMultiplier: (json['scaleMultiplier'] as num?)?.toDouble() ?? 4.0,
      footOffsetY: (json['footOffsetY'] as num?)?.toDouble() ?? 36.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'speed': speed,
      'scaleMultiplier': scaleMultiplier,
      'footOffsetY': footOffsetY,
    };
  }
}

/// NPC 路径数据模型
class NpcPath {
  /// 路径名称/类型(如: wizard_customer)
  final String name;

  /// 进场路径点列表(基于设计分辨率 1536×2732)
  final List<Offset> enterPath;

  /// 离场路径点列表(基于设计分辨率 1536×2732)
  final List<Offset> exitPath;

  /// 动画配置
  final NpcAnimationConfig animation;

  const NpcPath({
    required this.name,
    required this.enterPath,
    required this.exitPath,
    this.animation = const NpcAnimationConfig(),
  });

  /// 从路径点数组创建 Offset 列表
  static List<Offset> _parsePathPoints(List<dynamic> json) {
    return json.map((point) {
      if (point is List && point.length >= 2) {
        return Offset(
          (point[0] as num).toDouble(),
          (point[1] as num).toDouble(),
        );
      }
      throw FormatException('Invalid point format: $point');
    }).toList();
  }

  /// 从 NPC 配置 JSON 创建 NpcPath 对象
  factory NpcPath.fromNpcConfig(String name, Map<String, dynamic> json) {
    final paths = json['paths'] as Map<String, dynamic>?;
    final animationJson = json['animation'] as Map<String, dynamic>?;

    if (paths == null) {
      throw FormatException('Missing paths in NPC config for: $name');
    }

    final enterPathData = paths['enter'] as List<dynamic>?;
    final exitPathData = paths['exit'] as List<dynamic>?;

    if (enterPathData == null || exitPathData == null) {
      throw FormatException('Missing enter or exit path for: $name');
    }

    return NpcPath(
      name: name,
      enterPath: _parsePathPoints(enterPathData),
      exitPath: _parsePathPoints(exitPathData),
      animation: animationJson != null
          ? NpcAnimationConfig.fromJson(animationJson)
          : const NpcAnimationConfig(),
    );
  }

  /// 从旧格式路径 JSON 创建 NpcPath 对象(兼容性保留)
  factory NpcPath.fromJson(String name, List<dynamic> json) {
    final points = _parsePathPoints(json);
    return NpcPath(
      name: name,
      enterPath: points,
      exitPath: points,
    );
  }

  /// 转换为 JSON 数据
  Map<String, dynamic> toJson() {
    return {
      'paths': {
        'enter': enterPath.map((p) => [p.dx.toInt(), p.dy.toInt()]).toList(),
        'exit': exitPath.map((p) => [p.dx.toInt(), p.dy.toInt()]).toList(),
      },
      'animation': animation.toJson(),
    };
  }
}
