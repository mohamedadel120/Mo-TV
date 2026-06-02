import 'package:flutter_bloc/flutter_bloc.dart';
import 'base_state.dart';

abstract class BaseCubit<T> extends Cubit<BaseState> {
  BaseCubit() : super(BaseInitial());

  void emitLoading() => emit(LoadingState());
  void emitSuccess(T data) => emit(SuccessState<T>(data));
  void emitError(String message) => emit(ErrorState(message));
}
