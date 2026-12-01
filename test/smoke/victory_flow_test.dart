import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memory_las/app/app.dart';
import 'package:memory_las/app/di/injector.dart';
import 'package:memory_las/core/result/result.dart';
import 'package:memory_las/features/memory_game/domain/repositories/emoji_repository.dart';
import 'package:memory_las/features/memory_game/presentation/widgets/game_card_tile.dart';

class _TwoEmojisRepository implements EmojiRepository {
  @override
  Future<Result<List<String>>> getEmojis() async => const Ok(['A', 'B']);
}

void main() {
  setUp(() async {
    await getIt.reset();
    configureDependencies();
    // Troca a fonte por um tabuleiro mínimo (4 cartas) para vencer rápido.
    await getIt.unregister<EmojiRepository>();
    getIt.registerLazySingleton<EmojiRepository>(_TwoEmojisRepository.new);
  });

  testWidgets('vitória abre a tela de parabéns e "Jogar novamente" reinicia',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = const [Locale('pt', 'BR')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await tester.pumpWidget(const MemoryApp());
    await tester.pump();

    final tiles = find.byType(GameCardTile);
    final hidden = find.byIcon(Icons.help_outline_rounded);
    expect(tiles, findsNWidgets(4));

    // Descobre o parceiro da carta 0; par errado desvira após 1 s.
    for (var partner = 1; partner < 4; partner++) {
      await tester.tap(tiles.at(0));
      await tester.pump();
      await tester.tap(tiles.at(partner));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      if (hidden.evaluate().length == 2) break; // par combinado
    }

    // Vira o último par restante.
    await tester.tap(hidden.first);
    await tester.pump();
    await tester.tap(hidden.first);
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('Parabéns!'), findsOneWidget);
    expect(find.textContaining('Movimentos:'), findsOneWidget);

    await tester.tap(find.text('Jogar novamente'));
    await tester.pumpAndSettle();

    expect(find.text('Movimentos: 0'), findsOneWidget);
    expect(hidden, findsNWidgets(4));
  });
}
