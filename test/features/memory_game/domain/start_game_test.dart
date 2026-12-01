import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:memory_las/core/error/failure.dart';
import 'package:memory_las/core/result/result.dart';
import 'package:memory_las/core/usecase/usecase.dart';
import 'package:memory_las/features/memory_game/domain/entities/game_board.dart';
import 'package:memory_las/features/memory_game/domain/repositories/emoji_repository.dart';
import 'package:memory_las/features/memory_game/domain/usecases/start_game.dart';

class _FakeEmojiRepository implements EmojiRepository {
  _FakeEmojiRepository(this.result);

  final Result<List<String>> result;

  @override
  Future<Result<List<String>>> getEmojis() async => result;
}

void main() {
  test('monta um baralho com cada emoji duas vezes, todas viradas para baixo',
      () async {
    final useCase = StartGame(
      _FakeEmojiRepository(const Ok(['A', 'B', 'C'])),
      random: Random(1),
    );

    final board = (await useCase(const NoParams()) as Ok<GameBoard>).value;

    expect(board.cards, hasLength(6));
    expect(board.cards.map((c) => c.id).toSet(), hasLength(6));
    expect(board.cards.where((c) => c.emoji == 'A'), hasLength(2));
    expect(board.cards.every((c) => !c.isFaceUp), isTrue);
    expect(board.moves, 0);
  });

  test('mesma seed produz o mesmo embaralhamento', () async {
    Future<GameBoard> build() async {
      final useCase = StartGame(
        _FakeEmojiRepository(const Ok(['A', 'B', 'C', 'D'])),
        random: Random(7),
      );
      return (await useCase(const NoParams()) as Ok<GameBoard>).value;
    }

    expect(await build(), await build());
  });

  test('propaga a falha do repositório', () async {
    final useCase = StartGame(
      _FakeEmojiRepository(const Err(StorageFailure())),
    );

    final result = await useCase(const NoParams());

    expect((result as Err<GameBoard>).failure, isA<StorageFailure>());
  });
}
