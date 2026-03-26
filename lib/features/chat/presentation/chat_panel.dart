import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mgmt_template/features/chat/presentation/chat_channel_list.dart';
import 'package:mgmt_template/features/chat/presentation/chat_conversation.dart';
import 'package:mgmt_template/features/chat/providers/chat_providers.dart';
import 'package:mgmt_template/features/simulatore/providers/simulator_providers.dart';

class ChatPanel extends ConsumerWidget {
  const ChatPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeChannelId = ref.watch(activeChannelIdProvider);
    final simName = ref.watch(activeSimulationNameProvider);

    // Find channel display name if we have an active channel
    String? channelName;
    final simId = ref.watch(activeSimulationIdProvider);
    if (activeChannelId != null && simId != null) {
      final channels =
          ref.watch(chatChannelsProvider(simId)).whenOrNull(data: (d) => d);
      if (channels != null) {
        final ch = channels.where((c) => c.id == activeChannelId);
        if (ch.isNotEmpty) channelName = ch.first.displayName;
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(-4, 0),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Header
          _PanelHeader(
            isDark: isDark,
            title: activeChannelId != null
                ? channelName ?? 'Chat'
                : 'Chat${simName != null ? ' — $simName' : ''}',
            showBack: activeChannelId != null,
            onBack: () =>
                ref.read(activeChannelIdProvider.notifier).set(null),
            onClose: () {
              ref.read(chatPanelOpenProvider.notifier).set(false);
              ref.read(activeChannelIdProvider.notifier).set(null);
            },
          ),
          // Divider
          Container(
            height: 1,
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.grey.shade200,
          ),
          // Body
          Expanded(
            child: activeChannelId != null
                ? ChatConversation(channelId: activeChannelId)
                : const ChatChannelList(),
          ),
        ],
      ),
    );
  }
}

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({
    required this.isDark,
    required this.title,
    required this.showBack,
    required this.onBack,
    required this.onClose,
  });

  final bool isDark;
  final String title;
  final bool showBack;
  final VoidCallback onBack;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 10, 6, 10),
      decoration: BoxDecoration(
        gradient: isDark
            ? null
            : const LinearGradient(
                colors: [Color(0xFF2D6A4F), Color(0xFF245A42)],
              ),
        color: isDark ? Colors.white.withValues(alpha: 0.06) : null,
      ),
      child: Row(
        children: [
          if (showBack)
            _HeaderButton(
              icon: Icons.arrow_back_rounded,
              onTap: onBack,
              isDark: isDark,
            ),
          if (showBack) const SizedBox(width: 4),
          Icon(
            Icons.chat_bubble_rounded,
            size: 18,
            color: isDark ? Colors.white70 : Colors.white.withValues(alpha: 0.9),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : Colors.white,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          _HeaderButton(
            icon: Icons.close_rounded,
            onTap: onClose,
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.icon,
    required this.onTap,
    required this.isDark,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: isDark ? Colors.white70 : Colors.white),
      ),
    );
  }
}
