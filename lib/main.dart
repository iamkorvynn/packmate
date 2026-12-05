import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/app_controller.dart';
import 'services/notification_scheduler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  TimezoneHelper.ensureInitialized();

  final controller = AppController.create();
  await controller.initialize();

  runApp(PackMateApp(controller: controller));
}
