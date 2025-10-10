import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/npc_path.dart';

/// 游戏配置加载服务
class ConfigService {
  static const String _npcsAsset = 'assets/config/npcs.json';

  /// 缓存的 NPC 配置数据
  static Map<String, NpcPath>? _cachedNpcConfigs;

  /// 从 npcs.json 加载 NPC 配置(包含路径和动画参数)
  static Future<Map<String, NpcPath>> loadNpcConfigs() async {
    // 如果已缓存,直接返回
    if (_cachedNpcConfigs != null) {
      return _cachedNpcConfigs!;
    }

    try {
      final jsonString = await rootBundle.loadString(_npcsAsset);
      final jsonData = json.decode(jsonString) as Map<String, dynamic>;

      final customerTypes = jsonData['customerTypes'] as Map<String, dynamic>?;
      if (customerTypes == null) {
        throw FormatException('Missing customerTypes in $_npcsAsset');
      }

      final configs = <String, NpcPath>{};
      customerTypes.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          // 只加载有路径配置的 NPC
          if (value.containsKey('paths')) {
            try {
              configs[key] = NpcPath.fromNpcConfig(key, value);
            } catch (e) {
              // 跳过无效配置,继续加载其他 NPC
              debugPrint('Warning: Failed to load NPC config for $key: $e');
            }
          }
        }
      });

      _cachedNpcConfigs = configs;
      return configs;
    } catch (e) {
      throw Exception('Failed to load NPC configs from $_npcsAsset: $e');
    }
  }

  /// 获取指定名称的 NPC 配置
  static Future<NpcPath?> getNpcPath(String name) async {
    final configs = await loadNpcConfigs();
    return configs[name];
  }

  /// 清除缓存(用于热重载或配置更新)
  static void clearCache() {
    _cachedNpcConfigs = null;
  }
}
