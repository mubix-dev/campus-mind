import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../routes.dart';
import '../theme.dart';
import '../viewmodels/auth_viewmodel.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  int activeDot = 0; // the 3 loading dots light up one after another
  late final Timer dotTimer;

  @override
  void initState() {
    super.initState();
    dotTimer = Timer.periodic(const Duration(milliseconds: 350), (_) {
      setState(() => activeDot = (activeDot + 1) % 3);
    });
    _checkSession();
  }

  @override
  void dispose() {
    dotTimer.cancel();
    super.dispose();
  }

  Future<void> _checkSession() async {
    // Start checking the saved login, and show the logo for at least 1.5 seconds.
    final check = context.read<AuthViewModel>().checkSession();
    await Future.delayed(const Duration(milliseconds: 1500));
    final loggedIn = await check;
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, loggedIn ? Routes.home : Routes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          children: [
            const Spacer(flex: 3),
            SvgPicture.asset('assets/images/campusmind_mark_white.svg'),
            const SizedBox(height: 24),
            const Text.rich(
              TextSpan(
                text: 'Campus',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 34),
                children: [TextSpan(text: 'Mind', style: TextStyle(color: AppColors.accent))],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'AI-powered wellbeing check-in',
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const Spacer(flex: 3),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 3; i++)
                  Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == activeDot ? Colors.white : Colors.white38,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Checking your session…',
              style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}
