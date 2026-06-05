import 'package:hive_flutter/hive_flutter.dart';
import 'api_service.dart';

class SyncService {
  static const _queueBox = 'sync_queue';

  final ApiService _api;
  Box? _box;

  SyncService(this._api);

  Future<void> init() async {
    _box = await Hive.openBox(_queueBox);
  }

  Future<void> enqueue(String type, Map<String, dynamic> payload) async {
    final key = '${DateTime.now().millisecondsSinceEpoch}_$type';
    await _box?.put(key, {'type': type, 'payload': payload, 'synced': false});
  }

  Future<int> flush() async {
    if (_box == null) return 0;
    final pending = <Map<String, dynamic>>[];
    final keysToRemove = <dynamic>[];
    for (final key in _box!.keys) {
      final item = Map<String, dynamic>.from(_box!.get(key));
      if (item['synced'] != true) {
        pending.add({'type': item['type'], ...Map<String, dynamic>.from(item['payload'] ?? {})});
        keysToRemove.add(key);
      }
    }
    if (pending.isEmpty) return 0;
    final ok = await _api.syncPush(pending);
    if (ok) {
      for (final k in keysToRemove) {
        await _box!.delete(k);
      }
    }
    return ok ? pending.length : 0;
  }

  int get pendingCount {
    if (_box == null) return 0;
    return _box!.keys.length;
  }
}
