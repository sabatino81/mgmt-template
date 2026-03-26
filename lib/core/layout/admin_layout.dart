import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mgmt_template/core/layout/admin_content_background.dart';
import 'package:mgmt_template/core/config/config_providers.dart';
import 'package:mgmt_template/core/layout/sidebar.dart';
import 'package:mgmt_template/core/layout/top_app_bar.dart';
import 'package:mgmt_template/features/chat/presentation/chat_panel.dart';
import 'package:mgmt_template/features/chat/providers/chat_providers.dart';
import 'package:mgmt_template/features/budget/presentation/what_if_dialog.dart';
import 'package:mgmt_template/features/deal_notes/presentation/notes_panel.dart';
import 'package:mgmt_template/features/deal_notes/providers/deal_notes_providers.dart';
import 'package:mgmt_template/core/services/excel_export_service.dart';
import 'package:mgmt_template/features/budget/providers/budget_providers.dart';
import 'package:mgmt_template/l10n/app_localizations.dart';
import 'package:mgmt_template/providers/immersive_mode_provider.dart';
import 'package:mgmt_template/providers/page_action_bar_provider.dart';

class AdminLayout extends ConsumerWidget {
  const AdminLayout({required this.child, super.key});

  final Widget child;

  static const double _gap = 6.0;
  static const double _sidebarWidth = 240.0;
  static const double _chatPanelWidth = 360.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final customActionBar = ref.watch(pageActionBarProvider).actionBar;
    final chatOpen = ref.watch(chatPanelOpenProvider);
    final notesOpen = ref.watch(notesPanelOpenProvider);
    final bool immersive = ref.watch(immersiveModeProvider);
    final route = GoRouterState.of(context).matchedLocation;
    final isCePage = route == '/budget/ce';
    // Only show custom action bar on the route that set it
    final actionBar = (route.startsWith('/trattative') || route.startsWith('/simulatore/deal'))
        ? customActionBar
        : null;

    const dur = Duration(milliseconds: 350);
    const curve = Curves.easeInOutCubic;
    final sidebarW = immersive ? 0.0 : _sidebarWidth;
    final left2 = _gap + sidebarW + (immersive ? 0 : _gap);

    return Scaffold(
      floatingActionButton:
          isCePage ? const BudgetWhatIfFab() : null,
      body: Stack(
        children: [
          // Sidebar — animated width
          AnimatedPositioned(
            duration: dur,
            curve: curve,
            left: immersive ? -_sidebarWidth : _gap,
            top: _gap,
            bottom: _gap,
            width: _sidebarWidth,
            child: AnimatedOpacity(
              duration: dur,
              opacity: immersive ? 0.0 : 1.0,
              child: const Sidebar(),
            ),
          ),

          // Header + ActionBar + Content — column layout for dynamic height
          AnimatedPositioned(
            duration: dur,
            curve: curve,
            left: immersive ? _gap : left2,
            top: _gap,
            right: _gap,
            bottom: _gap,
            child: Column(
              children: [
                // Unified header (animated)
                AnimatedCrossFade(
                  duration: dur,
                  crossFadeState: immersive ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                  firstChild: _UnifiedHeader(actionBar: actionBar, isDark: isDark),
                  secondChild: const SizedBox(width: double.infinity, height: 0),
                  sizeCurve: curve,
                ),
                SizedBox(height: immersive ? 0 : _gap),
                // Content area
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(immersive ? 12 : 20),
                    child: Stack(
                      children: [
                        AdminContentBackground(isDark: isDark),
                        child,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Chat panel — overlay on right side
          if (chatOpen)
            Positioned(
              right: _gap,
              top: _gap,
              bottom: _gap,
              width: _chatPanelWidth,
              child: const ChatPanel(),
            ),

          // Notes panel — overlay on right side (offset if chat is also open)
          if (notesOpen)
            Positioned(
              right: chatOpen ? _gap + _chatPanelWidth + _gap : _gap,
              top: _gap,
              bottom: _gap,
              width: _chatPanelWidth,
              child: const NotesPanel(),
            ),

          // Decorative stripe band across top
          if (!isDark && !immersive)
            Positioned(
              top: _gap,
              left: 0,
              right: 0,
              height: 54,
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _HazardStripePainter(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _UnifiedHeader extends StatelessWidget {
  const _UnifiedHeader({required this.actionBar, required this.isDark});
  final Widget? actionBar;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: isDark
            ? null
            : const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xFF2D6A4F), Color(0xFF245A42)],
              ),
        color: isDark ? Colors.white.withValues(alpha: 0.06) : null,
        borderRadius: BorderRadius.circular(20),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF1B4332).withValues(alpha: 0.3),
                  blurRadius: 20,
                ),
              ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AdminTopAppBar(embedded: true),
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            color: Colors.white.withValues(alpha: 0.15),
          ),
          actionBar ?? _DefaultActionBar(isDark: isDark),
        ],
      ),
    );
  }
}

class _DefaultActionBar extends ConsumerWidget {
  const _DefaultActionBar({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final route = GoRouterState.of(context).matchedLocation;
    final l = AppLocalizations.of(context)!;
    final nav = ref.watch(navigationProvider);
    final item = Sidebar.findByRoute(route, nav, l);

    final icon = item?.activeIcon ?? Icons.home_rounded;
    final label = item?.label ?? 'Home';

    final isBusinessModel = route == '/budget/business-model';
    final isContoEconomico = route == '/budget/ce';
    final isCashFlow = route == '/budget/dashboard';
    final isSP = route == '/budget/sp';
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 8),
      child: Row(
        children: [
          Icon(
            icon,
            color: isDark
                ? Colors.white70
                : Colors.white.withValues(alpha: 0.85),
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: isDark
                  ? Colors.white70
                  : Colors.white.withValues(alpha: 0.9),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          if (isBusinessModel)
            _ActionBarButton(
              icon: Icons.download_rounded,
              label: l.exportExcel,
              isDark: isDark,
              onTap: BusinessModelExcelExport.export,
            ),
          if (isContoEconomico)
            _ActionBarButton(
              icon: Icons.download_rounded,
              label: l.exportCeExcel,
              isDark: isDark,
              onTap: () {
                final companyId = ref.read(companyBudgetIdProvider);
                final entriesAsync =
                    ref.read(budgetEntriesProvider(companyId));
                final entries = entriesAsync.whenOrNull(data: (d) => d);
                if (entries == null || entries.isEmpty) return;
                CeExcelExport.export(
                  entries
                      .map((e) => (
                            month: e.month,
                            category: e.category,
                            subcategory: e.subcategory,
                            budgetAmount: e.budgetAmount,
                          ))
                      .toList(),
                );
              },
            ),
          if (isCashFlow)
            _ActionBarButton(
              icon: Icons.download_rounded,
              label: l.exportExcel,
              isDark: isDark,
              onTap: () {
                CashFlowExcelExport.export(ref);
              },
            ),
          if (isSP)
            _ActionBarButton(
              icon: Icons.download_rounded,
              label: l.exportExcel,
              isDark: isDark,
              onTap: () {
                SpExcelExport.export(ref);
              },
            ),
        ],
      ),
    );
  }
}

class _ActionBarButton extends StatelessWidget {
  const _ActionBarButton({
    required this.icon,
    required this.label,
    required this.isDark,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = isDark ? Colors.white70 : Colors.white.withValues(alpha: 0.9);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.white.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class _HazardStripePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1B4332).withValues(alpha: 0.05)
      ..style = PaintingStyle.fill;

    const stripeWidth = 20.0;
    const gap = 25.0;

    for (double x = -size.height;
        x < size.width + size.height;
        x += stripeWidth + gap) {
      final path = Path()
        ..moveTo(x, size.height)
        ..lineTo(x + stripeWidth, size.height)
        ..lineTo(x + size.height + stripeWidth, 0)
        ..lineTo(x + size.height, 0)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
