import 'package:equatable/equatable.dart';

enum CardStatus { hidden, revealed, matched }

/// Carta imutável. Alterações geram **nova** instância via [copyWith].
final class MemoryCard extends Equatable {
  const MemoryCard({
    required this.id,
    required this.emoji,
    this.status = CardStatus.hidden,
  });

  /// Identidade estável da carta (posição inicial no baralho). Necessária
  /// porque existem 2 cartas com o mesmo emoji.
  final int id;
  final String emoji;
  final CardStatus status;

  bool get isFaceUp => status != CardStatus.hidden;

  MemoryCard copyWith({CardStatus? status}) =>
      MemoryCard(id: id, emoji: emoji, status: status ?? this.status);

  @override
  List<Object> get props => [id, emoji, status];
}
