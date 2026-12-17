import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class WatchAuthState {
  const WatchAuthState(this._repository);
  final AuthRepository _repository;

  Stream<AppUser?> call() => _repository.authStateChanges();
}

class SignIn {
  const SignIn(this._repository);
  final AuthRepository _repository;

  Future<void> call({required String email, required String password}) =>
      _repository.signIn(email: email, password: password);
}

class Register {
  const Register(this._repository);
  final AuthRepository _repository;

  Future<void> call({required String email, required String password}) =>
      _repository.register(email: email, password: password);
}

class SignOut {
  const SignOut(this._repository);
  final AuthRepository _repository;

  Future<void> call() => _repository.signOut();
}
