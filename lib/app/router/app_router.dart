import 'package:material_ui/material_ui.dart';
import 'package:memory_las/app/di/injector.dart';
import 'package:memory_las/features/memory_game/presentation/pages/memory_game_page.dart';
import 'package:memory_las/features/memory_game/presentation/viewmodels/memory_game_view_model.dart';

abstract final class AppRoutes {
  static const home = '/';
}

abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    // Com uma única rota, qualquer nome cai na home. Ao crescer, adicione
    // `case`s por rota e trate o desconhecido com uma página de erro.
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => MemoryGamePage(
        createViewModel: () => getIt<MemoryGameViewModel>(),
      ),
    );
  }
}
