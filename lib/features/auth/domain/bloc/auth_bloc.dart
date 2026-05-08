import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ─── Events ────────────────────────────────────────────────────────────────────
abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {}

class SignInRequested extends AuthEvent {
  final String email;
  final String password;
  SignInRequested(this.email, this.password);
  @override
  List<Object?> get props => [email, password];
}

class SignUpRequested extends AuthEvent {
  final String name;
  final String email;
  final String password;
  SignUpRequested(this.name, this.email, this.password);
  @override
  List<Object?> get props => [name, email, password];
}

class SignOutRequested extends AuthEvent {}

// ─── States ────────────────────────────────────────────────────────────────────
abstract class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthAuthenticated extends AuthState {
  final String userId;
  final String name;
  AuthAuthenticated(this.userId, this.name);
  @override
  List<Object?> get props => [userId, name];
}
class AuthUnauthenticated extends AuthState {}
class AuthFailure extends AuthState {
  final String message;
  AuthFailure(this.message);
  @override
  List<Object?> get props => [message];
}

// ─── BLoC ─────────────────────────────────────────────────────────────────────
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthInitial()) {
    on<AuthCheckRequested>(_onCheck);
    on<SignInRequested>(_onSignIn);
    on<SignUpRequested>(_onSignUp);
    on<SignOutRequested>(_onSignOut);
  }

  Future<void> _onCheck(AuthCheckRequested e, Emitter<AuthState> emit) async {
  emit(AuthLoading());
  final session = Supabase.instance.client.auth.currentSession;
  if (session != null) {
    final user = session.user;
    emit(AuthAuthenticated(user.id, user.email ?? ''));
  } else {
    emit(AuthUnauthenticated());
  }
}

Future<void> _onSignIn(SignInRequested e, Emitter<AuthState> emit) async {
  emit(AuthLoading());
  try {
    final res = await Supabase.instance.client.auth.signInWithPassword(
      email: e.email,
      password: e.password,
    );
    final user = res.user!;
    emit(AuthAuthenticated(user.id, user.email ?? ''));
  } catch (err) {
    emit(AuthFailure(err.toString()));
  }
}


 Future<void> _onSignUp(SignUpRequested e, Emitter<AuthState> emit) async {
  emit(AuthLoading());
  try {
    final res = await Supabase.instance.client.auth.signUp(
      email: e.email,
      password: e.password,
      data: {'name': e.name},
    );
    final user = res.user!;
    await Supabase.instance.client.from('profiles').upsert({
      'id': user.id,
      'name': e.name,
    });
    emit(AuthAuthenticated(user.id, e.name));
  } catch (err) {
    emit(AuthFailure(err.toString()));
  }
}


 Future<void> _onSignOut(SignOutRequested e, Emitter<AuthState> emit) async {
  await Supabase.instance.client.auth.signOut();
  emit(AuthUnauthenticated());
}

}
