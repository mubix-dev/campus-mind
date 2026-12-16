import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../routes.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/common_widgets.dart';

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
  bool hidePassword = true;
  bool agreed = false;

  @override
  void initState() {
    super.initState();
    context.read<AuthViewModel>().error = null; // don't show an old error
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    passwordCtrl.dispose();
    confirmCtrl.dispose();
    super.dispose();
  }

  // The 4 checks behind the strength bars.
  bool get longEnough => passwordCtrl.text.length >= 8;
  bool get hasNumberOrSymbol => passwordCtrl.text.contains(RegExp(r'[0-9!@#$%^&*(),.?_\-]'));
  bool get hasMixedCase =>
      passwordCtrl.text.contains(RegExp('[A-Z]')) && passwordCtrl.text.contains(RegExp('[a-z]'));
  bool get veryLong => passwordCtrl.text.length >= 12;

  /// How many bars to fill: one per check that passes.
  int passwordStrength() {
    var bars = 0;
    if (longEnough) bars++;
    if (hasNumberOrSymbol) bars++;
    if (hasMixedCase) bars++;
    if (veryLong) bars++;
    return bars;
  }

  /// Tells the user what to add next.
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
    if (ok && mounted) Navigator.pushNamedAndRemoveUntil(context, Routes.home, (route) => false);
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
                Text('Takes under a minute. We only ask for what the app needs.',
                    style: theme.textTheme.bodyLarge?.copyWith(color: colors.onSurfaceVariant)),
                const SizedBox(height: 28),
                // The same rules as the backend: name ≥ 4, valid email, password ≥ 8.
                TextFormField(
                  controller: nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Full name', hintText: 'Mehak Anwar'),
                  validator: (value) => value!.trim().length < 4 ? 'Name must be at least 4 characters' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'University email', hintText: 'you@uni.edu.pk'),
                  validator: (value) => value!.contains('@') ? null : 'Enter a valid email',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: passwordCtrl,
                  obscureText: hidePassword,
                  onChanged: (_) => setState(() {}), // update the strength bars
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: 'At least 8 characters',
                    suffixIcon: IconButton(
                      icon: Icon(hidePassword ? Icons.visibility_off : Icons.visibility, size: 20),
                      onPressed: () => setState(() => hidePassword = !hidePassword),
                    ),
                  ),
                  validator: (value) => value!.length < 8 ? 'Password must be at least 8 characters' : null,
                ),
                const SizedBox(height: 10),
                ProgressBars(filled: passwordStrength(), total: 4),
                const SizedBox(height: 6),
                Text(passwordHint(), style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                const SizedBox(height: 16),
                TextFormField(
                  controller: confirmCtrl,
                  obscureText: hidePassword,
                  decoration: const InputDecoration(labelText: 'Confirm password', hintText: 'Repeat password'),
                  validator: (value) => value != passwordCtrl.text ? 'Passwords do not match' : null,
                ),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colors.outline),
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
                LoadingButton(
                  label: 'Create account',
                  loading: auth.isLoading,
                  onPressed: agreed ? register : null, // must tick the box first
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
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
