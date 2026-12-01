// ignore_for_file: always_use_package_imports (helper de teste fora de lib/)
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memory_las/core/error/failure.dart';
import 'package:memory_las/core/result/result.dart';
import 'package:memory_las/features/memory_game/domain/repositories/emoji_repository.dart';
import 'package:memory_las/features/memory_game/domain/usecases/flip_card.dart';
import 'package:memory_las/features/memory_game/domain/usecases/hide_mismatched_cards.dart';
import 'package:memory_las/features/memory_game/domain/usecases/start_game.dart';
import 'package:memory_las/features/memory_game/presentation/pages/memory_game_page.dart';
import 'package:memory_las/features/memory_game/presentation/viewmodels/memory_game_view_model.dart';

import '../../../support/test_app.dart';

/// Responde com as [results] em sequência (a última se repete).
class _ScriptedEmojiRepository implements EmojiRepository {
  _ScriptedEmojiRepository(this.results);

  final List<Result<List<String>>> results;
  var _calls = 0;

  @override
  Future<Result<List<String>>> getEmojis() async =>
      results[min(_calls++, results.length - 1)];
}

MemoryGameViewModel _viewModelWith(EmojiRepository repository) {
  return MemoryGameViewModel(
    startGame: StartGame(repository, random: Random(1)),
    flipCard: const FlipCard(),
    hideMismatchedCards: const HideMismatchedCards(),
  );
}

Widget _pageWith(EmojiRepository repository, {Locale? locale}) {
  return buildTestApp(
    MemoryGamePage(createViewModel: () => _viewModelWith(repository)),
    locale: locale ?? const Locale('pt'),
  );
}

void main() {
  const twoEmojis = Ok<List<String>>(['A', 'B']);

  testWidgets('mostra loading e depois o tabuleiro com 4 cartas', (
    tester,
  ) async {
    await tester.pumpWidget(_pageWith(_ScriptedEmojiRepository([twoEmojis])));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byIcon(Icons.help_outline_rounded), findsNWidgets(4));
    expect(find.text('ENCONTRE OS PARES'), findsOneWidget);
    expect(find.text('Movimentos: 0'), findsOneWidget);
  });

  testWidgets('falha de carga mostra mensagem localizada e permite tentar de novo',
      (tester) async {
    final repository = _ScriptedEmojiRepository([
      const Err(StorageFailure()),
      twoEmojis,
    ]);
    await tester.pumpWidget(_pageWith(repository));
    await tester.pump();

    expect(find.text('Não foi possível carregar os dados.'), findsOneWidget);

    await tester.tap(find.text('Tentar novamente'));
    await tester.pump();

    expect(find.byIcon(Icons.help_outline_rounded), findsNWidgets(4));
  });

  testWidgets('cartas expõem rótulos de acessibilidade conforme o estado', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_pageWith(_ScriptedEmojiRepository([twoEmojis])));
    await tester.pump();

    expect(find.bySemanticsLabel('Carta virada para baixo'), findsNWidgets(4));

    await tester.tap(find.byIcon(Icons.help_outline_rounded).first);
    await tester.pump();

    expect(find.bySemanticsLabel('Carta virada para baixo'), findsNWidgets(3));
    expect(find.bySemanticsLabel(RegExp('^Carta [AB]\$')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('textos seguem o idioma do dispositivo (en)', (tester) async {
    await tester.pumpWidget(
      _pageWith(
        _ScriptedEmojiRepository([twoEmojis]),
        locale: const Locale('en'),
      ),
    );
    await tester.pump();

    expect(find.text('FIND THE PAIRS'), findsOneWidget);
    expect(find.text('Moves: 0'), findsOneWidget);
  });
}
