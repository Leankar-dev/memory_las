import 'package:material_ui/material_ui.dart';
import 'package:memory_las/features/memory_game/domain/entities/memory_card.dart';
import 'package:memory_las/shared/l10n/l10n.dart';

class GameCardTile extends StatelessWidget {
  const GameCardTile({super.key, required this.card, required this.onTap});

  final MemoryCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isFaceUp = card.isFaceUp;

    return Semantics(
      button: true,
      enabled: card.status == CardStatus.hidden,
      excludeSemantics: true,
      label: isFaceUp
          ? context.l10n.cardFaceUp(card.emoji)
          : context.l10n.cardFaceDown,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isFaceUp ? Colors.white : Colors.blue,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.6),
                blurRadius: 8,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: isFaceUp
              ? Text(card.emoji, style: const TextStyle(fontSize: 34))
              : const Icon(
                  Icons.help_outline_rounded,
                  color: Colors.white,
                  size: 32,
                ),
        ),
      ),
    );
  }
}
