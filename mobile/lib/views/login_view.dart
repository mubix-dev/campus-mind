import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../routes.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/common_widgets.dart';
import '../widgets/form_fields.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final formKey = GlobalKey<FormState>();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<AuthViewModel>().error = null;
  }

  @override
  void dispose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> login() async {
    if (!formKey.currentState!.validate()) return;
    final auth = context.read<AuthViewModel>();
    final ok = await auth.login(emailCtrl.text, passwordCtrl.text);
    if (!mounted) return;
    if (ok) {
      Navigator.pushNamedAndRemoveUntil(context, Routes.afterLogin(context), (route) => false);
    } else if (auth.unverifiedEmail != null) {
      Navigator.pushNamed(context, Routes.verify, arguments: auth.unverifiedEmail);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                SvgPicture.asset('assets/images/campusmind_mark.svg', width: 72),
                const SizedBox(height: 34),
                Text('Welcome back', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 6),
                const MutedText('Log in to see your wellbeing score and history.'),
                const SizedBox(height: 32),
                EmailField(controller: emailCtrl),
                const SizedBox(height: 16),
                PasswordField(
                  controller: passwordCtrl,
                  validator: (value) => value!.isEmpty ? 'Enter your password' : null,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pushNamed(context, Routes.forgot, arguments: emailCtrl.text.trim()),
                    child: const Text('Forgot password?'),
                  ),
                ),
                const SizedBox(height: 8),
                ErrorText(auth.error),
                LoadingButton(label: 'Log in', loading: auth.isLoading, onPressed: login),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text('New to CampusMind?'),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, Routes.register),
                      child: const Text('Create an account'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const MutedText(
                  'Your answers are private and used only to compute your score.\nNot a medical diagnosis.',
                  small: true,
                  center: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
