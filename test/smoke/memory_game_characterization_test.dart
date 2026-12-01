import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memory_las/app/app.dart';
import 'package:memory_las/app/di/injector.dart';

void main() {
  setUp(() async {
    await getIt.reset(); // isola cada teste
    configureDependencies();
  });

  testWidgets('exibe 24 cartas viradas e conta 1 movimento a cada par tentado',
      (tester) async {
    // A grade é lazy: com a viewport padrão (800x600) nem todas as 24 cartas
    // são construídas. Uma viewport alta garante que todas apareçam.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = const [Locale('pt', 'BR')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await tester.pumpWidget(const MemoryApp());
    await tester.pump(); // resolve o Future do start()

    expect(find.byIcon(Icons.help_outline_rounded), findsNWidgets(24));
    expect(find.text('Movimentos: 0'), findsOneWidget);
    expect(find.text('ENCONTRE OS PARES'), findsOneWidget);

    final cards = find.byIcon(Icons.help_outline_rounded);
    await tester.tap(cards.at(0));
    await tester.pump();
    await tester.tap(cards.at(1));
    await tester.pump();

    expect(find.text('Movimentos: 1'), findsOneWidget);

    // Drena o timer de 1 s de um eventual par errado.
    await tester.pump(const Duration(seconds: 1));
  });
}
