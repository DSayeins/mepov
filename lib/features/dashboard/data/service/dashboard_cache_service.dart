import 'dart:convert';
import 'dart:io';

import 'package:mepov/cores/models/dashboard_data.dart';
import 'package:path_provider/path_provider.dart';

class DashboardCacheService {
  static const _fileName = 'dashboard_cache.json';

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  Future<void> save(DashboardData data) async {
    final file = await _file();
    final payload = jsonEncode({
      'cached_at': DateTime.now().toIso8601String(),
      'data': data.toMap(),
    });
    await file.writeAsString(payload);
  }

  Future<(DashboardData, DateTime)?> load() async {
    try {
      final file = await _file();
      if (!file.existsSync()) return null;
      final raw = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      final cachedAt = DateTime.parse(raw['cached_at'] as String);
      final data = DashboardData.fromMap(raw['data'] as Map<String, dynamic>);
      return (data, cachedAt);
    } catch (_) {
      return null;
    }
  }
}
