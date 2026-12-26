import 'package:expenses_app/core/failure/failures.dart';
import 'package:expenses_app/domain/entities/user/user_entity.dart';
import 'package:expenses_app/domain/usecases/authentication/get_user_data.dart';
import 'package:expenses_app/domain/usecases/authentication/log_out.dart';
import 'package:expenses_app/domain/usecases/authentication/save_user_data.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class AuthenticationEvent {}

class AppStarted extends AuthenticationEvent {}

class LoggedIn extends AuthenticationEvent {
  LoggedIn({required this.user});
  final UserEntity user;
}

class LoggedOut extends AuthenticationEvent {}

sealed class AuthenticationState {}

class AuthenticationInitial extends AuthenticationState {}

class AuthenticationLoading extends AuthenticationState {}

class AuthenticationAuthenticated extends AuthenticationState {
  AuthenticationAuthenticated({required this.user});
  final UserEntity user;
}

class AuthenticationUnAuthenticated extends AuthenticationState {}

class AuthenticationFailure extends AuthenticationState {
  AuthenticationFailure({required this.failure});
  final AppFailure failure;
}

class AuthenticationBloc extends Bloc<AuthenticationEvent, AuthenticationState> {
  AuthenticationBloc(this._getUserData, this._saveUserData, this._logOut) : super(AuthenticationInitial()) {
    on<AppStarted>(_onStarted);
    on<LoggedIn>(_onLoggedIn);
    on<LoggedOut>(_onLoggedOut);
  }

  final GetUserData _getUserData;
  final SaveUserData _saveUserData;
  final LogOut _logOut;

  Future<void> _onStarted(AppStarted event, Emitter<AuthenticationState> emit) async {
    emit(AuthenticationLoading());
    final result = await _getUserData.getCurrentUser();
    emit(result.fold(
      (f) => AuthenticationFailure(failure: f),
      (user) => user == null ? AuthenticationUnAuthenticated() : AuthenticationAuthenticated(user: user),
    ));
  }

  Future<void> _onLoggedIn(LoggedIn event, Emitter<AuthenticationState> emit) async {
    final result = await _saveUserData.save(event.user);
    emit(result.fold(
      (f) => AuthenticationFailure(failure: f),
      (_) => AuthenticationAuthenticated(user: event.user),
    ));
  }

  Future<void> _onLoggedOut(LoggedOut event, Emitter<AuthenticationState> emit) async {
    await _logOut.deleteUser();
    emit(AuthenticationUnAuthenticated());
  }
}
