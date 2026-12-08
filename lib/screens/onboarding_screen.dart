import 'package:flutter/material.dart';

import 'profile_flow.dart';

/// Yeni oyuncu: sistemin seni tanıdığı akışla başlar.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) => const ProfileFlow();
}
