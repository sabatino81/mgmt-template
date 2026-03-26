import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mgmt_template/features/deal_notes/providers/deal_notes_providers.dart';
import 'package:mgmt_template/features/simulatore/providers/simulator_providers.dart';

/// Animated notes button for deal section headers.
class SectionNotesButton extends ConsumerStatefulWidget {
  const SectionNotesButton({
    required this.sectionKey,
    this.size = 32,
    super.key,
  });

  final String sectionKey;
  final double size;

  @override
  ConsumerState<SectionNotesButton> createState() => _SectionNotesButtonState();
}

class _SectionNotesButtonState extends ConsumerState<SectionNotesButton>
    with SingleTickerProviderStateMixin {
  bool _hover = false;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulse;

  static const _amber = Color(0xFFE65100);    // deep orange
  static const _amberLight = Color(0xFFFF9800);
  static const _amberDark = Color(0xFFBF360C); // darker on hover

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _pulse = Tween(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final simId = ref.watch(activeSimulationIdProvider);
    if (simId == null) return const SizedBox.shrink();

    final sectionNotes = ref.watch(
      sectionNotesProvider((simId: simId, sectionKey: widget.sectionKey)),
    );
    final count = sectionNotes.whenOrNull(
          data: (notes) => notes
              .where((n) => n.status != 'resolved' && n.status != 'archived')
              .length,
        ) ??
        0;

    if (count > 0 && !_pulseCtrl.isAnimating) {
      _pulseCtrl.repeat(reverse: true);
    } else if (count == 0 && _pulseCtrl.isAnimating) {
      _pulseCtrl.stop();
      _pulseCtrl.reset();
    }

    final s = widget.size;
    final hasNotes = count > 0;

    // ── Colors: darker tones, solid at rest ──
    final accent = hasNotes ? _amber : (isDark ? Colors.grey[400]! : Colors.grey[600]!);
    final iconColor = _hover
        ? (hasNotes ? _amberDark : (isDark ? Colors.white70 : Colors.grey[800]!))
        : (hasNotes ? _amber : (isDark ? Colors.grey[400]! : Colors.grey[600]!));

    final bgAlpha = _hover
        ? (isDark ? 0.28 : 0.16)
        : (isDark ? 0.14 : 0.10);
    final borderAlpha = _hover
        ? (isDark ? 0.40 : 0.30)
        : (isDark ? 0.22 : 0.20);

    return Tooltip(
      message: 'Note su questa sezione',
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => openNotesForSection(ref, widget.sectionKey),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            width: s,
            height: s,
            transformAlignment: Alignment.center,
            transform: Matrix4.identity()..scale(_hover ? 1.12 : 1.0),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: bgAlpha),
              borderRadius: BorderRadius.circular(s / 3),
              border: Border.all(
                color: accent.withValues(alpha: borderAlpha),
              ),
              boxShadow: _hover
                  ? [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.15),
                        blurRadius: 8,
                        spreadRadius: -2,
                      ),
                    ]
                  : null,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                AnimatedRotation(
                  turns: _hover ? 0.04 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.sticky_note_2_outlined,
                    size: s * 0.52,
                    color: iconColor,
                  ),
                ),
                if (count > 0)
                  Positioned(
                    top: -3,
                    right: -3,
                    child: AnimatedBuilder(
                      animation: _pulse,
                      builder: (_, child) => Transform.scale(
                        scale: _pulse.value,
                        child: child,
                      ),
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [_amber, _amberLight],
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF1E1E1E)
                                : Theme.of(context).colorScheme.surface,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _amber.withValues(alpha: 0.4),
                              blurRadius: 4,
                              spreadRadius: -1,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            count > 9 ? '9+' : '$count',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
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
