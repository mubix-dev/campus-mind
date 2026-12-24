import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../routes.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/common_widgets.dart';
import '../widgets/form_fields.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();
  bool agreed = false;

  @override
  void initState() {
    super.initState();
    context.read<AuthViewModel>().error = null;
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    passwordCtrl.dispose();
    confirmCtrl.dispose();
    super.dispose();
  }

  bool get longEnough => passwordCtrl.text.length >= 8;
  bool get hasNumberOrSymbol => passwordCtrl.text.contains(RegExp(r'[0-9!@#$%^&*(),.?_\-]'));
  bool get hasMixedCase => passwordCtrl.text.contains(RegExp('[A-Z]')) && passwordCtrl.text.contains(RegExp('[a-z]'));
  bool get veryLong => passwordCtrl.text.length >= 12;

  int passwordStrength() {
    var bars = 0;
    if (longEnough) bars++;
    if (hasNumberOrSymbol) bars++;
    if (hasMixedCase) bars++;
    if (veryLong) bars++;
    return bars;
  }

  String passwordHint() {
    if (!longEnough) return 'At least 8 characters';
    if (!hasNumberOrSymbol) return 'Add a number or symbol to make it stronger';
    if (!hasMixedCase) return 'Mix upper and lower case letters';
    if (!veryLong) return 'Good. 12+ characters makes it even stronger';
    return 'Strong password';
  }

  Future<void> register() async {
    if (!formKey.currentState!.validate()) return;
    final ok = await context.read<AuthViewModel>().register(nameCtrl.text, emailCtrl.text, passwordCtrl.text);
    if (ok && mounted) Navigator.pushReplacementNamed(context, Routes.verify, arguments: emailCtrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, size: 15),
                  onPressed: () => Navigator.pop(context),
                  style: IconButton.styleFrom(
                    backgroundColor: colors.surface,
                    side: BorderSide(color: colors.outline),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Create your account', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 6),
                const MutedText('Takes under a minute. We only ask for what the app needs.'),
                const SizedBox(height: 28),
                TextFormField(
                  controller: nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Full name', hintText: 'Mubeen Khan'),
                  validator: (value) => value!.trim().length < 4 ? 'Name must be at least 4 characters' : null,
                ),
                const SizedBox(height: 16),
                EmailField(controller: emailCtrl),
                const SizedBox(height: 16),
                PasswordField(
                  controller: passwordCtrl,
                  hint: 'At least 8 characters',
                  onChanged: (_) => setState(() {}),
                  validator: (value) => value!.length < 8 ? 'Password must be at least 8 characters' : null,
                ),
                const SizedBox(height: 10),
                ProgressBars(filled: passwordStrength(), total: 4),
                const SizedBox(height: 6),
                MutedText(passwordHint(), small: true),
                const SizedBox(height: 16),
                PasswordField(
                  controller: confirmCtrl,
                  label: 'Confirm password',
                  hint: 'Repeat password',
                  validator: (value) => value != passwordCtrl.text ? 'Passwords do not match' : null,
                ),
                const SizedBox(height: 16),
                Material(
                  color: colors.surface,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: colors.outline),
                  ),
                  child: CheckboxListTile(
                    value: agreed,
                    onChanged: (value) => setState(() => agreed = value!),
                    controlAffinity: ListTileControlAffinity.leading,
                    title: const Text(
                      'I understand CampusMind stores my answers and scores to show my history, '
                      'and that results are a self-assessment, not a diagnosis.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ErrorText(auth.error),
                LoadingButton(label: 'Create account', loading: auth.isLoading, onPressed: agreed ? register : null),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text('Already have an account?'),
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Log in')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
