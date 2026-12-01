import 'package:material_ui/material_ui.dart';
import 'package:memory_las/shared/l10n/generated/app_localizations.dart';

export 'package:memory_las/shared/l10n/generated/app_localizations.dart';

extension AppLocalizationsContext on BuildContext {
  /// Atalho: `context.l10n.playAgain`.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
