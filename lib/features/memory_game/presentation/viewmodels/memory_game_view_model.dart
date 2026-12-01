import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:memory_las/core/usecase/usecase.dart';
import 'package:memory_las/features/memory_game/domain/usecases/flip_card.dart';
import 'package:memory_las/features/memory_game/domain/usecases/hide_mismatched_cards.dart';
import 'package:memory_las/features/memory_game/domain/usecases/start_game.dart';
import 'package:memory_las/features/memory_game/presentation/viewmodels/memory_game_event.dart';
import 'package:memory_las/features/memory_game/presentation/viewmodels/memory_game_state.dart';

/// Orquestra o jogo. **Não conhece** `BuildContext`, widgets nem `data/`.
final class MemoryGameViewModel extends ChangeNotifier {
  MemoryGameViewModel({
    required this._startGame,
    required this._flipCard,
    required this._hideMismatchedCards,
    this.mismatchDelay = const Duration(seconds: 1),
    this.victoryDelay = const Duration(milliseconds: 600),
  });

  final StartGame _startGame;
  final FlipCard _flipCard;
  final HideMismatchedCards _hideMismatchedCards;

  /// Tempo que o par errado permanece visível. Injetável para testes.
  final Duration mismatchDelay;

  /// Pausa antes de anunciar a vitória, para o jogador ver o último par.
  final Duration victoryDelay;

  final _events = StreamController<MemoryGameEvent>.broadcast();
  MemoryGameState _state = const MemoryGameLoading();
  Timer? _timer;
  int _session = 0;
  bool _disposed = false;

  MemoryGameState get state => _state;
  Stream<MemoryGameEvent> get events => _events.stream;

  /// Primeira carga: mostra o indicador de loading.
  Future<void> start() => _load(showLoader: true);

  /// Nova partida a partir de uma partida em andamento: sem piscar o loader.
  Future<void> restart() => _load(showLoader: false);

  Future<void> _load({required bool showLoader}) async {
    _cancelTimer();
    // `session` descarta respostas de cargas antigas (restart durante carga).
    final session = ++_session;
    if (showLoader) _emit(const MemoryGameLoading());

    final result = await _startGame(const NoParams());
    if (_disposed || session != _session) return;

    _emit(
      result.fold<MemoryGameState>(
        onOk: MemoryGamePlaying.new,
        onErr: MemoryGameFailure.new,
      ),
    );
  }

  void onCardTapped(int index) {
    final current = _state;
    if (current is! MemoryGamePlaying) return;

    final before = current.board;
    final after = _flipCard(FlipCardParams(board: before, index: index));
    if (identical(after, before)) return; // toque inválido: nada a fazer

    _emit(MemoryGamePlaying(after));

    if (after.isCompleted) {
      _timer = Timer(victoryDelay, () {
        _events.add(GameWon(moves: after.moves));
      });
    } else if (after.hasPendingMismatch) {
      _timer = Timer(mismatchDelay, _hideMismatch);
    }
  }

  void _hideMismatch() {
    final current = _state;
    if (current is! MemoryGamePlaying) return;
    _emit(MemoryGamePlaying(_hideMismatchedCards(current.board)));
  }

  void _emit(MemoryGameState state) {
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelTimer();
    _events.close();
    super.dispose();
  }
}
