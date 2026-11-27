import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthInitial());

  Future<void> login(
      String email,
      String password,
      ) async {
    if (state is AuthLoading) return;

    emit(const AuthLoading());

    await Future.delayed(
      const Duration(seconds: 2),
    );

    if (isClosed) return;

    if (email == 'student@narxoz.kz' &&
        password == '123456') {
      emit(
        AuthSuccess('Student', email),
      );
    } else {
      emit(
        const AuthError(
          'Invalid email or password!',
        ),
      );
    }
  }
}
