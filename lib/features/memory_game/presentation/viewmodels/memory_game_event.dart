/// Eventos **one-shot** (acontecem uma vez; não são "estado").
sealed class MemoryGameEvent {
  const MemoryGameEvent();
}

final class GameWon extends MemoryGameEvent {
  const GameWon({required this.moves});

  final int moves;
}
