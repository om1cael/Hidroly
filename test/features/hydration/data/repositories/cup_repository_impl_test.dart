import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:hidroly/core/data/db/app_database.dart';
import 'package:hidroly/features/hydration/data/repositories/cup_repository_impl.dart';
import 'package:hidroly/features/hydration/domain/entities/cup.dart';
import 'package:riverpod/riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    final appDatabase = AppDatabase(NativeDatabase.memory());

    container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWith((ref) {
          ref.onDispose(appDatabase.close);
          return appDatabase;
        }),
      ],
    );
  });

  tearDown(() => container.dispose());

  group('Cup Repository Tests', () {
    test('Should read the two most-used cups in deterministic order', () async {
      final cupRepository = container.read(cupRepositoryProvider);
      final firstCupId = await cupRepository.save(200);
      final secondCupId = await cupRepository.save(300);
      final thirdCupId = await cupRepository.save(400);
      final database = container.read(appDatabaseProvider);

      await (database.update(database.cupsTable)
            ..where((cup) => cup.id.equals(secondCupId)))
          .write(CupsTableCompanion.custom(usageCount: const Constant(3)));
      await (database.update(database.cupsTable)
            ..where((cup) => cup.id.equals(thirdCupId)))
          .write(CupsTableCompanion.custom(usageCount: const Constant(3)));

      final mostUsed = await cupRepository.readMostUsed();

      expect(mostUsed.map((cup) => cup.id), [secondCupId, thirdCupId]);
      expect(mostUsed.first.id, isNot(firstCupId));
    });

    test('Should delete if id is valid', () async {
      final id = await container.read(cupRepositoryProvider).save(300);

      List<Cup> cupList = await container.read(cupRepositoryProvider).readAll();

      expect(cupList, hasLength(1));

      await container.read(cupRepositoryProvider).delete(id);

      cupList = await container.read(cupRepositoryProvider).readAll();

      expect(cupList, hasLength(0));
    });
  });
}
