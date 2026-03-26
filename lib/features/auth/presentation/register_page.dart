import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:mgmt_template/core/services/app_logger.dart';
import 'package:mgmt_template/core/theme/app_colors.dart';
import 'package:mgmt_template/l10n/app_localizations.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure1 = true;
  bool _obscure2 = true;
  bool _loading = false;
  String? _error;
  String? _success;

  String get _email {
    // Read directly from browser URL to avoid encoding issues
    return Uri.base.queryParameters['email'] ?? '';
  }

  String get _role {
    return Uri.base.queryParameters['role'] ?? '';
  }

  String _roleLabel(String role) => switch (role) {
        'investor' => 'Investor',
        'team' => 'Team',
        'advisor' => 'Advisor',
        'financial_advisor' => 'Financial Advisor',
        'auditor' => 'Auditor',
        'partner' => 'Partner',
        _ => role,
      };

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    final l = AppLocalizations.of(context)!;

    try {
      await Supabase.instance.client.auth.signUp(
        email: _email,
        password: _passwordController.text,
      );
      AppLogger.info('Registrazione completata: $_email', tag: 'Auth');
      if (mounted) {
        setState(() {
          _success = l.accountCreated;
          _loading = false;
        });
      }
    } on AuthException catch (e) {
      AppLogger.error(e, tag: 'Auth');
      if (mounted) {
        setState(() {
          _error = _translateError(e, l);
          _loading = false;
        });
      }
    } on Object catch (e, stack) {
      AppLogger.error(e, stack: stack, tag: 'Auth');
      if (mounted) {
        setState(() {
          _error = l.connectionError;
          _loading = false;
        });
      }
    }
  }

  String _translateError(AuthException e, AppLocalizations l) {
    final msg = e.message.toLowerCase();
    if (msg.contains('already registered') || msg.contains('already exists')) {
      return l.emailAlreadyRegistered;
    }
    if (msg.contains('weak password') || msg.contains('password')) {
      return l.passwordTooWeak;
    }
    return e.message;
  }

  @override
  Widget build(BuildContext context) {
    final email = _email;
    final role = _role;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.local_florist, size: 48, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Text(AppLocalizations.of(context)!.appTitle,
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary)),
                const SizedBox(height: 4),
                Text('Investor Relations Portal',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: AppColors.onSurfaceVariant)),
                const SizedBox(height: 40),

                if (_success != null) ...[
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          const Icon(Icons.check_circle_rounded, size: 64, color: Color(0xFF4CAF50)),
                          const SizedBox(height: 16),
                          Text(AppLocalizations.of(context)!.registrationComplete,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(AppLocalizations.of(context)!.registrationCompleteMessage,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: FilledButton(
                              onPressed: () => context.go('/login'),
                              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                              child: Text(AppLocalizations.of(context)!.goToLogin),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else ...[
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2D6A4F).withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFF2D6A4F).withValues(alpha: 0.15)),
                              ),
                              child: Column(
                                children: [
                                  const Icon(Icons.mail_rounded, size: 28, color: Color(0xFF2D6A4F)),
                                  const SizedBox(height: 8),
                                  Text(AppLocalizations.of(context)!.youveBeenInvited,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(fontWeight: FontWeight.w700, color: const Color(0xFF1B4332))),
                                  const SizedBox(height: 4),
                                  if (role.isNotEmpty)
                                    Container(
                                      margin: const EdgeInsets.only(top: 4),
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2D6A4F).withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text('Ruolo: ${_roleLabel(role)}',
                                          style: const TextStyle(
                                              fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF2D6A4F))),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Email (read-only)
                            TextFormField(
                              initialValue: email,
                              enabled: false,
                              decoration: InputDecoration(
                                labelText: AppLocalizations.of(context)!.email,
                                prefixIcon: const Icon(Icons.email_outlined),
                                border: const OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Password
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscure1,
                              decoration: InputDecoration(
                                labelText: AppLocalizations.of(context)!.password,
                                prefixIcon: const Icon(Icons.lock_outlined),
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  icon: Icon(_obscure1 ? Icons.visibility_off : Icons.visibility),
                                  onPressed: () => setState(() => _obscure1 = !_obscure1),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Inserisci una password';
                                if (v.length < 6) return 'Minimo 6 caratteri';
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Confirm password
                            TextFormField(
                              controller: _confirmController,
                              obscureText: _obscure2,
                              decoration: InputDecoration(
                                labelText: AppLocalizations.of(context)!.confirmPassword,
                                prefixIcon: const Icon(Icons.lock_outlined),
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  icon: Icon(_obscure2 ? Icons.visibility_off : Icons.visibility),
                                  onPressed: () => setState(() => _obscure2 = !_obscure2),
                                ),
                              ),
                              validator: (v) {
                                if (v != _passwordController.text) return 'Le password non coincidono';
                                return null;
                              },
                              onFieldSubmitted: (_) => _onSubmit(),
                            ),

                            if (_error != null) ...[
                              const SizedBox(height: 12),
                              Text(_error!, style: TextStyle(color: AppColors.error)),
                            ],

                            const SizedBox(height: 24),
                            SizedBox(
                              height: 48,
                              child: FilledButton(
                                onPressed: _loading ? null : _onSubmit,
                                style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                                child: _loading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                    : const Text('Crea Account'),
                              ),
                            ),

                            const SizedBox(height: 12),
                            Center(
                              child: TextButton(
                                onPressed: () => context.go('/login'),
                                child: const Text('Hai già un account? Accedi'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
