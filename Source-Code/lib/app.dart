import 'package:flutter/material.dart';
import 'core/constants/safety_constants.dart';
import 'core/theme/app_theme.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/buildings/buildings_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/insights/insights_screen.dart';
import 'screens/map/map_planner_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/splash_screen.dart';
import 'state/app_controller.dart';
import 'widgets/responsive_shell.dart';

class EvacuationFlowApp extends StatefulWidget {
  final AppController? controller;
  final bool skipSplash;

  const EvacuationFlowApp({
    super.key,
    this.controller,
    this.skipSplash = false,
  });

  @override
  State<EvacuationFlowApp> createState() => _EvacuationFlowAppState();
}

class _EvacuationFlowAppState extends State<EvacuationFlowApp> {
  late final AppController _controller;
  late bool _splashDone;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? AppController();
    _splashDone = widget.skipSplash;
    if (!_controller.initialized) {
      _controller.init();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: SafetyConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _controller.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: _buildHome(),
        );
      },
    );
  }

  Widget _buildHome() {
    if (!_splashDone || !_controller.initialized) {
      return SplashScreen(
        onFinished: () {
          if (mounted) {
            setState(() => _splashDone = true);
          }
        },
      );
    }

    if (!_controller.onboardingDone) {
      return OnboardingScreen(controller: _controller);
    }

    if (!_controller.isLoggedIn) {
      return AuthScreen(controller: _controller);
    }

    return ResponsiveShell(
      controller: _controller,
      pages: [
        DashboardScreen(controller: _controller),
        BuildingsScreen(controller: _controller),
        MapPlannerScreen(controller: _controller),
        InsightsScreen(controller: _controller),
        ProfileScreen(controller: _controller),
      ],
    );
  }
}
