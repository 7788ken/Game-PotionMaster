/// 将现有的 NPC 路径对齐到格子网格
///
/// 运行方式: dart scripts/snap_paths_to_grid.dart
import 'dart:convert';
import 'dart:io';

const gridSize = 32.0;

double snapToGrid(double value) {
  return (value / gridSize).round() * gridSize;
}

void main() {
  final file = File('assets/config/npc_paths.json');

  if (!file.existsSync()) {
    print('错误: 找不到文件 assets/config/npc_paths.json');
    exit(1);
  }

  final content = file.readAsStringSync();
  final data = jsonDecode(content) as Map<String, dynamic>;

  print('正在对齐路径到 ${gridSize}px 格子网格...\n');

  final snappedData = <String, dynamic>{};

  for (final entry in data.entries) {
    final pathName = entry.key;
    final path = entry.value as List<dynamic>;

    final snappedPath = path.map((point) {
      final p = point as List<dynamic>;
      final x = snapToGrid((p[0] as num).toDouble());
      final y = snapToGrid((p[1] as num).toDouble());
      return [x.toInt(), y.toInt()];
    }).toList();

    snappedData[pathName] = snappedPath;

    print('$pathName: ${path.length} 个点已对齐');
  }

  // 写入格式化的 JSON
  final encoder = JsonEncoder.withIndent('  ');
  final formatted = encoder.convert(snappedData);

  file.writeAsStringSync(formatted + '\n');

  print('\n✓ 路径已对齐并保存到 ${file.path}');
}
