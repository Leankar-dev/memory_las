import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:memory_las/core/error/failure.dart';
import 'package:memory_las/features/memory_game/domain/entities/game_board.dart';
import 'package:memory_las/features/memory_game/presentation/pages/victory_page.dart';
import 'package:memory_las/features/memory_game/presentation/viewmodels/memory_game_event.dart';
import 'package:memory_las/features/memory_game/presentation/viewmodels/memory_game_state.dart';
import 'package:memory_las/features/memory_game/presentation/viewmodels/memory_game_view_model.dart';
import 'package:memory_las/features/memory_game/presentation/widgets/game_card_tile.dart';
import 'package:memory_las/features/memory_game/presentation/widgets/game_header.dart';
import 'package:memory_las/shared/design_system/app_spacing.dart';
import 'package:memory_las/shared/l10n/l10n.dart';
import 'package:memory_las/shared/widgets/primary_action_button.dart';

class MemoryGamePage extends StatefulWidget {
  /// Recebe uma *factory* para que a página seja dona do ciclo de vida do
  /// ViewModel (cria no `initState`, descarta no `dispose`) sem conhecer o
  /// container de DI.
  const MemoryGamePage({super.key, required this.createViewModel});

  final MemoryGameViewModel Function() createViewModel;

  @override
  State<MemoryGamePage> createState() => _MemoryGamePageState();
}

class _MemoryGamePageState extends State<MemoryGamePage> {
  late final MemoryGameViewModel _viewModel;
  late final StreamSubscription<MemoryGameEvent> _eventsSubscription;

  @override
  void initState() {
    super.initState();
    _viewModel = widget.createViewModel();
    _eventsSubscription = _viewModel.events.listen(_onEvent);
    unawaited(_viewModel.start());
  }

  @override
  void dispose() {
    unawaited(_eventsSubscription.cancel());
    _viewModel.dispose();
    super.dispose();
  }

  void _onEvent(MemoryGameEvent event) {
    switch (event) {
      case GameWon(:final moves):
        unawaited(_showVictory(moves));
    }
  }

  Future<void> _showVictory(int moves) async {
    if (!mounted) return;
    final playAgain = await Navigator.of(
      context,
    ).push<bool>(VictoryPage.route(moves: moves));
    if (!mounted) return;
    if (playAgain ?? false) unawaited(_viewModel.restart());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.appTitle)),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) => switch (_viewModel.state) {
          MemoryGameLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          MemoryGameFailure(:final failure) => _ErrorView(
            message: switch (failure) {
              StorageFailure() => context.l10n.errorStorage,
              UnexpectedFailure() => context.l10n.errorUnexpected,
            },
            onRetry: _viewModel.start,
          ),
          MemoryGamePlaying(:final board) => _BoardView(
            board: board,
            onCardTap: _viewModel.onCardTapped,
            onRestart: _viewModel.restart,
          ),
        },
      ),
    );
  }
}

class _BoardView extends StatelessWidget {
  const _BoardView({
    required this.board,
    required this.onCardTap,
    required this.onRestart,
  });

  final GameBoard board;
  final ValueChanged<int> onCardTap;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          GameHeader(moves: board.moves, onRestart: onRestart),
          const SizedBox(height: AppSpacing.xl),
          Expanded(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: board.cards.length,
              itemBuilder: (context, index) => GameCardTile(
                card: board.cards[index],
                onTap: () => onCardTap(index),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.md),
          PrimaryActionButton(label: context.l10n.retry, onPressed: onRetry),
        ],
      ),
    );
  }
}
