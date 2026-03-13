import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/models/message_model.dart';
import '../../../profile/data/user_repository.dart';
import '../../data/chat_repository.dart';
import 'package:intl/intl.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String rideId;
  const ChatScreen({super.key, required this.rideId});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    try {
      final user = await ref.read(userProfileProvider.future);
      if (user == null) return;
      final message = MessageModel(
        messageId: FirebaseFirestore.instance.collection('dummy').doc().id,
        senderId: user.uid,
        senderName: user.name ?? 'Student',
        text: text,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );
      await ref.read(chatRepositoryProvider).sendMessage(widget.rideId, message);
    } catch (e) {
      debugPrint('Error sending message: $e');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(chatMessagesProvider(widget.rideId));
    final currentUserAsync = ref.watch(userProfileProvider);

    return Scaffold(
      backgroundColor: RideMateTheme.primary,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──
            Container(
              color: RideMateTheme.surface,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: RideMateTheme.elevated,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.arrow_back_rounded,
                          color: RideMateTheme.textPrimary, size: 20),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: RideMateTheme.warning.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.chat_rounded,
                        color: RideMateTheme.warning, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Ride Chat',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: RideMateTheme.textPrimary,
                                fontFamily: 'Outfit')),
                        Text('Coordinate your pickup',
                            style: TextStyle(
                                fontSize: 12,
                                color: RideMateTheme.textSecondary,
                                fontFamily: 'Outfit')),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: RideMateTheme.success.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                            width: 6, height: 6,
                            decoration: const BoxDecoration(
                                color: RideMateTheme.success,
                                shape: BoxShape.circle)),
                        const SizedBox(width: 5),
                        const Text('Live',
                            style: TextStyle(
                                color: RideMateTheme.success,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Outfit')),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Messages ──
            Expanded(
              child: currentUserAsync.when(
                data: (user) {
                  if (user == null) return const SizedBox.shrink();
                  return messagesAsync.when(
                    data: (messages) {
                      if (messages.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 64, height: 64,
                                decoration: BoxDecoration(
                                  color: RideMateTheme.elevated,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: const Icon(Icons.chat_bubble_outline_rounded,
                                    color: RideMateTheme.textSecondary, size: 30),
                              ),
                              const SizedBox(height: 14),
                              const Text('No messages yet',
                                  style: TextStyle(
                                      color: RideMateTheme.textPrimary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                      fontFamily: 'Outfit')),
                              const SizedBox(height: 4),
                              const Text('Send a message to coordinate pickup!',
                                  style: TextStyle(
                                      color: RideMateTheme.textSecondary,
                                      fontSize: 13,
                                      fontFamily: 'Outfit')),
                            ],
                          ),
                        );
                      }
                      return ListView.builder(
                        reverse: true,
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final msg = messages[index];
                          final isMe = msg.senderId == user.uid;
                          final time = DateTime.fromMillisecondsSinceEpoch(msg.timestamp);
                          final timeString = DateFormat('h:mm a').format(time);

                          // Show sender name only when it changes
                          final showName = index == messages.length - 1 ||
                              messages[index + 1].senderId != msg.senderId;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Column(
                              crossAxisAlignment: isMe
                                  ? CrossAxisAlignment.end
                                  : CrossAxisAlignment.start,
                              children: [
                                if (showName)
                                  Padding(
                                    padding: EdgeInsets.only(
                                        bottom: 4,
                                        left: isMe ? 0 : 12,
                                        right: isMe ? 12 : 0),
                                    child: Text(
                                      isMe ? 'You' : msg.senderName,
                                      style: const TextStyle(
                                          fontSize: 11,
                                          color: RideMateTheme.textSecondary,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: 'Outfit'),
                                    ),
                                  ),
                                Row(
                                  mainAxisAlignment: isMe
                                      ? MainAxisAlignment.end
                                      : MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Flexible(
                                      child: Container(
                                        constraints: BoxConstraints(
                                            maxWidth:
                                            MediaQuery.of(context).size.width *
                                                0.72),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16, vertical: 12),
                                        decoration: BoxDecoration(
                                          color: isMe
                                              ? RideMateTheme.textPrimary
                                              : RideMateTheme.surface,
                                          borderRadius: BorderRadius.only(
                                            topLeft: const Radius.circular(18),
                                            topRight: const Radius.circular(18),
                                            bottomLeft: Radius.circular(
                                                isMe ? 18 : 4),
                                            bottomRight: Radius.circular(
                                                isMe ? 4 : 18),
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color:
                                              Colors.black.withOpacity(0.05),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          crossAxisAlignment: isMe
                                              ? CrossAxisAlignment.end
                                              : CrossAxisAlignment.start,
                                          children: [
                                            Text(msg.text,
                                                style: TextStyle(
                                                    color: isMe
                                                        ? Colors.white
                                                        : RideMateTheme
                                                        .textPrimary,
                                                    fontSize: 14,
                                                    fontFamily: 'Outfit',
                                                    height: 1.4)),
                                            const SizedBox(height: 4),
                                            Text(timeString,
                                                style: TextStyle(
                                                    color: isMe
                                                        ? Colors.white38
                                                        : RideMateTheme
                                                        .textSecondary,
                                                    fontSize: 10,
                                                    fontFamily: 'Outfit')),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                              ],
                            ),
                          );
                        },
                      );
                    },
                    loading: () => const Center(
                        child: CircularProgressIndicator(
                            color: RideMateTheme.warning, strokeWidth: 2.5)),
                    error: (e, _) => Center(child: Text('Error: $e')),
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ),

            // ── Input Bar ──
            Container(
              padding: EdgeInsets.fromLTRB(
                  16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
              decoration: BoxDecoration(
                color: RideMateTheme.surface,
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 16,
                      offset: const Offset(0, -4))
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: RideMateTheme.elevated,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        textCapitalization: TextCapitalization.sentences,
                        style: const TextStyle(
                            fontSize: 14,
                            fontFamily: 'Outfit',
                            color: RideMateTheme.textPrimary),
                        decoration: const InputDecoration(
                          hintText: 'Type a message...',
                          hintStyle: TextStyle(
                              color: RideMateTheme.textSecondary,
                              fontFamily: 'Outfit',
                              fontSize: 14),
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      width: 46, height: 46,
                      decoration: BoxDecoration(
                        color: RideMateTheme.warning,
                        borderRadius: BorderRadius.circular(100),
                        boxShadow: [
                          BoxShadow(
                              color: RideMateTheme.warning.withOpacity(0.35),
                              blurRadius: 12,
                              offset: const Offset(0, 4))
                        ],
                      ),
                      child: const Icon(Icons.send_rounded,
                          color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}