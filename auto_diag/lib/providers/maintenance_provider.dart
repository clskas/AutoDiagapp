import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/maintenance_task.dart';

class MaintenanceProvider extends ChangeNotifier {
  static const _boxName = 'maintenance';

  List<MaintenanceTask> _tasks = [];
  bool _initialized = false;

  List<MaintenanceTask> get tasks => _tasks;
  bool get initialized => _initialized;

  List<MaintenanceTask> get urgentTasks =>
    _tasks.where((t) => t.getStatus(_currentMileage) == 'overdue' || t.getStatus(_currentMileage) == 'urgent').toList();

  List<MaintenanceTask> get upcomingTasks =>
    _tasks.where((t) => t.getStatus(_currentMileage) == 'soon').toList();

  int get urgentCount => urgentTasks.length;

  int _currentMileage = 0;

  Future<void> init(int currentMileage) async {
    _currentMileage = currentMileage;
    final box = await Hive.openBox(_boxName);
    final data = box.get('tasks');
    if (data != null) {
      _tasks = (data as List).map((e) => MaintenanceTask.fromJson(Map<String, dynamic>.from(e))).toList();
    } else {
      _tasks = MaintenanceTask.defaults(currentMileage);
      await _save();
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> markDone(String taskId, int atMileage) async {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    _tasks[idx] = _tasks[idx].copyWith(lastDoneKm: atMileage);
    await _save();
    notifyListeners();
  }

  Future<void> resetToDefaults(int mileage) async {
    _tasks = MaintenanceTask.defaults(mileage);
    await _save();
    notifyListeners();
  }

  Future<void> updateMileage(int newMileage) async {
    _currentMileage = newMileage;
    notifyListeners();
  }

  Future<void> _save() async {
    final box = await Hive.openBox(_boxName);
    await box.put('tasks', _tasks.map((t) => t.toJson()).toList());
  }
}
