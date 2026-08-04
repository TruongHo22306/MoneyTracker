import 'package:flutter/material.dart';

import '../../../core/security/app_lock_service.dart';
import 'app_lock_screen.dart';

class AppLockGate extends StatefulWidget {
  final Widget child;

  const AppLockGate({
    super.key,
    required this.child,
  });

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate>
    with WidgetsBindingObserver {
  bool isLoading = true;
  bool isLocked = false;
  bool shouldLockOnResume = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    checkLockStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      shouldLockOnResume = true;
      return;
    }

    if (state == AppLifecycleState.resumed && shouldLockOnResume) {
      shouldLockOnResume = false;
      lockIfNeeded();
    }
  }

  Future<void> checkLockStatus() async {
    final enabled = await AppLockService.instance.isAppLockEnabled();

    if (!mounted) {
      return;
    }

    setState(() {
      isLocked = enabled;
      isLoading = false;
    });
  }

  Future<void> lockIfNeeded() async {
    final enabled = await AppLockService.instance.isAppLockEnabled();

    if (!mounted || !enabled) {
      return;
    }

    setState(() {
      isLocked = true;
    });
  }

  void unlock() {
    setState(() {
      isLocked = false;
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

    if (isLocked) {
      return AppLockScreen(
        onUnlocked: unlock,
      );
    }

    return widget.child;
  }
}