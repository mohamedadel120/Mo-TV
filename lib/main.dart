import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:mo_tv/core/theme/app_theme.dart';
import 'package:mo_tv/core/services/service_locator.dart';
import 'package:mo_tv/core/bloc/app_bloc_observer.dart';
import 'package:mo_tv/features/splash/presentation/pages/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  Bloc.observer = AppBlocObserver();
  await setupServiceLocator();
  runApp(const MoTvApp());
}

final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();

class MoTvApp extends StatelessWidget {
  const MoTvApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mo TV',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      navigatorObservers: [routeObserver],
      home: const SplashScreen(),
    );
  }
}
