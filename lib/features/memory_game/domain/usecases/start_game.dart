import 'dart:math';

import 'package:memory_las/core/result/result.dart';
import 'package:memory_las/core/usecase/usecase.dart';
import 'package:memory_las/features/memory_game/domain/entities/game_board.dart';
import 'package:memory_las/features/memory_game/domain/entities/memory_card.dart';
import 'package:memory_las/features/memory_game/domain/repositories/emoji_repository.dart';

/// Monta e embaralha um novo tabuleiro.
final class StartGame implements UseCase<Future<Result<GameBoard>>, NoParams> {
  /// [random] é injetável: em teste, passe `Random(seed)` para determinismo.
  StartGame(this._repository, {Random? random}) : _random = random ?? Random();

  final EmojiRepository _repository;
  final Random _random;

  @override
  Future<Result<GameBoard>> call(NoParams params) async {
    final result = await _repository.getEmojis();
    return result.map((emojis) {
      final deck = [...emojis, ...emojis]..shuffle(_random);
      return GameBoard(
        cards: [
          for (final (index, emoji) in deck.indexed)
            MemoryCard(id: index, emoji: emoji),
        ],
      );
    });
  }
}
