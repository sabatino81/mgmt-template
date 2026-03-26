import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:mgmt_template/core/rbac/section_metadata.dart';

/// Elegant "Area Management" page shown when an investor clicks a blocked section.
class AreaManagementPage extends StatelessWidget {
  const AreaManagementPage({required this.meta, super.key});

  final SectionMeta meta;

  static const _green = Color(0xFF2D6A4F);
  static const _darkGreen = Color(0xFF1B4332);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 48),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: _green.withValues(alpha: 0.08),
                  blurRadius: 40,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Lock icon ──
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: _green.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.lock_outline_rounded, size: 36, color: _green),
                ),

                const SizedBox(height: 24),

                // ── Title ──
                const Text(
                  'Accesso non consentito',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: _darkGreen,
                    letterSpacing: -0.5,
                  ),
                ),

                const SizedBox(height: 8),

                // ── Section name ──
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(meta.icon, size: 18, color: _green),
                    const SizedBox(width: 8),
                    Text(
                      meta.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _green,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ── Message ──
                Text(
                  'Il tuo ruolo non dispone dei permessi necessari '
                  'per accedere a questa area.\n\n'
                  'Se ritieni di dover avere accesso, contatta '
                  "l'amministratore del portale.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: Colors.grey[600],
                  ),
                ),

                const SizedBox(height: 28),

                // ── Back to Home ──
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => context.go('/home'),
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Torna alla Home'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _green,
                      side: BorderSide(color: _green.withValues(alpha: 0.3)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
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

