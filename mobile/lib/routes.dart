import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/settings_viewmodel.dart';
import 'views/about_view.dart';
import 'views/admin_view.dart';
import 'views/checkin_view.dart';
import 'views/forgot_password_view.dart';
import 'views/goals_view.dart';
import 'views/home_shell.dart';
import 'views/login_view.dart';
import 'views/register_view.dart';
import 'views/result_view.dart';
import 'views/settings_view.dart';
import 'views/setup_view.dart';
import 'views/splash_view.dart';
import 'views/verify_view.dart';

final navigatorKey = GlobalKey<NavigatorState>();

class Routes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const setup = '/setup';
  static const home = '/home';
  static const checkin = '/checkin';
  static const result = '/result';
  static const settings = '/settings';
  static const about = '/about';
  static const goals = '/goals';
  static const admin = '/admin';
  static const verify = '/verify';
  static const forgot = '/forgot';

  static String afterLogin(BuildContext context) {
    final user = context.read<AuthViewModel>().user;
    final hasTime = context.read<SettingsViewModel>().dailyTime != null;
    if (user != null && user.isAdmin) return admin;
    if (user != null && (user.gender == null || !hasTime)) return setup;
    return home;
  }

  static Map<String, WidgetBuilder> all = {
    splash: (context) => const SplashView(),
    login: (context) => const LoginView(),
    register: (context) => const RegisterView(),
    setup: (context) => const SetupView(),
    home: (context) => HomeShell(startTab: ModalRoute.of(context)!.settings.arguments as int? ?? 0),
    checkin: (context) => const CheckInView(),
    result: (context) => ResultView(id: ModalRoute.of(context)!.settings.arguments as int),
    settings: (context) => const SettingsView(),
    about: (context) => const AboutView(),
    goals: (context) => const GoalsView(),
    admin: (context) => const AdminView(),
    verify: (context) => VerifyView(email: ModalRoute.of(context)!.settings.arguments as String),
    forgot: (context) => ForgotPasswordView(email: ModalRoute.of(context)!.settings.arguments as String? ?? ''),
  };
}
