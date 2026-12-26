import 'package:expenses_app/core/failure/failures.dart';
import 'package:expenses_app/domain/usecases/authentication/login_by_email.dart';
import 'package:expenses_app/presenter/blocs/auth/authentication_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginButtonPressed {
  LoginButtonPressed({required this.email, required this.password});
  final String email;
  final String password;
}

sealed class LoginState {}

class LoginInitial extends LoginState {}

class LoginLoading extends LoginState {}

class LoginSucceeded extends LoginState {}

class LoginFailure extends LoginState {
  LoginFailure({required this.failure, required this.attempt});
  final AppFailure failure;

  /// Grows with every failed try, so the form can shake again.
  final int attempt;
}

class LoginBloc extends Bloc<LoginButtonPressed, LoginState> {
  LoginBloc(this._loginByEmail, this._authenticationBloc) : super(LoginInitial()) {
    on<LoginButtonPressed>(_onPressed);
  }

  final LoginByEmail _loginByEmail;
  final AuthenticationBloc _authenticationBloc;
  int _attempts = 0;

  Future<void> _onPressed(LoginButtonPressed event, Emitter<LoginState> emit) async {
    emit(LoginLoading());
    final result = await _loginByEmail.loginUser(email: event.email.trim(), password: event.password);
    result.fold(
      (f) => emit(LoginFailure(failure: f, attempt: ++_attempts)),
      (user) {
        emit(LoginSucceeded());
        _authenticationBloc.add(LoggedIn(user: user));
      },
    );
  }
}
