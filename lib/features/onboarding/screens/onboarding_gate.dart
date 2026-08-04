import 'package:flutter/material.dart';

import '../../../core/onboarding/onboarding_service.dart';
import 'onboarding_choice_screen.dart';

class OnboardingGate extends StatefulWidget {
  final Widget child;

  const OnboardingGate({
    super.key,
    required this.child,
  });

  @override
  State<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<OnboardingGate> {
  bool isLoading = true;
  bool isCompleted = false;

  @override
  void initState() {
    super.initState();
    checkOnboarding();
  }

  Future<void> checkOnboarding() async {
    final completed = await OnboardingService.isCompleted();

    if (!mounted) {
      return;
    }

    setState(() {
      isCompleted = completed;
      isLoading = false;
    });
  }

  Future<void> completeOnboarding() async {
    await OnboardingService.markCompleted();

    if (!mounted) {
      return;
    }

    setState(() {
      isCompleted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (!isCompleted) {
      return OnboardingChoiceScreen(
        onCompleted: completeOnboarding,
      );
    }

    return widget.child;
  }
}