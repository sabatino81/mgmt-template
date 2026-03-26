import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:mgmt_template/core/services/app_logger.dart';

class AuthState {
  const AuthState({this.user, this.isLoading = false});
  final User? user;
  final bool isLoading;
  bool get isLoggedIn => user != null;
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        AppLogger.info('Sessione esistente: ${user.email}', tag: 'Auth');
      }
      return AuthState(user: user);
    } on Object catch (e, stack) {
      AppLogger.error(e, stack: stack, tag: 'Auth');
      return const AuthState();
    }
  }

  Future<void> signIn(String email, String password) async {
    state = const AuthState(isLoading: true);
    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      AppLogger.info('Login riuscito: $email', tag: 'Auth');
      state = AuthState(user: response.user);
    } on AuthException catch (e) {
      AppLogger.error(e, tag: 'Auth');
      state = const AuthState();
      throw _translateAuthError(e);
    } on Object catch (e, stack) {
      AppLogger.error(e, stack: stack, tag: 'Auth');
      state = const AuthState();
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      await Supabase.instance.client.auth.signOut();
      AppLogger.info('Logout eseguito', tag: 'Auth');
    } on Object catch (e, stack) {
      AppLogger.error(e, stack: stack, tag: 'Auth');
    }
    state = const AuthState();
  }

  static String _translateAuthError(AuthException e) {
    final msg = e.message.toLowerCase();
    if (msg.contains('invalid login credentials') || msg.contains('invalid_credentials')) {
      return 'Email o password non corretti';
    }
    if (msg.contains('email not confirmed')) {
      return 'Email non confermata. Controlla la posta.';
    }
    if (msg.contains('too many requests')) {
      return 'Troppi tentativi. Riprova tra qualche minuto.';
    }
    return e.message;
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
