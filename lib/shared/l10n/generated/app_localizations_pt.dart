// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Jogo da Memória';

  @override
  String get gameTitle => 'ENCONTRE OS PARES';

  @override
  String moves(int count) {
    return 'Movimentos: $count';
  }

  @override
  String get restartTooltip => 'Reiniciar';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get errorStorage => 'Não foi possível carregar os dados.';

  @override
  String get errorUnexpected => 'Ocorreu um erro inesperado.';

  @override
  String get cardFaceDown => 'Carta virada para baixo';

  @override
  String cardFaceUp(String emoji) {
    return 'Carta $emoji';
  }

  @override
  String get victoryTitle => 'Parabéns!';

  @override
  String get victoryMessage => 'Você encontrou todos os pares!';

  @override
  String get playAgain => 'Jogar novamente';
}
