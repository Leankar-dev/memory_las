import 'package:equatable/equatable.dart';
import 'package:memory_las/features/memory_game/domain/entities/memory_card.dart';

/// Agregado imutável com as **regras** do jogo da memória.
///
/// Todos os métodos de transição retornam um novo [GameBoard]; quando a ação
/// é inválida retornam `this` (mesma instância), o que permite ao chamador
/// detectar "nada mudou" com `identical`.
final class GameBoard extends Equatable {
  GameBoard({required List<MemoryCard> cards, this.moves = 0})
    : cards = List.unmodifiable(cards);

  final List<MemoryCard> cards;
  final int moves;

  /// Índices das cartas viradas e ainda não resolvidas.
  List<int> get revealedIndexes => [
    for (var i = 0; i < cards.length; i++)
      if (cards[i].status == CardStatus.revealed) i,
  ];

  /// Duas cartas diferentes viradas, aguardando serem desviradas.
  /// Enquanto `true`, novos toques são ignorados.
  bool get hasPendingMismatch => revealedIndexes.length == 2;

  bool get isCompleted =>
      cards.isNotEmpty && cards.every((c) => c.status == CardStatus.matched);

  /// Vira a carta em [index] aplicando as regras do jogo.
  GameBoard flip(int index) {
    final isValidIndex = index >= 0 && index < cards.length;
    if (!isValidIndex || hasPendingMismatch) return this;
    if (cards[index].status != CardStatus.hidden) return this;

    final next = [...cards];
    next[index] = cards[index].copyWith(status: CardStatus.revealed);

    final revealed = [
      for (var i = 0; i < next.length; i++)
        if (next[i].status == CardStatus.revealed) i,
    ];
    if (revealed.length < 2) return GameBoard(cards: next, moves: moves);

    final [first, second] = revealed;
    if (next[first].emoji == next[second].emoji) {
      next[first] = next[first].copyWith(status: CardStatus.matched);
      next[second] = next[second].copyWith(status: CardStatus.matched);
    }
    return GameBoard(cards: next, moves: moves + 1);
  }

  /// Desvira o par incorreto. Sem par pendente, retorna `this`.
  GameBoard hideMismatched() {
    if (!hasPendingMismatch) return this;
    return GameBoard(
      cards: [
        for (final card in cards)
          card.status == CardStatus.revealed
              ? card.copyWith(status: CardStatus.hidden)
              : card,
      ],
      moves: moves,
    );
  }

  @override
  List<Object> get props => [cards, moves];
}
