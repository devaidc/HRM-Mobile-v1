import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository authRepository;

  LoginUseCase(this.authRepository);

  Future<String> execute(String username, String password) async {
    return await authRepository.login(username, password);
  }
} 