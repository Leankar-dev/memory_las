import 'package:memory_las/core/usecase/usecase.dart';
import 'package:memory_las/features/memory_game/domain/entities/game_board.dart';

final class HideMismatchedCards implements UseCase<GameBoard, GameBoard> {
  const HideMismatchedCards();

  @override
  GameBoard call(GameBoard board) => board.hideMismatched();
}
