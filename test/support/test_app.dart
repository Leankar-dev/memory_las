import 'package:material_ui/material_ui.dart';
import 'package:memory_las/shared/l10n/l10n.dart';

/// Envolve [home] num `MaterialApp` com l10n, para testar páginas isoladas.
Widget buildTestApp(Widget home, {Locale locale = const Locale('pt')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
}
