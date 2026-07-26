import 'package:flutter/material.dart';
import 'package:mo_tv/core/presentation/pages/main_page.dart';
import 'package:mo_tv/core/services/local_storage_service.dart';
import 'package:mo_tv/core/services/service_locator.dart';
import 'package:mo_tv/features/onboarding/presentation/pages/onboarding_screen.dart';
import 'package:mo_tv/l10n/app_localizations.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );

    _controller.forward();

    // Navigate after 3 seconds: onboarding on first launch, otherwise MainPage.
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        final hasSeenOnboarding = sl<LocalStorageService>().hasSeenOnboarding();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>
                hasSeenOnboarding ? MainPage.route() : const OnboardingScreen(),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: ScaleTransition(
          scale: _animation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 150,
                  height: 150,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                AppLocalizations.of(context)!.appName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2.0,
                ),
              ),
              const SizedBox(height: 48),
              const CircularProgressIndicator(color: Color(0xFFE50914)),
            ],
          ),
        ),
      ),
    );
  }
}
