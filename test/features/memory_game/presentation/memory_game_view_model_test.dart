import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:memory_las/core/result/result.dart';
import 'package:memory_las/features/memory_game/domain/entities/game_board.dart';
import 'package:memory_las/features/memory_game/domain/repositories/emoji_repository.dart';
import 'package:memory_las/features/memory_game/domain/usecases/flip_card.dart';
import 'package:memory_las/features/memory_game/domain/usecases/hide_mismatched_cards.dart';
import 'package:memory_las/features/memory_game/domain/usecases/start_game.dart';
import 'package:memory_las/features/memory_game/presentation/viewmodels/memory_game_event.dart';
import 'package:memory_las/features/memory_game/presentation/viewmodels/memory_game_state.dart';
import 'package:memory_las/features/memory_game/presentation/viewmodels/memory_game_view_model.dart';

class _FakeEmojiRepository implements EmojiRepository {
  @override
  Future<Result<List<String>>> getEmojis() async => const Ok(['A', 'B']);
}

void main() {
  late MemoryGameViewModel viewModel;

  GameBoard board() => (viewModel.state as MemoryGamePlaying).board;
  List<int> indexesOf(String emoji) => [
    for (final (i, card) in board().cards.indexed)
      if (card.emoji == emoji) i,
  ];

  setUp(() async {
    viewModel = MemoryGameViewModel(
      startGame: StartGame(_FakeEmojiRepository(), random: Random(42)),
      flipCard: const FlipCard(),
      hideMismatchedCards: const HideMismatchedCards(),
      mismatchDelay: const Duration(milliseconds: 1),
      victoryDelay: const Duration(milliseconds: 1),
    );
    await viewModel.start();
  });

  tearDown(() => viewModel.dispose());

  test('start() entrega 4 cartas viradas para baixo', () {
    expect(board().cards, hasLength(4));
    expect(board().cards.every((c) => !c.isFaceUp), isTrue);
  });

  test('par errado bloqueia toques e é desvirado após o delay', () async {
    viewModel
      ..onCardTapped(indexesOf('A').first)
      ..onCardTapped(indexesOf('B').first);

    expect(board().hasPendingMismatch, isTrue);

    viewModel.onCardTapped(indexesOf('A').last); // ignorado
    expect(board().revealedIndexes, hasLength(2));

    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(board().revealedIndexes, isEmpty);
  });

  test('emite GameWon ao combinar todos os pares', () async {
    final won = viewModel.events.first;

    indexesOf('A').forEach(viewModel.onCardTapped);
    indexesOf('B').forEach(viewModel.onCardTapped);

    final event = await won;
    expect(event, isA<GameWon>().having((e) => e.moves, 'moves', 2));
  });

  test('restart() zera movimentos e embaralha novamente', () async {
    viewModel
      ..onCardTapped(indexesOf('A').first)
      ..onCardTapped(indexesOf('A').last);
    expect(board().moves, 1);

    await viewModel.restart();

    expect(board().moves, 0);
  });
}
