import 'package:flutter/material.dart';
import 'app.dart';
import 'db/isar_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await IsarService.instance.init();
  runApp(const HabitGardenApp());
}
