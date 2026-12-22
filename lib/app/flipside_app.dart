import 'package:flutter/material.dart';

import 'package:flipside/app/app_theme.dart';
import 'package:flipside/features/auth/data/auth_service.dart';
import 'package:flipside/features/auth/data/demo_auth_service.dart';
import 'package:flipside/features/onboarding/presentation/screens/onboarding_screen.dart';

class FlipsideApp extends StatelessWidget {
  const FlipsideApp({super.key, this.authService = const DemoAuthService()});

  final AuthService authService;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Flipside',
    debugShowCheckedModeBanner: false,
    theme: appTheme(),
    home: OnboardingScreen(authService: authService),
  );
}
