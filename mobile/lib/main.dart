import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'locator.dart';
import 'routes.dart';
import 'theme.dart';
import 'viewmodels/assessment_viewmodel.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/checkin_viewmodel.dart';
import 'viewmodels/settings_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupLocator(); // dependency injection
  await locator<SettingsViewModel>().load(); // saved theme + reminder setting

  runApp(
    // State management: every screen can read these ViewModels with context.watch / context.read.
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: locator<AuthViewModel>()),
        ChangeNotifierProvider.value(value: locator<AssessmentViewModel>()),
        ChangeNotifierProvider.value(value: locator<CheckInViewModel>()),
        ChangeNotifierProvider.value(value: locator<SettingsViewModel>()),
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
