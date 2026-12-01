import 'package:get_it/get_it.dart';
import 'package:memory_las/features/memory_game/data/datasources/emoji_local_data_source.dart';
import 'package:memory_las/features/memory_game/data/repositories/emoji_repository_impl.dart';
import 'package:memory_las/features/memory_game/domain/repositories/emoji_repository.dart';
import 'package:memory_las/features/memory_game/domain/usecases/flip_card.dart';
import 'package:memory_las/features/memory_game/domain/usecases/hide_mismatched_cards.dart';
import 'package:memory_las/features/memory_game/domain/usecases/start_game.dart';
import 'package:memory_las/features/memory_game/presentation/viewmodels/memory_game_view_model.dart';

/// Cada feature expõe **um** módulo que sabe registrar suas dependências.
/// O `app/` só chama este módulo, sem conhecer os detalhes internos.
void registerMemoryGameDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<EmojiLocalDataSource>(
      () => const EmojiLocalDataSourceImpl(),
    )
    ..registerLazySingleton<EmojiRepository>(() => EmojiRepositoryImpl(getIt()))
    ..registerLazySingleton(() => StartGame(getIt()))
    ..registerLazySingleton(() => const FlipCard())
    ..registerLazySingleton(() => const HideMismatchedCards())
    // Factory: cada tela recebe um ViewModel NOVO (estado não é compartilhado).
    ..registerFactory(
      () => MemoryGameViewModel(
        startGame: getIt(),
        flipCard: getIt(),
        hideMismatchedCards: getIt(),
      ),
    );
}
