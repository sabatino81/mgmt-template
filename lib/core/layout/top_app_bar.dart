import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mgmt_template/core/config/config_providers.dart';
import 'package:mgmt_template/core/theme/app_colors.dart';
import 'package:mgmt_template/features/chat/providers/chat_providers.dart';
import 'package:mgmt_template/features/deal_notes/providers/deal_notes_providers.dart';
import 'package:mgmt_template/l10n/app_localizations.dart';
import 'package:mgmt_template/providers/auth_provider.dart';
import 'package:mgmt_template/providers/locale_provider.dart';
import 'package:mgmt_template/providers/theme_provider.dart';

class AdminTopAppBar extends ConsumerWidget {
  const AdminTopAppBar({super.key, this.embedded = false});

  /// When true, skips own decoration (used inside _UnifiedHeader).
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final themeMode = ref.watch(themeModeProvider);
    final authState = ref.watch(authProvider);
    final branding = ref.watch(brandingProvider);

    final content = Padding(
      padding: const EdgeInsets.fromLTRB(15, 10, 15, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Avatar with gradient border — secondary tones
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.secondary, AppColors.secondaryLight],
                ),
              ),
              child: CircleAvatar(
                radius: 15,
                backgroundColor:
                    isDark ? theme.colorScheme.surface : AppColors.sidebarGradientEnd,
                child: Text(
                  _getUserInitials(authState.user?.email),
                  style: TextStyle(
                    color: isDark
                        ? AppColors.primaryLight
                        : Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),

            // User info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    branding.appTitle,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                      color: isDark
                          ? theme.colorScheme.onSurface
                          : Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    authState.user?.email ?? AppLocalizations.of(context)!.administrator,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      height: 1.15,
                      color: isDark
                          ? theme.colorScheme.onSurface.withValues(alpha: 0.6)
                          : Colors.white.withValues(alpha: 0.7),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Language selector
            _LocaleSelector(isDark: isDark),
            const SizedBox(width: 8),

            // Logout
            _GlassIconButton(
              icon: Icons.logout_rounded,
              onTap: () async {
                await ref.read(authProvider.notifier).signOut();
                if (context.mounted) {
                  context.go('/login');
                }
              },
              isDark: isDark,
            ),
          ],
        ),
    );

    if (embedded) return content;

    return Container(
      decoration: BoxDecoration(
        gradient: isDark
            ? null
            : LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [AppColors.primary, AppColors.sidebarGradientEnd],
              ),
        color: isDark ? Colors.white.withValues(alpha: 0.06) : null,
        borderRadius: BorderRadius.circular(20),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.primaryDark.withValues(alpha: 0.3),
                  blurRadius: 20,
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }

  String _getUserInitials(String? email) {
    if (email == null || email.isEmpty) return 'A';
    final parts = email.split('@').first.split('.');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return email[0].toUpperCase();
  }
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({
    required this.icon,
    required this.onTap,
    required this.isDark,
    this.badgeCount,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool isDark;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.white.withValues(alpha: 0.2),
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Icon(
              icon,
              color: isDark
                  ? theme.colorScheme.onSurface
                  : Colors.white,
              size: 20,
            ),
            if (badgeCount != null && badgeCount! > 0)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  width: 15,
                  height: 15,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark
                          ? theme.colorScheme.surface
                          : AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      badgeCount! > 9 ? '9+' : badgeCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LocaleSelector extends ConsumerWidget {
  const _LocaleSelector({required this.isDark});
  final bool isDark;

  static const _locales = [
    (locale: Locale('it'), flag: '🇮🇹', label: 'IT'),
    (locale: Locale('en'), flag: '🇬🇧', label: 'EN'),
    (locale: Locale('de'), flag: '🇩🇪', label: 'DE'),
    (locale: Locale('fr'), flag: '🇫🇷', label: 'FR'),
    (locale: Locale('es'), flag: '🇪🇸', label: 'ES'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(localeProvider);
    final fg = isDark ? Colors.white70 : Colors.white.withValues(alpha: 0.9);

    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.white.withValues(alpha: 0.2),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: current.languageCode,
          isDense: true,
          icon: Icon(Icons.expand_more_rounded, size: 16, color: fg),
          dropdownColor: isDark ? AppColors.primaryDark : AppColors.primary,
          borderRadius: BorderRadius.circular(12),
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg),
          items: _locales.map((l) => DropdownMenuItem(
            value: l.locale.languageCode,
            child: Text(
              '${l.flag} ${l.label}',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg),
            ),
          )).toList(),
          onChanged: (code) {
            if (code != null) {
              ref.read(localeProvider.notifier).set(Locale(code));
            }
          },
        ),
      ),
    );
  }
}
