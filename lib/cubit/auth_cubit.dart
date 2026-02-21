import 'package:ecommerce503/repo/auth_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;

  AuthCubit({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository(),
        super(AuthInitial());

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (isClosed) return;
    emit(AuthLoading());
    try {
      final response = await _authRepository.register(
          name: name, email: email, password: password);
      if (isClosed) return;
      final data = response['data'];
      emit(AuthSuccess(
          token: data['token'], name: data['name'], email: data['email']));
    } catch (e) {
      if (isClosed) return;
      emit(AuthFailure(message: e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    if (isClosed) return;
    emit(AuthLoading());
    try {
      final response =
      await _authRepository.login(email: email, password: password);
      if (isClosed) return;
      final data = response['data'];
      emit(AuthSuccess(
          token: data['token'], name: data['name'], email: data['email']));
    } catch (e) {
      if (isClosed) return;
      emit(AuthFailure(message: e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> getProfile({required String token}) async {
    if (isClosed) return;
    emit(ProfileLoading());
    try {
      final response = await _authRepository.getProfile(token: token);
      if (isClosed) return;
      final profile = UserProfile.fromJson(response['data']);
      emit(ProfileLoaded(profile: profile));
    } catch (e) {
      if (isClosed) return;
      emit(ProfileFailure(
          message: e.toString().replaceAll('Exception: ', '')));
    }
  }

  void reset() => emit(AuthInitial());
}