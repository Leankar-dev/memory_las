import 'package:equatable/equatable.dart';
import 'package:memory_las/core/error/failure.dart';
import 'package:memory_las/features/memory_game/domain/entities/game_board.dart';

/// Estado **imutável** exposto à View. `sealed` → `switch` exaustivo na UI.
sealed class MemoryGameState extends Equatable {
  const MemoryGameState();

  @override
  List<Object?> get props => [];
}

final class MemoryGameLoading extends MemoryGameState {
  const MemoryGameLoading();
}

final class MemoryGamePlaying extends MemoryGameState {
  const MemoryGamePlaying(this.board);

  final GameBoard board;

  @override
  List<Object?> get props => [board];
}

final class MemoryGameFailure extends MemoryGameState {
  const MemoryGameFailure(this.failure);

  /// A View traduz a [Failure] em texto localizado; o ViewModel não conhece idioma.
  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
