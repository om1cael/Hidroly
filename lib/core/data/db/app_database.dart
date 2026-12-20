import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:hidroly/core/logging/app_logger.dart';
import 'package:hidroly/features/hydration/data/tables/cups_table.dart';
import 'package:hidroly/features/hydration/data/tables/history_items_table.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'tables/day_table.dart';

part 'app_database.g.dart';

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
}

@DriftDatabase(tables: [DayTable, CupsTable, HistoryItemsTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      try {
        if (from < 2) {
          await migrator.addColumn(cupsTable, cupsTable.usageCount);
        }
      } catch (error, stackTrace) {
        appLogger.e(
          'Database migration to schema $to failed (${error.runtimeType})',
          stackTrace: stackTrace,
        );
        rethrow;
      }
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'hidroly_data');
  }
}
