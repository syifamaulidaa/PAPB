// lib/features/auth/presentation/bloc/auth_state.dart
part of 'auth_bloc.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object> get props => [];
}

class AuthInitial extends AuthState {} // State Awal (loading splash)

class AuthLoading extends AuthState {} // State saat proses login/register

class AuthAuthenticated extends AuthState { // State jika berhasil login
  final User user;
  const AuthAuthenticated({required this.user});
  
  // 💡 PERBAIKAN UTAMA: Tambahkan 'user' ke props!
  // Ini memberi tahu Bloc bahwa jika data user berubah, state ini BERBEDA
  // dan UI harus di-rebuild.
  @override
  List<Object> get props => [user];
}

class AuthUnauthenticated extends AuthState {} // State jika belum login

class AuthFailure extends AuthState { // State jika login/register gagal
  final String message;
  const AuthFailure({required this.message});
  
  @override
  List<Object> get props => [message];
}