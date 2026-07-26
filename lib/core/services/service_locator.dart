import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mo_tv/core/networking/api_client.dart';
import 'package:mo_tv/core/services/auth_service.dart';
import 'package:mo_tv/core/services/local_storage_service.dart';
import 'package:mo_tv/core/services/synced_local_storage_service.dart';
import 'package:mo_tv/core/services/app_locale_controller.dart';
import 'package:mo_tv/core/services/favorite_genres_controller.dart';
import 'package:mo_tv/core/services/kids_mode_controller.dart';
import 'package:mo_tv/features/movies/data/services/movie_service.dart';
import 'package:mo_tv/features/movies/data/repositories/movie_repository.dart';
import 'package:mo_tv/features/home/presentation/cubit/home_cubit.dart';
import 'package:mo_tv/features/movies/presentation/cubit/movie_details_cubit.dart';
import 'package:mo_tv/features/search/presentation/cubit/search_cubit.dart';
import 'package:mo_tv/features/movies/presentation/cubit/actor_details_cubit.dart';
import 'package:mo_tv/features/movies/presentation/cubit/platform_movies_cubit.dart';
import 'package:mo_tv/features/movies/presentation/cubit/category_movies_cubit.dart';
import 'package:mo_tv/features/profile/presentation/cubit/watchlist_cubit.dart';

final sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  // Core / Networking
  final sharedPrefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<LocalStorageService>(
    () => SyncedLocalStorageService(sharedPrefs, () => sl<AuthService>()),
  );
  sl.registerLazySingleton(() => AppLocaleController(sl()));
  sl.registerLazySingleton(() => FavoriteGenresController(sl()));
  sl.registerLazySingleton(() => KidsModeController(sl()));
  sl.registerLazySingleton(() => AuthService(FirebaseAuth.instance));

  sl.registerLazySingleton(() => Dio());
  sl.registerLazySingleton(() => ApiClient(sl()));
  sl.registerLazySingleton(() => MovieService(sl()));

  // Repository
  sl.registerLazySingleton<BaseMovieRepository>(() => MovieRepository(sl()));

  // Cubits
  sl.registerFactory(() => HomeCubit(sl(), sl(), sl(), sl(), sl()));
  sl.registerFactory(() => MovieDetailsCubit(sl(), sl()));
  sl.registerFactory(() => SearchCubit(sl()));
  sl.registerFactory(() => ActorDetailsCubit(sl()));
  sl.registerFactory(() => PlatformMoviesCubit(sl()));
  sl.registerFactory(() => WatchlistCubit(sl()));
  sl.registerFactoryParam<CategoryMoviesCubit, String, void>(
    (title, _) => CategoryMoviesCubit(sl(), sl(), title),
  );
}
