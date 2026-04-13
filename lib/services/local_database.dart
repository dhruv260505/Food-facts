import 'package:hive_flutter/hive_flutter.dart';
import '../models/history_item.dart';

class LocalDatabase {
  static const String _boxName = 'scan_history';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(HistoryItemAdapter());
    await Hive.openBox<HistoryItem>(_boxName);
  }

  static Future<void> saveProduct(HistoryItem item) async {
    final box = Hive.box<HistoryItem>(_boxName);
    await box.put(item.barcode, item);
  }

  static Future<void> deleteProduct(String barcode) async {
    final box = Hive.box<HistoryItem>(_boxName);
    await box.delete(barcode);
  }

  static Future<void> clearHistory() async {
    final box = Hive.box<HistoryItem>(_boxName);
    await box.clear();
  }

  static List<HistoryItem> getAllItems() {
    final box = Hive.box<HistoryItem>(_boxName);
    return box.values.toList();
  }
}