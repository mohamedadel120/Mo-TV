import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mo_tv/core/theme/app_theme.dart';
import 'package:mo_tv/core/services/app_locale_controller.dart';
import 'package:mo_tv/core/services/auth_service.dart';
import 'package:mo_tv/core/services/local_storage_service.dart';
import 'package:mo_tv/core/services/service_locator.dart';
import 'package:mo_tv/core/services/synced_local_storage_service.dart';
import 'package:mo_tv/core/bloc/app_bloc_observer.dart';
import 'package:mo_tv/features/splash/presentation/pages/splash_screen.dart';
import 'package:mo_tv/firebase_options.dart';
import 'package:mo_tv/l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Firebase is the identity provider (linked as a third-party auth provider
  // on the Supabase project); accessToken hands Supabase the current
  // Firebase ID token instead of letting it manage its own gotrue session.
  await Supabase.initialize(
    url: dotenv.get('SUPABASE_URL'),
    publishableKey: dotenv.get('SUPABASE_ANON_KEY'),
    accessToken: () async => FirebaseAuth.instance.currentUser?.getIdToken(),
  );

  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  Bloc.observer = AppBlocObserver();
  await setupServiceLocator();

  // Reconcile local/cloud data once per actual sign-in (not on every token
  // refresh, which also emits on this stream while already signed in).
  String? syncedUid;
  sl<AuthService>().authStateChanges.listen((user) {
    if (user == null) {
      syncedUid = null;
    } else if (user.uid != syncedUid) {
      syncedUid = user.uid;
      (sl<LocalStorageService>() as SyncedLocalStorageService).syncOnSignIn();
    }
  });

  runApp(const MoTvApp());
}

final RouteObserver<ModalRoute<void>> routeObserver =
    RouteObserver<ModalRoute<void>>();

// Firebase.apps is empty in widget tests that pump MoTvApp directly without
// going through main()'s Firebase.initializeApp() call — skip the analytics
// observer rather than crashing in that case.
List<NavigatorObserver> get _navigatorObservers {
  final observers = <NavigatorObserver>[routeObserver];
  if (Firebase.apps.isNotEmpty) {
    observers.add(FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance));
  }
  return observers;
}

class MoTvApp extends StatelessWidget {
  const MoTvApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: sl<AppLocaleController>(),
      builder: (context, languageCode, _) {
        return MaterialApp(
          title: 'Mo TV',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          navigatorObservers: _navigatorObservers,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(languageCode),
          builder: (context, child) {
            return Directionality(
              textDirection: languageCode == 'ar'
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: child!,
            );
          },
          home: const SplashScreen(),
        );
      },
    );
  }
}
