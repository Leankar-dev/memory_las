import 'package:material_ui/material_ui.dart';
import 'package:memory_las/shared/design_system/app_spacing.dart';
import 'package:memory_las/shared/l10n/l10n.dart';
import 'package:memory_las/shared/widgets/primary_action_button.dart';

class VictoryPage extends StatelessWidget {
  const VictoryPage({super.key, required this.moves});

  final int moves;

  /// A rota completa fica junto da página que ela abre; quem chama não
  /// precisa saber como a tela é construída. Retorna `true` ao "Jogar novamente".
  static Route<bool> route({required int moves}) =>
      MaterialPageRoute<bool>(builder: (_) => VictoryPage(moves: moves));

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🏆', style: TextStyle(fontSize: 96)),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  context.l10n.victoryTitle,
                  style: textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  context.l10n.victoryMessage,
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(context.l10n.moves(moves), style: textTheme.titleLarge),
                const SizedBox(height: AppSpacing.xxl),
                PrimaryActionButton(
                  label: context.l10n.playAgain,
                  icon: Icons.refresh_rounded,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
