import 'package:isar/isar.dart';
import '../models/inventory.dart';

class InventoryRepository {
  InventoryRepository(this._isar);

  final Isar _isar;

  Future<Inventory> getOrCreate() async {
    final existing = await _isar.inventorys.get(1);
    if (existing != null) {
      return existing;
    }
    final inventory = Inventory()..foodCount = 0;
    await _isar.writeTxn(() => _isar.inventorys.put(inventory));
    return inventory;
  }

  Future<Inventory?> get() => _isar.inventorys.get(1);
}
