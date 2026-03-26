import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:mgmt_template/l10n/app_localizations.dart';
import 'package:mgmt_template/core/config/config_providers.dart';
import 'package:mgmt_template/core/config/icon_resolver.dart';
import 'package:mgmt_template/core/config/models/navigation_config.dart';
import 'package:mgmt_template/core/layout/admin_layout.dart';
import 'package:mgmt_template/core/rbac/access_level.dart';
import 'package:mgmt_template/core/rbac/access_matrix.dart';
import 'package:mgmt_template/core/rbac/area_management_page.dart';
import 'package:mgmt_template/core/rbac/investor_phase.dart';
import 'package:mgmt_template/core/rbac/role_provider.dart';
import 'package:mgmt_template/core/rbac/section_metadata.dart';
import 'package:mgmt_template/core/router/page_registry.dart';
import 'package:mgmt_template/core/widgets/placeholder_page.dart';
import 'package:mgmt_template/features/auth/presentation/access_revoked_page.dart';
import 'package:mgmt_template/features/auth/presentation/login_page.dart';
import 'package:mgmt_template/features/auth/presentation/register_page.dart';
import 'package:mgmt_template/features/simulatore/presentation/configurazione_deal_page.dart';
import 'package:mgmt_template/features/simulatore/presentation/esporta_confronta_page.dart';
import 'package:mgmt_template/features/simulatore/presentation/le_mie_simulazioni_page.dart';
import 'package:mgmt_template/features/simulatore/presentation/panoramica_deal_page.dart';
import 'package:mgmt_template/features/simulatore/presentation/simulatore_landing_page.dart';
import 'package:mgmt_template/features/deal_cards/presentation/cards_board_wrapper.dart';
import 'package:mgmt_template/features/budget/presentation/assunzioni_page.dart';
import 'package:mgmt_template/features/budget/presentation/stress_test_page.dart';
import 'package:mgmt_template/features/budget/presentation/fase0_page.dart';
import 'package:mgmt_template/features/esg_impact/presentation/esg_impact_page.dart';
import 'package:mgmt_template/features/splash/presentation/splash_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

/// Riverpod provider that builds the [GoRouter] from [NavigationConfig].
final appRouterProvider = Provider<GoRouter>((ref) {
  final nav = ref.watch(navigationProvider);
  return _buildRouter(nav);
});

/// Build a [GoRouter] driven by the navigation config.
GoRouter _buildRouter(NavigationConfig nav) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: Uri.base.path == '/' ? '/splash' : Uri.base.toString().replaceFirst(Uri.base.origin, ''),
    redirect: (context, state) {
      final loggedIn = Supabase.instance.client.auth.currentUser != null;
      final path = state.matchedLocation;
      // Public routes — no auth required
      if (path == '/splash' || path == '/login' || path == '/access-revoked' || path == '/registrazione') {
        if (loggedIn && path == '/login') return '/home';
        return null;
      }
      if (!loggedIn) return '/login';
      return null;
    },
    errorPageBuilder: (context, state) => NoTransitionPage(
      child: AdminLayout(
        child: PlaceholderPage(
          title: AppLocalizations.of(context)!.sectionUnderConstruction,
          icon: Icons.construction,
          subtitle: state.uri.toString(),
        ),
      ),
    ),
    routes: [
      // ── Static auth routes ──
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => const NoTransitionPage(child: SplashPage()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => const NoTransitionPage(child: LoginPage()),
      ),
      GoRoute(
        path: '/access-revoked',
        pageBuilder: (context, state) => const NoTransitionPage(child: AccessRevokedPage()),
      ),
      GoRoute(
        path: '/registrazione',
        pageBuilder: (context, state) => const NoTransitionPage(child: RegisterPage()),
      ),

      // ── Shell route with RBAC guard ──
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return AdminLayout(
            child: Consumer(
              builder: (ctx, ref, _) {
                final accessAsync = ref.watch(userAccessProvider);
                final userAccess = accessAsync.whenOrNull(data: (a) => a)
                    ?? const UserAccess(role: 'admin');
                final route = state.matchedLocation;

                // Closed investor: show access-revoked page
                if (userAccess.role == AppRole.investor &&
                    userAccess.phase == InvestorPhase.closed) {
                  return const AccessRevokedPage();
                }

                final access = AccessMatrix.accessFor(
                  userAccess.role, route, userAccess.phase);

                if (access == AccessLevel.blocked) {
                  return AreaManagementPage(meta: SectionMeta.forRoute(route));
                }
                if (access == AccessLevel.hidden) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (ctx.mounted) GoRouter.of(ctx).go('/home');
                  });
                  return const SizedBox.shrink();
                }
                return child;
              },
            ),
          );
        },
        routes: [
          // ── Config-driven routes from NavigationConfig ──
          ..._buildConfigRoutes(nav),

          // ══════════════════════════════════════════
          //  EXTRA ROUTES (not in sidebar config)
          // ══════════════════════════════════════════

          // Budget sub-routes not in sidebar
          GoRoute(
            path: '/budget/fase0',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: Fase0Page(),
            ),
          ),
          GoRoute(
            path: '/budget/assunzioni/ricavo',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AssunzioniPage(),
            ),
          ),
          GoRoute(
            path: '/budget/assunzioni/costo',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AssunzioniPage(),
            ),
          ),
          GoRoute(
            path: '/budget/assunzioni/stress-test',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: StressTestPage(),
            ),
          ),
          _placeholder('/budget/assunzioni/bridge', 'Bridge to Seed', Icons.rocket_launch, 'Percorso verso il seed round'),
          _placeholder('/budget/business-line', 'Business Line', Icons.category, 'Configurazione linee di business'),
          _placeholder('/budget/business-line/config', 'Configurazione Linee', Icons.settings, 'Setup e parametri business line'),
          _placeholder('/budget/business-line/chiavi', 'Chiavi di Ripartizione', Icons.percent, 'Criteri allocazione costi e ricavi'),

          // Simulatore routes
          GoRoute(path: '/simulatore', pageBuilder: (context, state) => const NoTransitionPage(child: SimulatoreLandingPage())),
          GoRoute(path: '/simulatore/deal', pageBuilder: (context, state) => const NoTransitionPage(child: ConfigurazioneDealPage())),
          GoRoute(path: '/simulatore/esporta', pageBuilder: (context, state) => const NoTransitionPage(child: EsportaConfrontaPage())),
          GoRoute(path: '/simulatore/le-mie', pageBuilder: (context, state) => const NoTransitionPage(child: LeMieSimulazioniPage())),
          GoRoute(path: '/simulatore/panoramica', pageBuilder: (context, state) => const NoTransitionPage(child: PanoramicaDealPage())),
          GoRoute(path: '/simulatore/configurazioni', pageBuilder: (context, state) => const NoTransitionPage(child: CardsBoardWrapper())),

          // ESG Impact extra routes
          GoRoute(path: '/esg-impact', pageBuilder: (context, state) => const NoTransitionPage(child: EsgImpactPage())),
          _placeholder('/esg-impact/dashboard', 'Dashboard Impatto', Icons.dashboard, 'Metriche impatto ESG'),
          _placeholder('/esg-impact/personale', 'Il Tuo Impatto', Icons.person_pin, 'Impatto personalizzato dell\'investitore'),
          _placeholder('/esg-impact/comparables', 'Comparables Impact', Icons.compare_arrows, 'Confronto impatto con benchmark'),
        ],
      ),
    ],
  );
}

// ══════════════════════════════════════════════════════════
//  CONFIG → GoRoute GENERATION
// ══════════════════════════════════════════════════════════

/// Recursively collect all [NavSection]s that have a `page` value and
/// generate a flat list of [GoRoute]s for each.
List<GoRoute> _buildConfigRoutes(NavigationConfig nav) {
  final routes = <GoRoute>[];
  final visitedRoutes = <String>{};

  void collect(List<NavSection> sections) {
    for (final section in sections) {
      // Only create a route if the section has a page key and we haven't
      // already registered this route path (avoid duplicates).
      if (section.page != null && visitedRoutes.add(section.route)) {
        routes.add(_routeForSection(section));
      }
      if (section.children != null) {
        collect(section.children!);
      }
    }
  }

  collect(nav.sections);
  // Also collect the settings section and its children
  if (nav.settings.page != null && visitedRoutes.add(nav.settings.route)) {
    routes.add(_routeForSection(nav.settings));
  }
  if (nav.settings.children != null) {
    collect(nav.settings.children!);
  }

  return routes;
}

/// Create a single [GoRoute] for a [NavSection].
GoRoute _routeForSection(NavSection section) {
  final pageKey = section.page!;

  // Special case: trattative_router is a role-based widget
  if (pageKey == 'trattative_router') {
    return GoRoute(
      path: section.route,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: _TrattativeRouter(),
      ),
    );
  }

  // Placeholder pages
  if (pageKey == 'placeholder') {
    return _placeholder(
      section.route,
      section.placeholderTitle ?? section.id,
      section.placeholderIcon != null
          ? IconResolver.resolve(section.placeholderIcon!)
          : IconResolver.resolve(section.icon),
      section.placeholderSubtitle,
      section.placeholderBanner,
    );
  }

  // Registry-based pages (real compiled widgets)
  final widget = PageRegistry.build(pageKey);
  if (widget != null) {
    return GoRoute(
      path: section.route,
      pageBuilder: (context, state) => NoTransitionPage(
        child: widget,
      ),
    );
  }

  // Fallback: placeholder for unknown page keys
  return _placeholder(
    section.route,
    section.placeholderTitle ?? pageKey,
    section.placeholderIcon != null
        ? IconResolver.resolve(section.placeholderIcon!)
        : Icons.construction,
    section.placeholderSubtitle,
    section.placeholderBanner,
  );
}

/// Helper to create a placeholder route.
GoRoute _placeholder(String path, String title, IconData icon, [String? subtitle, String? banner]) {
  return GoRoute(
    path: path,
    pageBuilder: (context, state) => NoTransitionPage(
      child: PlaceholderPage(title: title, icon: icon, subtitle: subtitle, banner: banner),
    ),
  );
}

/// Routes `/trattative` to the correct page based on user role:
/// - Admin -> PanoramicaDealPage (all investors' deals)
/// - Everyone else -> LeMieSimulazioniPage (own deals only)
class _TrattativeRouter extends ConsumerWidget {
  const _TrattativeRouter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accessAsync = ref.watch(userAccessProvider);
    return accessAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const LeMieSimulazioniPage(),
      data: (access) {
        if (access.role == AppRole.admin) {
          return const PanoramicaDealPage();
        }
        return const LeMieSimulazioniPage();
      },
    );
  }
}
