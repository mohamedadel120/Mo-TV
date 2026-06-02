import 'package:dartz/dartz.dart';
import 'package:mo_tv/core/errors/failures/failures.dart';

abstract class BaseRepository {
  Future<Either<GFailure, T>> safeCall<T>(Future<T> Function() call) async {
    try {
      final result = await call();
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
