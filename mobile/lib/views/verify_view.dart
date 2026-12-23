import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../routes.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/common_widgets.dart';
import '../widgets/dialogs.dart';

class VerifyView extends StatefulWidget {
  const VerifyView({super.key, required this.email});
  final String email;

  @override
  State<VerifyView> createState() => _VerifyViewState();
}

class _VerifyViewState extends State<VerifyView> {
  final codeCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<AuthViewModel>().error = null;
  }

  @override
  void dispose() {
    codeCtrl.dispose();
    super.dispose();
  }

  Future<void> verify() async {
    if (codeCtrl.text.trim().length != 6) return showMessage(context, 'Enter the 6-digit code');
    final ok = await context.read<AuthViewModel>().verifyEmail(widget.email, codeCtrl.text);
    if (ok && mounted) Navigator.pushNamedAndRemoveUntil(context, Routes.afterLogin(context), (route) => false);
  }

  Future<void> resend() async {
    final auth = context.read<AuthViewModel>();
    final ok = await auth.resendCode(widget.email);
    if (mounted) showMessage(context, ok ? 'A new code is on its way' : auth.error!);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(title: const Text('Confirm your email')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Icon(Icons.mark_email_unread_outlined, size: 56, color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text('Check your email', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text('We sent a 6-digit code to ${widget.email}. It works for 15 minutes.', style: TextStyle(color: muted)),
          const SizedBox(height: 24),
          TextField(
            controller: codeCtrl,
            keyboardType: TextInputType.number,
            maxLength: 6,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 28, letterSpacing: 10, fontWeight: FontWeight.w700),
            decoration: const InputDecoration(labelText: 'Code', counterText: ''),
            onSubmitted: (_) => verify(),
          ),
          const SizedBox(height: 20),
          ErrorText(auth.error),
          LoadingButton(label: 'Confirm', loading: auth.isLoading, onPressed: verify),
          const SizedBox(height: 8),
          TextButton(onPressed: auth.isLoading ? null : resend, child: const Text('Send a new code')),
          const SizedBox(height: 8),
          Text("Can't find it? Look in your spam folder.", textAlign: TextAlign.center, style: TextStyle(color: muted)),
        ],
      ),
    );
  }
}
