import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/auth_viewmodel.dart';
import '../widgets/common_widgets.dart';
import '../widgets/dialogs.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key, this.email = ''});
  final String email;

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  late final emailCtrl = TextEditingController(text: widget.email);
  final codeCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  bool codeSent = false;
  bool hidePassword = true;

  @override
  void initState() {
    super.initState();
    context.read<AuthViewModel>().error = null;
  }

  @override
  void dispose() {
    emailCtrl.dispose();
    codeCtrl.dispose();
    passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> sendCode() async {
    if (!emailCtrl.text.contains('@')) return showMessage(context, 'Enter a valid email');
    final ok = await context.read<AuthViewModel>().forgotPassword(emailCtrl.text);
    if (!ok || !mounted) return;
    if (codeSent) showMessage(context, 'A new code is on its way');
    setState(() => codeSent = true);
  }

  Future<void> reset() async {
    if (codeCtrl.text.trim().length != 6) return showMessage(context, 'Enter the 6-digit code');
    if (passwordCtrl.text.length < 8) return showMessage(context, 'The password must be at least 8 characters');
    final ok = await context.read<AuthViewModel>().resetPassword(emailCtrl.text, codeCtrl.text, passwordCtrl.text);
    if (!ok || !mounted) return;
    showMessage(context, 'Password changed. Log in with your new password.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(title: const Text('Forgot password')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            codeSent
                ? 'If this email has an account, we sent it a 6-digit code. Enter it and choose a new password.'
                : 'Enter your email and we will send you a code to reset your password.',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: emailCtrl,
            enabled: !codeSent,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email', hintText: 'you@email.com'),
          ),
          if (codeSent) ...[
            const SizedBox(height: 16),
            TextField(
              controller: codeCtrl,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(labelText: 'Code', counterText: ''),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passwordCtrl,
              obscureText: hidePassword,
              decoration: InputDecoration(
                labelText: 'New password',
                hintText: 'At least 8 characters',
                suffixIcon: IconButton(
                  icon: Icon(hidePassword ? Icons.visibility_off : Icons.visibility, size: 20),
                  onPressed: () => setState(() => hidePassword = !hidePassword),
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          ErrorText(auth.error),
          LoadingButton(
            label: codeSent ? 'Change password' : 'Send code',
            loading: auth.isLoading,
            onPressed: codeSent ? reset : sendCode,
          ),
          if (codeSent) ...[
            const SizedBox(height: 8),
            TextButton(onPressed: auth.isLoading ? null : sendCode, child: const Text('Send a new code')),
            Text("Can't find it? Look in your spam folder.", textAlign: TextAlign.center, style: TextStyle(color: muted)),
          ],
        ],
      ),
    );
  }
}
