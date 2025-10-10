import 'dart:ui';

/// 全局 2.5D 等距视角格子系统配置
///
/// 定义 NPC 移动和路径录制的格子大小规则。
/// 使用等距投影(Isometric)坐标系统:
/// - 逻辑网格: 正方形网格,表示游戏世界的实际位置
/// - 屏幕坐标: 菱形网格,是逻辑网格经过等距投影后的显示位置
class GridConstants {
  /// 等距格子的屏幕宽度(像素)
  /// 菱形格子在屏幕上的水平跨度
  static const double tileWidth = 64.0;

  /// 等距格子的屏幕高度(像素)
  /// 菱形格子在屏幕上的垂直跨度(通常是 width 的一半)
  static const double tileHeight = 32.0;

  /// 将屏幕坐标转换为逻辑网格坐标(浮点)
  ///
  /// [screenPos] 屏幕上的像素坐标
  /// 返回逻辑网格中的浮点坐标
  static Offset screenToGrid(Offset screenPos) {
    final gridX = (screenPos.dx / tileWidth + screenPos.dy / tileHeight);
    final gridY = (screenPos.dy / tileHeight - screenPos.dx / tileWidth);
    return Offset(gridX, gridY);
  }

  /// 将逻辑网格坐标转换为屏幕坐标
  ///
  /// [gridPos] 逻辑网格中的坐标(可以是整数或浮点)
  /// 返回屏幕上的像素坐标
  static Offset gridToScreen(Offset gridPos) {
    final screenX = (gridPos.dx - gridPos.dy) * tileWidth / 2;
    final screenY = (gridPos.dx + gridPos.dy) * tileHeight / 2;
    return Offset(screenX, screenY);
  }

  /// 将屏幕坐标对齐到最近的逻辑网格点,然后转回屏幕坐标
  ///
  /// [screenPos] 屏幕上的像素坐标
  /// 返回对齐到网格后的屏幕坐标
  static Offset snapToGrid(Offset screenPos) {
    // 转换到逻辑网格
    final gridPos = screenToGrid(screenPos);

    // 对齐到整数网格点
    final snappedGrid = Offset(
      gridPos.dx.roundToDouble(),
      gridPos.dy.roundToDouble(),
    );

    // 转回屏幕坐标
    return gridToScreen(snappedGrid);
  }

  /// 将逻辑网格坐标对齐到整数网格点
  ///
  /// [gridPos] 逻辑网格中的浮点坐标
  /// 返回对齐后的整数网格坐标
  static Offset snapGridToInt(Offset gridPos) {
    return Offset(
      gridPos.dx.roundToDouble(),
      gridPos.dy.roundToDouble(),
    );
  }

  /// 计算两个逻辑网格坐标之间的曼哈顿距离(格子数)
  ///
  /// [a] 网格坐标 A
  /// [b] 网格坐标 B
  /// 返回格子距离
  static int gridDistance(Offset a, Offset b) {
    final dx = (a.dx - b.dx).abs();
    final dy = (a.dy - b.dy).abs();
    return (dx + dy).round();
  }

  /// 在两个逻辑网格点之间生成直线路径(逐格移动)
  ///
  /// [from] 起始网格坐标
  /// [to] 目标网格坐标
  /// 返回包含所有中间网格点的列表(不包含起点,包含终点)
  static List<Offset> generateGridPath(Offset from, Offset to) {
    final path = <Offset>[];
    var current = from;

    final dx = (to.dx - from.dx).round();
    final dy = (to.dy - from.dy).round();

    // 先沿 X 轴移动
    final stepX = dx == 0 ? 0 : (dx > 0 ? 1 : -1);
    for (var i = 0; i < dx.abs(); i++) {
      current = Offset(current.dx + stepX, current.dy);
      path.add(current);
    }

    // 再沿 Y 轴移动
    final stepY = dy == 0 ? 0 : (dy > 0 ? 1 : -1);
    for (var i = 0; i < dy.abs(); i++) {
      current = Offset(current.dx, current.dy + stepY);
      path.add(current);
    }

    return path;
  }
}
