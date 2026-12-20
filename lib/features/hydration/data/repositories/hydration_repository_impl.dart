import 'package:drift/drift.dart';
import 'package:hidroly/core/data/db/app_database.dart';
import 'package:hidroly/features/hydration/domain/repositories/hydration_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'hydration_repository_impl.g.dart';

@riverpod
HydrationRepository hydrationRepository(Ref ref) {
  final database = ref.watch(appDatabaseProvider);
  return HydrationRepositoryImpl(database);
}

class HydrationRepositoryImpl implements HydrationRepository {
  final AppDatabase _database;

  const HydrationRepositoryImpl(this._database);

  @override
  Future<int> addWater(int dayId, int waterAmount, {int? cupId}) async {
    return await _database.transaction(() async {
      final day = await (_database.select(
        _database.dayTable,
      )..where((day) => day.id.equals(dayId))).getSingle();

      final newCurrentAmount = day.currentAmount + waterAmount;

      final historyItemId = await _database
          .into(_database.historyItemsTable)
          .insert(
            HistoryItemsTableCompanion(
              day: Value(day.id),
              amount: Value(waterAmount),
            ),
          );

      await (_database.update(_database.dayTable)
            ..where((day) => day.id.equals(dayId)))
          .write(DayTableCompanion(currentAmount: Value(newCurrentAmount)));

      if (cupId != null) {
        await (_database.update(
          _database.cupsTable,
        )..where((cup) => cup.id.equals(cupId))).write(
          CupsTableCompanion.custom(
            usageCount: _database.cupsTable.usageCount + const Constant(1),
          ),
        );
      }

      return historyItemId;
    });
  }

  @override
  Future<void> removeWater(int dayId, int historyItemId, int amount) async {
    await _database.transaction(() async {
      final day = await (_database.select(
        _database.dayTable,
      )..where((day) => day.id.equals(dayId))).getSingle();

      final newCurrentAmount = day.currentAmount - amount;
      if (newCurrentAmount < 0) return;

      await (_database.update(_database.dayTable)
            ..where((day) => day.id.equals(dayId)))
          .write(DayTableCompanion(currentAmount: Value(newCurrentAmount)));

      await (_database.delete(
        _database.historyItemsTable,
      )..where((item) => item.id.equals(historyItemId))).go();
    });
  }

  @override
  Future<void> updateHistoryItem(
    int dayId,
    int historyItemId,
    int amountMl,
    DateTime createdAt,
  ) async {
    await _database.transaction(() async {
      final day = await (_database.select(
        _database.dayTable,
      )..where((day) => day.id.equals(dayId))).getSingle();
      final historyItem =
          await (_database.select(_database.historyItemsTable)..where(
                (item) =>
                    item.id.equals(historyItemId) & item.day.equals(dayId),
              ))
              .getSingle();
      final updatedDayAmount =
          day.currentAmount - historyItem.amount + amountMl;

      await (_database.update(_database.dayTable)
            ..where((day) => day.id.equals(dayId)))
          .write(DayTableCompanion(currentAmount: Value(updatedDayAmount)));

      await (_database.update(
        _database.historyItemsTable,
      )..where((item) => item.id.equals(historyItemId))).write(
        HistoryItemsTableCompanion(
          amount: Value(amountMl),
          createdAt: Value(createdAt),
        ),
      );
    });
  }
}
