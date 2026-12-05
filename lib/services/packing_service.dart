import '../database/packing_item_dao.dart';
import '../database/packing_list_dao.dart';
import '../models/packing_category.dart';
import '../models/packing_item.dart';
import '../models/packing_list.dart';
import '../models/packing_progress.dart';

/// Business logic for managing per-trip packing lists, items, and progress.
class PackingService {
  const PackingService({
    required this.listDao,
    required this.itemDao,
  });

  final PackingListDao listDao;
  final PackingItemDao itemDao;

  /// Returns all packing lists for [tripId].
  Future<List<PackingList>> getListsForTrip(int tripId) =>
      listDao.getForTrip(tripId);

  /// Creates a new named packing list for [tripId].
  Future<PackingList> createList(
    int tripId,
    String name, {
    DateTime? now,
  }) async {
    final ts = now ?? DateTime.now();
    final candidate = PackingList(
      tripId: tripId,
      name: name,
      createdAt: ts,
      updatedAt: ts,
    );
    final error = candidate.validate();
    if (error != null) throw ArgumentError(error);
    return listDao.insert(candidate);
  }

  /// Renames an existing packing [list].
  Future<PackingList> renameList(
    PackingList list,
    String newName, {
    DateTime? now,
  }) async {
    if (list.id == null) {
      throw ArgumentError('Cannot rename a packing list without an id.');
    }
    final updated = list.copyWith(
      name: newName,
      updatedAt: now ?? DateTime.now(),
    );
    final error = updated.validate();
    if (error != null) throw ArgumentError(error);
    await listDao.update(updated);
    return updated;
  }

  /// Deletes the packing list with [listId] and all its items.
  Future<void> deleteList(int listId) => listDao.delete(listId);

  /// Queries items inside [listId] with optional filters.
  Future<List<PackingItem>> getItemsForList(
    int listId, {
    PackingCategory? category,
    bool? isPacked,
    String query = '',
  }) {
    return itemDao.getForList(
      listId,
      category: category,
      isPacked: isPacked,
      query: query,
    );
  }

  /// Queries all items across [tripId] matching [query].
  Future<List<PackingItem>> getItemsForTrip(
    int tripId, {
    String query = '',
  }) {
    return itemDao.getForTrip(tripId, query: query);
  }

  /// Validates and inserts a new packing [item].
  Future<PackingItem> addItem(PackingItem item, {DateTime? now}) async {
    final error = item.validate();
    if (error != null) throw ArgumentError(error);
    final ts = now ?? DateTime.now();
    return itemDao.insert(item.copyWith(createdAt: ts, updatedAt: ts));
  }

  /// Validates and updates an existing packing [item].
  Future<PackingItem> updateItem(PackingItem item, {DateTime? now}) async {
    if (item.id == null) {
      throw ArgumentError('Cannot update a packing item without an id.');
    }
    final error = item.validate();
    if (error != null) throw ArgumentError(error);
    final updated = item.copyWith(updatedAt: now ?? DateTime.now());
    await itemDao.update(updated);
    return updated;
  }

  /// Deletes the packing item with [itemId].
  Future<void> deleteItem(int itemId) => itemDao.delete(itemId);

  /// Toggles the packed status of [item] and returns the updated model.
  Future<PackingItem> toggleItemPacked(PackingItem item, {DateTime? now}) async {
    if (item.id == null) {
      throw ArgumentError('Cannot toggle an item without an id.');
    }
    final ts = now ?? DateTime.now();
    final nextPacked = !item.isPacked;
    await itemDao.setPacked(item.id!, nextPacked, updatedAt: ts);
    return item.copyWith(isPacked: nextPacked, updatedAt: ts);
  }

  /// Computes live progress for [listId].
  Future<PackingProgress> getListProgress(int listId) =>
      itemDao.getListProgress(listId);

  /// Computes live progress across [tripId].
  Future<PackingProgress> getTripProgress(int tripId) =>
      itemDao.getTripProgress(tripId);

  /// Computes live progress grouped by trip id.
  Future<Map<int, PackingProgress>> getAllTripProgressMap() =>
      itemDao.getAllTripProgressMap();
}
