// lib/features/auth/presentation/bloc/auth_event.dart
part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object> get props => [];
}

// Event saat aplikasi pertama kali dibuka
class AuthAppStarted extends AuthEvent {}

// Event saat tombol login ditekan
class AuthLoginRequested extends AuthEvent {
  final String username;
  final String password;
  const AuthLoginRequested({required this.username, required this.password});
}

// Event saat tombol register ditekan (DIPERBARUI)
class AuthRegisterRequested extends AuthEvent {
  final String username;
  final String email; // <-- TAMBAHKAN INI
  final String password;
  const AuthRegisterRequested({
    required this.username,
    required this.email, // <-- TAMBAHKAN INI
    required this.password,
  });
}

// Event saat tombol logout ditekan
class AuthLogoutRequested extends AuthEvent {}