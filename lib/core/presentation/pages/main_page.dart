import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mo_tv/core/services/service_locator.dart';
import 'package:mo_tv/features/home/presentation/cubit/home_cubit.dart';
import 'package:mo_tv/features/home/presentation/pages/home_screen.dart';
import 'package:mo_tv/features/search/presentation/pages/search_screen.dart';
import 'package:mo_tv/features/profile/presentation/pages/profile_screen.dart';
import 'package:mo_tv/l10n/app_localizations.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  /// Builds the [MainPage] wrapped with the [HomeCubit] it needs — the
  /// single entry point used after splash/onboarding so that wiring stays
  /// in one place.
  static Widget route() {
    return BlocProvider(
      create: (context) => sl<HomeCubit>()..loadHomeData(),
      child: const MainPage(),
    );
  }

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;
  DateTime? _lastPressedAt;

  final List<Widget> _screens = const [
    HomeScreen(),
    SearchScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        if (_currentIndex != 0) {
          setState(() {
            _currentIndex = 0;
          });
          return;
        }

        final now = DateTime.now();
        if (_lastPressedAt == null ||
            now.difference(_lastPressedAt!) > const Duration(seconds: 2)) {
          _lastPressedAt = now;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.doubleTapExit),
              duration: const Duration(seconds: 2),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }

        SystemNavigator.pop();
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home),
              label: l10n.navHome,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.search_outlined),
              activeIcon: const Icon(Icons.search),
              label: l10n.navSearch,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline),
              activeIcon: const Icon(Icons.person),
              label: l10n.navProfile,
            ),
          ],
        ),
      ),
    );
  }
}
