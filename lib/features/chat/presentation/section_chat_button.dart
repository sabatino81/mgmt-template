import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mgmt_template/features/chat/providers/chat_providers.dart';
import 'package:mgmt_template/features/simulatore/providers/simulator_providers.dart';

/// Animated chat button for deal section headers.
class SectionChatButton extends ConsumerStatefulWidget {
  const SectionChatButton({
    required this.sectionKey,
    this.size = 32,
    super.key,
  });

  final String sectionKey;
  final double size;

  @override
  ConsumerState<SectionChatButton> createState() => _SectionChatButtonState();
}

class _SectionChatButtonState extends ConsumerState<SectionChatButton>
    with SingleTickerProviderStateMixin {
  bool _hover = false;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulse;

  static const _green = Color(0xFF2D6A4F);
  static const _greenLight = Color(0xFF40916C);

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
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

    var unread = 0;
    final channels =
        ref.watch(chatChannelsProvider(simId)).whenOrNull(data: (d) => d);
    final unreadMap =
        ref.watch(chatUnreadProvider(simId)).whenOrNull(data: (d) => d) ??
            <String, int>{};
    if (channels != null) {
      final match = channels.where((c) => c.sectionKey == widget.sectionKey);
      if (match.isNotEmpty) {
        unread = unreadMap[match.first.id] ?? 0;
      }
    }

    if (unread > 0 && !_pulseCtrl.isAnimating) {
      _pulseCtrl.repeat(reverse: true);
    } else if (unread == 0 && _pulseCtrl.isAnimating) {
      _pulseCtrl.stop();
      _pulseCtrl.reset();
    }

    final s = widget.size;

    // ── Colors: dark green, solid at rest ──
    final iconColor = _hover
        ? (isDark ? Colors.white : const Color(0xFF1B4332))
        : (isDark ? Colors.white70 : _green);

    final bgAlpha = _hover
        ? (isDark ? 0.30 : 0.18)
        : (isDark ? 0.15 : 0.12);
    final borderAlpha = _hover
        ? (isDark ? 0.45 : 0.35)
        : (isDark ? 0.25 : 0.22);

    return Tooltip(
      message: 'Apri chat',
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => openChatForSection(ref, widget.sectionKey),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            width: s,
            height: s,
            transformAlignment: Alignment.center,
            transform: Matrix4.identity()..scale(_hover ? 1.12 : 1.0),
            decoration: BoxDecoration(
              color: _green.withValues(alpha: bgAlpha),
              borderRadius: BorderRadius.circular(s / 3),
              border: Border.all(
                color: _green.withValues(alpha: borderAlpha),
              ),
              boxShadow: _hover
                  ? [
                      BoxShadow(
                        color: _green.withValues(alpha: 0.18),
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
                  turns: _hover ? -0.03 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: s * 0.48,
                    color: iconColor,
                  ),
                ),
                if (unread > 0)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: AnimatedBuilder(
                      animation: _pulse,
                      builder: (_, child) => Transform.scale(
                        scale: _pulse.value,
                        child: child,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [_green, _greenLight],
                          ),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF1E1E1E)
                                : Colors.white,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _green.withValues(alpha: 0.4),
                              blurRadius: 4,
                              spreadRadius: -1,
                            ),
                          ],
                        ),
                        child: Text(
                          unread > 9 ? '9+' : unread.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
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
