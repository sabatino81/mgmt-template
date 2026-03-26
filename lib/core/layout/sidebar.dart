import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mgmt_template/core/config/config_providers.dart';
import 'package:mgmt_template/core/config/icon_resolver.dart';
import 'package:mgmt_template/core/config/models/branding_config.dart';
import 'package:mgmt_template/core/config/models/navigation_config.dart';
import 'package:mgmt_template/core/rbac/access_matrix.dart';
import 'package:mgmt_template/core/rbac/investor_phase.dart';
import 'package:mgmt_template/core/rbac/role_provider.dart';
import 'package:mgmt_template/l10n/app_localizations.dart';

class SidebarItem {
  const SidebarItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.route,
    this.children,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String route;
  final List<SidebarItem>? children;
}

class Sidebar extends ConsumerStatefulWidget {
  const Sidebar({super.key});

  // ══════════════════════════════════════════════════════════
  //  LABEL RESOLVER  (ARB keys are compile-time; this map
  //  bridges the YAML labelKey → AppLocalizations getter)
  // ══════════════════════════════════════════════════════════

  static final _labelMap = <String, String Function(AppLocalizations)>{
    'dashboard': (l) => l.dashboard,
    'sidebarOperativa': (l) => l.sidebarOperativa,
    'sidebarOrdini': (l) => l.sidebarOrdini,
    'sidebarFornitori': (l) => l.sidebarFornitori,
    'sidebarMagazzino': (l) => l.sidebarMagazzino,
    'sidebarLogistica': (l) => l.sidebarLogistica,
    'sidebarCrm': (l) => l.sidebarCrm,
    'sidebarD2c': (l) => l.sidebarD2c,
    'sidebarB2b': (l) => l.sidebarB2b,
    'sidebarPipeline': (l) => l.sidebarPipeline,
    'sidebarCrmInvestor': (l) => l.sidebarCrmInvestor,
    'sidebarPagamenti': (l) => l.sidebarPagamenti,
    'sidebarEntrate': (l) => l.sidebarEntrate,
    'sidebarUscite': (l) => l.sidebarUscite,
    'sidebarFatturazione': (l) => l.sidebarFatturazione,
    'sidebarRiconciliazione': (l) => l.sidebarRiconciliazione,
    'sidebarMarketing': (l) => l.sidebarMarketing,
    'sidebarCampagne': (l) => l.sidebarCampagne,
    'sidebarPartnership': (l) => l.sidebarPartnership,
    'sidebarContenuti': (l) => l.sidebarContenuti,
    'sidebarWaitlist': (l) => l.sidebarWaitlist,
    'sidebarComunicazioni': (l) => l.sidebarComunicazioni,
    'sidebarEmailMarketing': (l) => l.sidebarEmailMarketing,
    'sidebarNotifiche': (l) => l.sidebarNotifiche,
    'sidebarComInvestor': (l) => l.sidebarComInvestor,
    'sidebarBudget': (l) => l.sidebarBudget,
    'sidebarBusinessModel': (l) => l.sidebarBusinessModel,
    'sidebarCe': (l) => l.sidebarCe,
    'sidebarCashFlow': (l) => l.sidebarCashFlow,
    'sidebarSp': (l) => l.sidebarSp,
    'sidebarAssunzioni': (l) => l.sidebarAssunzioni,
    'sidebarMilestone': (l) => l.sidebarMilestone,
    'sidebarStrumenti': (l) => l.sidebarStrumenti,
    'sidebarBreakEven': (l) => l.sidebarBreakEven,
    'sidebarUnitEconomics': (l) => l.sidebarUnitEconomics,
    'sidebarCohort': (l) => l.sidebarCohort,
    'sidebarWaterfall': (l) => l.sidebarWaterfall,
    'sidebarSeedReadiness': (l) => l.sidebarSeedReadiness,
    'sidebarInvestor': (l) => l.sidebarInvestor,
    'sidebarPitchDeck': (l) => l.sidebarPitchDeck,
    'sidebarAnalisiDeal': (l) => l.sidebarAnalisiDeal,
    'sidebarDataRoom': (l) => l.sidebarDataRoom,
    'sidebarLegale': (l) => l.sidebarLegale,
    'sidebarFinanziario': (l) => l.sidebarFinanziario,
    'sidebarTeam': (l) => l.sidebarTeam,
    'sidebarProdotto': (l) => l.sidebarProdotto,
    'sidebarMercato': (l) => l.sidebarMercato,
    'sidebarTraction': (l) => l.sidebarTraction,
    'sidebarBoardReporting': (l) => l.sidebarBoardReporting,
    'sidebarMonthly': (l) => l.sidebarMonthly,
    'sidebarBoardPack': (l) => l.sidebarBoardPack,
    'sidebarAlert': (l) => l.sidebarAlert,
    'sidebarArchivio': (l) => l.sidebarArchivio,
    'sidebarComparables': (l) => l.sidebarComparables,
    'sidebarTimeline': (l) => l.sidebarTimeline,
    'sidebarSuccesso': (l) => l.sidebarSuccesso,
    'sidebarFallimento': (l) => l.sidebarFallimento,
    'sidebarMultipli': (l) => l.sidebarMultipli,
    'sidebarAnalytics': (l) => l.sidebarAnalytics,
    'sidebarAnalyticsPiattaforma': (l) => l.sidebarAnalyticsPiattaforma,
    'sidebarAnalyticsInvestor': (l) => l.sidebarAnalyticsInvestor,
    'sidebarReportGenerator': (l) => l.sidebarReportGenerator,
    'sidebarExport': (l) => l.sidebarExport,
    'sidebarImpostazioni': (l) => l.sidebarImpostazioni,
    'sidebarUtenti': (l) => l.sidebarUtenti,
    'sidebarBusinessLine': (l) => l.sidebarBusinessLine,
    'sidebarChiavi': (l) => l.sidebarChiavi,
    'sidebarLingua': (l) => l.sidebarLingua,
    'sidebarNotificheAlert': (l) => l.sidebarNotificheAlert,
    'sidebarIntegrazioni': (l) => l.sidebarIntegrazioni,
    'sidebarSistema': (l) => l.sidebarSistema,
    'sidebarBackup': (l) => l.sidebarBackup,
  };

  /// Resolve a labelKey from the YAML config to a localized string.
  static String _resolveLabel(String labelKey, AppLocalizations l) {
    final resolver = _labelMap[labelKey];
    if (resolver != null) return resolver(l);
    // Fallback: return the key itself (useful during development)
    return labelKey;
  }

  // ══════════════════════════════════════════════════════════
  //  CONFIG-DRIVEN MENU BUILDERS
  // ══════════════════════════════════════════════════════════

  /// Convert a [NavSection] tree into a [SidebarItem] tree.
  static SidebarItem _toSidebarItem(NavSection section, AppLocalizations l) {
    return SidebarItem(
      icon: IconResolver.resolve(section.icon),
      activeIcon: IconResolver.resolve(section.activeIcon),
      label: _resolveLabel(section.labelKey, l),
      route: section.route,
      children: section.children
          ?.map((child) => _toSidebarItem(child, l))
          .toList(),
    );
  }

  /// Build the main navigation menu from [NavigationConfig].
  static List<SidebarItem> buildMenu(NavigationConfig nav, AppLocalizations l) {
    return nav.sections.map((s) => _toSidebarItem(s, l)).toList();
  }

  /// Build the settings item from [NavigationConfig].
  static SidebarItem buildSettings(NavigationConfig nav, AppLocalizations l) {
    return _toSidebarItem(nav.settings, l);
  }

  /// Flat lookup: returns the [SidebarItem] whose route matches [path].
  static SidebarItem? findByRoute(String path, NavigationConfig nav, AppLocalizations l) {
    final menu = buildMenu(nav, l);
    final settings = buildSettings(nav, l);

    SidebarItem? _search(List<SidebarItem> items) {
      for (final item in items) {
        if (item.children != null) {
          final found = _search(item.children!);
          if (found != null) return found;
        }
        if (item.route == path) return item;
      }
      return null;
    }

    final exact = _search(menu);
    if (exact != null) return exact;
    final exactImp = _search([settings]);
    if (exactImp != null) return exactImp;

    SidebarItem? best;
    void _prefix(List<SidebarItem> items) {
      for (final item in items) {
        if (path.startsWith(item.route) && item.route != '/home') {
          if (best == null || item.route.length > best!.route.length) {
            best = item;
          }
        }
        if (item.children != null) _prefix(item.children!);
      }
    }
    _prefix(menu);
    _prefix([settings]);
    return best;
  }

  @override
  ConsumerState<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends ConsumerState<Sidebar> {
  // Track expanded groups by route (stable across language changes)
  final Set<String> _expandedGroups = {};

  // ══════════════════════════════════════════════════════════
  //  ROLE FILTERING
  // ══════════════════════════════════════════════════════════

  static List<SidebarItem> _filterItems(List<SidebarItem> items, String role, [InvestorPhase? phase]) {
    return items.where((item) {
      return AccessMatrix.isVisible(role, item.route, phase);
    }).map((item) {
      if (item.children == null) return item;
      final filtered = _filterItems(item.children!, role, phase);
      return SidebarItem(
        icon: item.icon,
        activeIcon: item.activeIcon,
        label: item.label,
        route: item.route,
        children: filtered.isEmpty ? null : filtered,
      );
    }).toList();
  }

  // ══════════════════════════════════════════════════════════
  //  HELPERS
  // ══════════════════════════════════════════════════════════

  String _getCurrentRoute(BuildContext context) {
    return GoRouterState.of(context).matchedLocation;
  }

  bool _isRouteSelected(String route, String currentRoute) {
    if (route == currentRoute) return true;
    if (currentRoute.startsWith(route) && route != '/home') return true;
    return false;
  }

  bool _hasMatchingChildRoute(SidebarItem item, String currentRoute) {
    if (item.children == null) return false;
    for (final child in item.children!) {
      if (_isRouteSelected(child.route, currentRoute)) return true;
      if (_hasMatchingChildRoute(child, currentRoute)) return true;
    }
    return false;
  }

  // ══════════════════════════════════════════════════════════
  //  BUILD
  // ══════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final currentRoute = _getCurrentRoute(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accessAsync = ref.watch(userAccessProvider);
    final l = AppLocalizations.of(context)!;

    // Config-driven: read navigation and branding from providers
    final nav = ref.watch(navigationProvider);
    final branding = ref.watch(brandingProvider);

    final menuItems = Sidebar.buildMenu(nav, l);
    final settingsItem = Sidebar.buildSettings(nav, l);

    // Determine visible items based on role + investor phase
    final access = accessAsync.whenOrNull(data: (a) => a) ?? const UserAccess(role: 'admin');
    final role = access.role;
    final phase = access.phase;
    final visibleItems = _filterItems(menuItems, role, phase);
    final visibleImpostazioni = _filterItems([settingsItem], role, phase);

    return Container(
      width: 240,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [branding.colors.sidebarGradientStart, branding.colors.sidebarGradientEnd]
              : [branding.colors.sidebarGradientStart, branding.colors.sidebarGradientEnd],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: branding.colors.sidebarGradientEnd.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(4, 0),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Brand header (54px to align with header bar)
          _BrandHeader(branding: branding),

          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            color: Colors.white.withValues(alpha: 0.2),
          ),

          const SizedBox(height: 10),

          // Nav items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ...visibleItems.map((item) => _buildNavItem(
                    context, item, currentRoute, menuItems, settingsItem, branding)),

                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Container(
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0),
                          Colors.white.withValues(alpha: 0.1),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ...visibleImpostazioni.map((item) => _buildNavItem(
                    context, item, currentRoute, menuItems, settingsItem, branding)),
              ],
            ),
          ),

          // Footer
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'v${branding.appVersion}',
              style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.4)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    SidebarItem item,
    String currentRoute,
    List<SidebarItem> allMenuItems,
    SidebarItem settingsItem,
    BrandingConfig branding, {
    int depth = 0,
  }) {
    final hasChildren = item.children != null && item.children!.isNotEmpty;
    final isSelected = _isRouteSelected(item.route, currentRoute);
    final isGroupExpanded = _expandedGroups.contains(item.route) ||
        _hasMatchingChildRoute(item, currentRoute);

    if (!hasChildren) {
      return _SidebarNavItem(
        icon: item.icon,
        activeIcon: item.activeIcon,
        label: item.label,
        isSelected: isSelected,
        onTap: () => context.go(item.route),
        depth: depth,
        indicatorColor: branding.colors.secondary,
      );
    }

    return Column(
      children: [
        _SidebarGroupItem(
          icon: item.icon,
          activeIcon: item.activeIcon,
          label: item.label,
          isExpanded: isGroupExpanded,
          isActive: _hasMatchingChildRoute(item, currentRoute),
          onTap: () {
            setState(() {
              if (_expandedGroups.contains(item.route)) {
                _expandedGroups.remove(item.route);
              } else {
                if (depth == 0) {
                  final topRoutes = allMenuItems
                      .where((m) => m.children != null && m.children!.isNotEmpty)
                      .map((m) => m.route)
                      .toSet()
                    ..add(settingsItem.route);
                  _expandedGroups.removeAll(topRoutes);
                }
                _expandedGroups.add(item.route);
              }
            });
          },
          depth: depth,
        ),
        if (isGroupExpanded)
          ...item.children!.map((child) => _buildNavItem(
                context,
                child,
                currentRoute,
                allMenuItems,
                settingsItem,
                branding,
                depth: depth + 1,
              )),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════
//  BRAND HEADER
// ══════════════════════════════════════════════════════════

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.branding});
  final BrandingConfig branding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: branding.brandIconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Icon(
                IconResolver.resolve(branding.brandIcon),
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  branding.appName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                Text(
                  branding.appShortName,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: branding.brandAccent,
                    letterSpacing: 3,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════
//  NAV ITEM WIDGETS
// ══════════════════════════════════════════════════════════

class _SidebarNavItem extends StatefulWidget {
  const _SidebarNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.depth = 0,
    required this.indicatorColor,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final int depth;
  final Color indicatorColor;

  @override
  State<_SidebarNavItem> createState() => _SidebarNavItemState();
}

class _SidebarNavItemState extends State<_SidebarNavItem> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final isActive = widget.isSelected;
    final isHover = _hovering && !isActive;
    final leftPad = 12.0 + (widget.depth * 16.0);

    const activeColor = Colors.white;
    final inactiveColor = Colors.white.withValues(alpha: 0.65);
    final indicatorColor = widget.indicatorColor;

    return Padding(
      padding: EdgeInsets.only(left: leftPad, right: 12, top: 2, bottom: 2),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovering = true),
        onExit: (_) => setState(() => _hovering = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: isActive
                  ? Colors.white.withValues(alpha: 0.12)
                  : isHover
                      ? Colors.white.withValues(alpha: 0.06)
                      : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: isActive
                  ? Border.all(color: Colors.white.withValues(alpha: 0.15))
                  : null,
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 3,
                  height: isActive ? 20 : 0,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: indicatorColor,
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: isActive
                        ? [BoxShadow(color: indicatorColor.withValues(alpha: 0.5), blurRadius: 6)]
                        : [],
                  ),
                ),
                Icon(
                  isActive ? widget.activeIcon : widget.icon,
                  color: isActive ? activeColor : inactiveColor,
                  size: widget.depth > 0 ? 18 : 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: widget.depth > 0 ? 13 : 14,
                      fontWeight: isActive ? FontWeight.w800 : FontWeight.w700,
                      color: isActive ? activeColor : inactiveColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarGroupItem extends StatefulWidget {
  const _SidebarGroupItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isExpanded,
    required this.isActive,
    required this.onTap,
    this.depth = 0,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isExpanded;
  final bool isActive;
  final VoidCallback onTap;
  final int depth;

  @override
  State<_SidebarGroupItem> createState() => _SidebarGroupItemState();
}

class _SidebarGroupItemState extends State<_SidebarGroupItem> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final isHover = _hovering;
    final leftPad = 12.0 + (widget.depth * 16.0);

    const activeColor = Colors.white;
    final inactiveColor = Colors.white.withValues(alpha: 0.65);

    return Padding(
      padding: EdgeInsets.only(left: leftPad, right: 12, top: 2, bottom: 2),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovering = true),
        onExit: (_) => setState(() => _hovering = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: isHover
                  ? Colors.white.withValues(alpha: 0.06)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const SizedBox(width: 15),
                Icon(
                  widget.isActive ? widget.activeIcon : widget.icon,
                  color: widget.isActive ? activeColor : inactiveColor,
                  size: widget.depth > 0 ? 18 : 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: widget.depth > 0 ? 13 : 14,
                      fontWeight: widget.isActive ? FontWeight.w800 : FontWeight.w700,
                      color: widget.isActive ? activeColor : inactiveColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                AnimatedRotation(
                  turns: widget.isExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.expand_more_rounded,
                    size: 18,
                    color: Colors.white.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
