import 'package:flutter_test/flutter_test.dart';
import 'package:memory_las/features/memory_game/domain/entities/game_board.dart';
import 'package:memory_las/features/memory_game/domain/entities/memory_card.dart';

GameBoard boardOf(List<String> emojis) => GameBoard(
  cards: [
    for (final (i, e) in emojis.indexed) MemoryCard(id: i, emoji: e),
  ],
);

void main() {
  group('GameBoard.flip', () {
    test('primeira carta fica revelada e não conta movimento', () {
      final board = boardOf(['A', 'B', 'A', 'B']).flip(0);

      expect(board.cards[0].status, CardStatus.revealed);
      expect(board.moves, 0);
    });

    test('par igual vira matched e conta 1 movimento', () {
      final board = boardOf(['A', 'B', 'A', 'B']).flip(0).flip(2);

      expect(board.cards[0].status, CardStatus.matched);
      expect(board.cards[2].status, CardStatus.matched);
      expect(board.moves, 1);
      expect(board.hasPendingMismatch, isFalse);
    });

    test('par diferente fica pendente e bloqueia novos toques', () {
      final mismatch = boardOf(['A', 'B', 'A', 'B']).flip(0).flip(1);

      expect(mismatch.hasPendingMismatch, isTrue);
      expect(mismatch.moves, 1);
      expect(identical(mismatch.flip(2), mismatch), isTrue);
    });

    test('ignora toque na mesma carta e em carta já resolvida', () {
      final board = boardOf(['A', 'B', 'A', 'B']).flip(0);

      expect(identical(board.flip(0), board), isTrue);
      expect(identical(board.flip(99), board), isTrue);
    });

    test('detecta vitória ao combinar todos os pares', () {
      final board = boardOf(['A', 'B', 'A', 'B']).flip(0).flip(2).flip(1).flip(3);

      expect(board.isCompleted, isTrue);
      expect(board.moves, 2);
    });
  });

  group('GameBoard.hideMismatched', () {
    test('desvira apenas o par incorreto e preserva os já combinados', () {
      final board = boardOf(['A', 'B', 'A', 'B', 'C', 'C'])
          .flip(0)
          .flip(2) // par A combinado
          .flip(1)
          .flip(4); // B x C: par incorreto pendente

      final hidden = board.hideMismatched();

      expect(hidden.revealedIndexes, isEmpty);
      expect(hidden.cards[0].status, CardStatus.matched);
      expect(hidden.cards[2].status, CardStatus.matched);
      expect(hidden.moves, board.moves);
    });

    test('sem par pendente retorna a mesma instância', () {
      final board = boardOf(['A', 'B', 'A', 'B']).flip(0);

      expect(identical(board.hideMismatched(), board), isTrue);
    });
  });
}
