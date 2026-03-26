import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:mgmt_template/l10n/app_localizations.dart';
import 'package:mgmt_template/features/chat/models/chat_message.dart';
import 'package:mgmt_template/features/chat/providers/chat_providers.dart';
import 'package:mgmt_template/features/chat/presentation/chat_message_bubble.dart';

class ChatConversation extends ConsumerStatefulWidget {
  const ChatConversation({required this.channelId, super.key});
  final String channelId;

  @override
  ConsumerState<ChatConversation> createState() => _ChatConversationState();
}

class _ChatConversationState extends ConsumerState<ChatConversation> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();
  bool _sending = false;
  RealtimeChannel? _realtimeSub;

  /// Local messages list (initial fetch + realtime additions).
  List<ChatMessage> _messages = [];
  bool _loaded = false;

  /// Cached reference so we can unsubscribe safely in dispose().
  late final _repo = ref.read(chatRepositoryProvider);

  String get _myUserId =>
      Supabase.instance.client.auth.currentUser?.id ?? '';

  @override
  void initState() {
    super.initState();
    _repo.markRead(widget.channelId);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    _unsubscribe();
    super.dispose();
  }

  void _subscribe() {
    _unsubscribe();
    _realtimeSub = _repo.subscribeToChannel(widget.channelId, (msg) {
      if (!mounted) return;
      if (_messages.any((m) => m.id == msg.id)) return;
      setState(() => _messages = [..._messages, msg]);
      _scrollToBottom();
      _repo.markRead(widget.channelId);
    });
  }

  void _unsubscribe() {
    if (_realtimeSub != null) {
      _repo.unsubscribe(_realtimeSub!);
      _realtimeSub = null;
    }
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() => _sending = true);
    _controller.clear();

    try {
      final msg = await _repo.sendMessage(widget.channelId, text);
      if (!mounted) return;
      if (!_messages.any((m) => m.id == msg.id)) {
        setState(() => _messages = [..._messages, msg]);
      }
      _scrollToBottom();
    } on Object catch (_) {
      _controller.text = text;
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final messagesAsync = ref.watch(chatMessagesProvider(widget.channelId));

    // Sync fetched data into local state + start realtime
    messagesAsync.whenOrNull(
      data: (fetched) {
        if (!_loaded) {
          _messages = fetched;
          _loaded = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _subscribe();
            _scrollToBottom();
          });
        }
      },
    );

    if (messagesAsync.isLoading && !_loaded) {
      return const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    if (messagesAsync.hasError && !_loaded) {
      return Center(
        child: Text(
          AppLocalizations.of(context)!.errorLoadingMessages,
          style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: _messages.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.chat_bubble_outline,
                          size: 40, color: Colors.grey.shade400),
                      const SizedBox(height: 8),
                      Text(
                        'Nessun messaggio',
                        style: TextStyle(
                            color: Colors.grey.shade500, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Inizia la conversazione!',
                        style: TextStyle(
                            color: Colors.grey.shade400, fontSize: 12),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _messages.length,
                  itemBuilder: (ctx, i) => ChatMessageBubble(
                    message: _messages[i],
                    isMine: _messages[i].senderId == _myUserId,
                  ),
                ),
        ),
        // Input bar
        Container(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.grey.shade200,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: KeyboardListener(
                  focusNode: _focusNode,
                  onKeyEvent: (event) {
                    if (event is KeyDownEvent &&
                        event.logicalKey == LogicalKeyboardKey.enter &&
                        !HardwareKeyboard.instance.isShiftPressed) {
                      _send();
                    }
                  },
                  child: TextField(
                    controller: _controller,
                    maxLines: 3,
                    minLines: 1,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: isDark ? Colors.white : Colors.grey.shade800,
                    ),
                    decoration: InputDecoration(
                      hintText: AppLocalizations.of(context)!.writeMessage,
                      hintStyle: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade500,
                      ),
                      filled: true,
                      fillColor: isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.grey.shade100,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: _send,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _sending
                        ? Colors.grey.shade400
                        : const Color(0xFF2D6A4F),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.send_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
