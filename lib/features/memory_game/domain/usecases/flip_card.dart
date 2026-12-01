import 'package:equatable/equatable.dart';
import 'package:memory_las/core/usecase/usecase.dart';
import 'package:memory_las/features/memory_game/domain/entities/game_board.dart';

final class FlipCardParams extends Equatable {
  const FlipCardParams({required this.board, required this.index});

  final GameBoard board;
  final int index;

  @override
  List<Object> get props => [board, index];
}

final class FlipCard implements UseCase<GameBoard, FlipCardParams> {
  const FlipCard();

  @override
  GameBoard call(FlipCardParams params) => params.board.flip(params.index);
}
