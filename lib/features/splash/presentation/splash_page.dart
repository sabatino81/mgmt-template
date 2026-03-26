import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mgmt_template/core/rbac/access_level.dart';
import 'package:mgmt_template/core/rbac/investor_phase.dart';
import 'package:mgmt_template/core/rbac/role_provider.dart';
import 'package:mgmt_template/core/services/app_logger.dart';
import 'package:mgmt_template/core/theme/app_colors.dart';
import 'package:mgmt_template/providers/auth_provider.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    // Short delay for branding
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;

    final auth = ref.read(authProvider);
    if (auth.isLoggedIn) {
      // Check investor phase for special redirects
      final access = await ref.read(userAccessProvider.future);
      if (!mounted) return;
      if (access.role == AppRole.investor && access.phase != null) {
        if (access.phase == InvestorPhase.closed) {
          AppLogger.info('Investor chiuso, redirect a /access-revoked', tag: 'Splash');
          context.go('/access-revoked');
          return;
        }
        if (access.phase == InvestorPhase.preNda) {
          AppLogger.info('Investor pre-NDA, redirect a /home', tag: 'Splash');
          context.go('/home');
          return;
        }
      }
      AppLogger.info('Sessione attiva, redirect a /home', tag: 'Splash');
      context.go('/home');
    } else {
      AppLogger.info('Nessuna sessione, redirect a /login', tag: 'Splash');
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                Icons.local_florist,
                size: 56,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'MGMT',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Investor Relations Portal',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.white70,
                  ),
            ),
            const SizedBox(height: 48),
            const SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
