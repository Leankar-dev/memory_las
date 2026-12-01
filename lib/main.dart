import 'package:material_ui/material_ui.dart';
import 'package:memory_las/app/app.dart';
import 'package:memory_las/app/di/injector.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();
  runApp(const MemoryApp());
}
