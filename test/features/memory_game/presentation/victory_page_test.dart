// ignore_for_file: always_use_package_imports (helper de teste fora de lib/)
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memory_las/features/memory_game/presentation/pages/victory_page.dart';

import '../../../support/test_app.dart';

void main() {
  testWidgets('mostra os movimentos e "Jogar novamente" fecha com true', (
    tester,
  ) async {
    bool? result;
    await tester.pumpWidget(
      buildTestApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await Navigator.of(
                context,
              ).push<bool>(VictoryPage.route(moves: 7));
            },
            child: const Text('abrir'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();

    expect(find.text('Parabéns!'), findsOneWidget);
    expect(find.text('Movimentos: 7'), findsOneWidget);

    await tester.tap(find.text('Jogar novamente'));
    await tester.pumpAndSettle();

    expect(result, isTrue);
  });
}
