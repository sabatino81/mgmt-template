import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:mgmt_template/features/chat/data/chat_repository.dart';
import 'package:mgmt_template/features/chat/models/chat_channel.dart';
import 'package:mgmt_template/features/chat/models/chat_message.dart';
import 'package:mgmt_template/features/simulatore/providers/simulator_providers.dart';

/// Repository singleton.
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(Supabase.instance.client);
});

/// Whether the chat panel is open.
class ChatPanelOpenNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void toggle() => state = !state;
  // ignore: use_setters_to_change_properties
  void set(bool value) => state = value;
}

final chatPanelOpenProvider =
    NotifierProvider<ChatPanelOpenNotifier, bool>(ChatPanelOpenNotifier.new);

/// Currently selected channel id inside the chat panel.
class ActiveChannelIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  // ignore: use_setters_to_change_properties
  void set(String? id) => state = id;
}

final activeChannelIdProvider =
    NotifierProvider<ActiveChannelIdNotifier, String?>(
  ActiveChannelIdNotifier.new,
);

/// Channels for a given simulation (ensures they exist on first call).
final chatChannelsProvider =
    FutureProvider.family<List<ChatChannel>, String>((ref, simulationId) async {
  final repo = ref.read(chatRepositoryProvider);
  return repo.ensureChannels(simulationId);
});

/// Messages for a given channel — fetches initial list.
/// Realtime updates are handled by the conversation widget directly.
final chatMessagesProvider =
    FutureProvider.family<List<ChatMessage>, String>((ref, channelId) async {
  final repo = ref.read(chatRepositoryProvider);
  return repo.fetchMessages(channelId);
});

/// Unread counts per channel for a simulation.
final chatUnreadProvider =
    FutureProvider.family<Map<String, int>, String>((ref, simulationId) async {
  final repo = ref.read(chatRepositoryProvider);
  return repo.unreadCounts(simulationId);
});

/// Total unread count across all channels for the active simulation.
final chatTotalUnreadProvider = Provider<int>((ref) {
  final simId = ref.watch(activeSimulationIdProvider);
  if (simId == null) return 0;
  final unread = ref.watch(chatUnreadProvider(simId));
  return unread.whenOrNull(
        data: (map) => map.values.fold<int>(0, (a, b) => a + b),
      ) ??
      0;
});

/// Maps a GoRouter route to the corresponding chat channel section_key.
String sectionKeyForRoute(String route) {
  if (route.startsWith('/data-room')) return 'data-room';
  if (route.startsWith('/simulatore') || route.startsWith('/trattative')) {
    return 'simulator';
  }
  if (route.startsWith('/board-reporting')) return 'board-reporting';
  if (route.startsWith('/budget')) return 'budget';
  if (route.startsWith('/comparables')) return 'comparables';
  if (route.startsWith('/esg-impact')) return 'esg-impact';
  return 'general';
}

/// Opens the chat panel on the channel matching [sectionKey] for the active sim.
void openChatForSection(WidgetRef ref, String sectionKey) {
  final simId = ref.read(activeSimulationIdProvider);
  if (simId == null) return;

  final channels =
      ref.read(chatChannelsProvider(simId)).whenOrNull(data: (d) => d);
  if (channels != null) {
    final match = channels.where((c) => c.sectionKey == sectionKey);
    if (match.isNotEmpty) {
      ref.read(activeChannelIdProvider.notifier).set(match.first.id);
    }
  }
  ref.read(chatPanelOpenProvider.notifier).set(true);
}
