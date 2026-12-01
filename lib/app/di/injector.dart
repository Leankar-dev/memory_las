import 'package:get_it/get_it.dart';
import 'package:memory_las/features/memory_game/di/memory_game_module.dart';

final GetIt getIt = GetIt.instance;

/// Composition root. Chame **uma vez** antes de `runApp`.
void configureDependencies() {
  registerMemoryGameDependencies(getIt);
}
