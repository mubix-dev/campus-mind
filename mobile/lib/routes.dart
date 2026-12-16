import 'package:flutter/material.dart';

import 'views/about_view.dart';
import 'views/checkin_view.dart';
import 'views/home_shell.dart';
import 'views/login_view.dart';
import 'views/register_view.dart';
import 'views/result_view.dart';
import 'views/settings_view.dart';
import 'views/splash_view.dart';

/// Lets code outside a screen (the ApiService on an expired token) navigate.
final navigatorKey = GlobalKey<NavigatorState>();

/// Named routes: every screen has a name.
/// Open one with: Navigator.pushNamed(context, Routes.checkin);
class Routes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const checkin = '/checkin';
  static const result = '/result'; // pass the check-in id as the argument
  static const settings = '/settings';
  static const about = '/about';

  static Map<String, WidgetBuilder> all = {
    splash: (context) => const SplashView(),
    login: (context) => const LoginView(),
    register: (context) => const RegisterView(),
    // optional argument: which tab to open (0 Home, 1 History, 2 Profile)
    home: (context) => HomeShell(startTab: ModalRoute.of(context)!.settings.arguments as int? ?? 0),
    checkin: (context) => const CheckInView(),
    result: (context) => ResultView(id: ModalRoute.of(context)!.settings.arguments as int),
    settings: (context) => const SettingsView(),
    about: (context) => const AboutView(),
  };
}
