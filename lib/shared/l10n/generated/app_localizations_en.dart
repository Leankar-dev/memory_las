// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Memory Game';

  @override
  String get gameTitle => 'FIND THE PAIRS';

  @override
  String moves(int count) {
    return 'Moves: $count';
  }

  @override
  String get restartTooltip => 'Restart';

  @override
  String get retry => 'Try again';

  @override
  String get errorStorage => 'Could not load the data.';

  @override
  String get errorUnexpected => 'An unexpected error occurred.';

  @override
  String get cardFaceDown => 'Face-down card';

  @override
  String cardFaceUp(String emoji) {
    return 'Card $emoji';
  }

  @override
  String get victoryTitle => 'Congratulations!';

  @override
  String get victoryMessage => 'You found all the pairs!';

  @override
  String get playAgain => 'Play again';
}
