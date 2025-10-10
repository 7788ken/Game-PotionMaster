import 'package:flutter/widgets.dart';

/// 记录背景在屏幕中的缩放与偏移，用于把设计稿坐标映射到实际像素。
class SceneTransform {
  const SceneTransform({required this.scale, required this.offset});

  final double scale;
  final Offset offset;

  /// 将基于设计稿（1536×2732）坐标转换为屏幕坐标。
  Offset toScene(Offset designPoint) {
    return Offset(
      designPoint.dx * scale + offset.dx,
      designPoint.dy * scale + offset.dy,
    );
  }

  /// 将屏幕坐标转换回设计稿坐标，避免调试时瞎猜。
  Offset toDesign(Offset scenePoint) {
    return Offset(
      (scenePoint.dx - offset.dx) / scale,
      (scenePoint.dy - offset.dy) / scale,
    );
  }
}
