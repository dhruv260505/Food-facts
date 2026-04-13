import 'package:hive/hive.dart';


part 'history_item.g.dart';

@HiveType(typeId: 0)
class HistoryItem extends HiveObject {
  @HiveField(0)
  final String barcode;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String imageUrl;

  @HiveField(3)
  final DateTime scannedAt;

  HistoryItem({
    required this.barcode,
    required this.name,
    required this.imageUrl,
    required this.scannedAt,
  });
}