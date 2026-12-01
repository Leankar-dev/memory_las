import 'package:material_ui/material_ui.dart';
import 'package:memory_las/shared/design_system/app_spacing.dart';
import 'package:memory_las/shared/l10n/l10n.dart';

class GameHeader extends StatelessWidget {
  const GameHeader({super.key, required this.moves, required this.onRestart});

  final int moves;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        // Espaço do mesmo tamanho do botão: mantém o título realmente centralizado.
        const SizedBox(width: kMinInteractiveDimension),
        Expanded(
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  context.l10n.gameTitle,
                  maxLines: 1,
                  softWrap: false,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                context.l10n.moves(moves),
                style: textTheme.titleMedium?.copyWith(color: Colors.black54),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: context.l10n.restartTooltip,
          onPressed: onRestart,
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    );
  }
}
