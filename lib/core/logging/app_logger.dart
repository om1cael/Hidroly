import 'package:logger/logger.dart';

final appLogger = Logger(
  filter: ProductionFilter(),
  output: ConsoleOutput(),
  level: Level.error,
);
