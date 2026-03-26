import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mgmt_template/features/chat/models/chat_channel.dart';
import 'package:mgmt_template/features/chat/providers/chat_providers.dart';
import 'package:mgmt_template/features/simulatore/providers/simulator_providers.dart';

class ChatChannelList extends ConsumerWidget {
  const ChatChannelList({super.key});

  static const _sectionIcons = <String, IconData>{
    'general': Icons.forum_rounded,
    'data-room': Icons.folder_shared_rounded,
    'simulator': Icons.calculate_rounded,
    'board-reporting': Icons.assessment_rounded,
    'budget': Icons.account_balance_wallet_rounded,
    'comparables': Icons.compare_arrows_rounded,
    'esg-impact': Icons.eco_rounded,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final simId = ref.watch(activeSimulationIdProvider);
    if (simId == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Seleziona un deal per vedere i canali',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
          ),
        ),
      );
    }

    final channelsAsync = ref.watch(chatChannelsProvider(simId));
    final unreadAsync = ref.watch(chatUnreadProvider(simId));
    final unreadMap =
        unreadAsync.whenOrNull(data: (d) => d) ?? <String, int>{};

    return channelsAsync.when(
      loading: () => const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (e, _) => Center(
        child: Text(
          'Errore caricamento canali',
          style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
        ),
      ),
      data: (channels) => ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: channels.length,
        separatorBuilder: (_, __) => const SizedBox(height: 2),
        itemBuilder: (ctx, i) => _ChannelTile(
          channel: channels[i],
          unread: unreadMap[channels[i].id] ?? 0,
          icon: _sectionIcons[channels[i].sectionKey] ?? Icons.chat_rounded,
        ),
      ),
    );
  }
}

class _ChannelTile extends ConsumerWidget {
  const _ChannelTile({
    required this.channel,
    required this.unread,
    required this.icon,
  });

  final ChatChannel channel;
  final int unread;
  final IconData icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeId = ref.watch(activeChannelIdProvider);
    final isActive = activeId == channel.id;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          ref.read(activeChannelIdProvider.notifier).set(channel.id);
          ref.read(chatRepositoryProvider).markRead(channel.id);
          // Invalidate unread counts to refresh
          ref.invalidate(
              chatUnreadProvider(channel.simulationId));
        },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isActive
                ? (isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : const Color(0xFF2D6A4F).withValues(alpha: 0.08))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isDark
                    ? Colors.white70
                    : const Color(0xFF2D6A4F).withValues(alpha: 0.7),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  channel.displayName,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: unread > 0 ? FontWeight.w700 : FontWeight.w500,
                    color: isDark ? Colors.white : Colors.grey.shade800,
                  ),
                ),
              ),
              if (unread > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2D6A4F),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    unread > 99 ? '99+' : unread.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
