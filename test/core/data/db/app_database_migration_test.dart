import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidroly/core/data/db/app_database.dart';

void main() {
  test('upgrades version 1 cups without losing existing data', () async {
    final database = AppDatabase(
      NativeDatabase.memory(
        setup: (db) {
          db.execute('''
            CREATE TABLE day_table (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              daily_goal INTEGER NOT NULL,
              current_amount INTEGER NOT NULL DEFAULT 0,
              created_at INTEGER NOT NULL UNIQUE
            )
          ''');
          db.execute('''
            CREATE TABLE cups_table (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              amount INTEGER NOT NULL,
              created_at INTEGER NOT NULL DEFAULT CURRENT_TIMESTAMP
            )
          ''');
          db.execute('''
            CREATE TABLE history_items_table (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              day INTEGER NOT NULL REFERENCES day_table(id)
                ON UPDATE CASCADE ON DELETE CASCADE,
              amount INTEGER NOT NULL,
              created_at INTEGER NOT NULL DEFAULT CURRENT_TIMESTAMP
            )
          ''');
          db.execute(
            'INSERT INTO cups_table (id, amount, created_at) '
            'VALUES (12, 450, 1767225600000)',
          );
          db.execute('PRAGMA user_version = 1');
        },
      ),
    );
    addTearDown(database.close);

    // Drift applies the configured migration when the database is first queried.
    final migratedVersion = await database
        .customSelect('PRAGMA user_version')
        .getSingle();
    expect(migratedVersion.read<int>('user_version'), 2);

    final cups = await database.select(database.cupsTable).get();

    expect(cups, hasLength(1));
    expect(cups.single.id, 12);
    expect(cups.single.amount, 450);
    expect(cups.single.usageCount, 0);
  });
}
