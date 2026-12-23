import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'locator.dart';
import 'routes.dart';
import 'theme.dart';
import 'viewmodels/admin_viewmodel.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/checkin_viewmodel.dart';
import 'viewmodels/daily_viewmodel.dart';
import 'viewmodels/settings_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupLocator();
  await locator<SettingsViewModel>().load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: locator<AuthViewModel>()),
        ChangeNotifierProvider.value(value: locator<DailyViewModel>()),
        ChangeNotifierProvider.value(value: locator<CheckInViewModel>()),
        ChangeNotifierProvider.value(value: locator<SettingsViewModel>()),
        ChangeNotifierProvider.value(value: locator<AdminViewModel>()),
      ],
      child: const CampusMindApp(),
    ),
  );
}

class CampusMindApp extends StatelessWidget {
  const CampusMindApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampusMind',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: context.watch<SettingsViewModel>().themeMode,
      initialRoute: Routes.splash,
      routes: Routes.all,
    );
  }
}
