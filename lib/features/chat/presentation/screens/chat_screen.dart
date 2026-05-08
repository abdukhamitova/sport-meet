import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/chat_repository.dart';

class ChatScreen extends StatefulWidget {
  final String userId;
  final String? initialMessage;
  const ChatScreen({super.key, required this.userId, this.initialMessage});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _repo = ChatRepository();

  List<Map<String, dynamic>> _messages = [];
  Map<String, dynamic>? _otherUser;
  bool _isLoading = true;
  RealtimeChannel? _channel;

  String get _myId => Supabase.instance.client.auth.currentUser!.id;

  @override
  void initState() {
    super.initState();
    _load();
    _subscribeRealtime();
    if (widget.initialMessage != null) {
      _msgCtrl.text = widget.initialMessage!;
    }
  }

  @override
  void dispose() {
    _channel?.unsubscribe();
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final profile = await Supabase.instance.client
        .from('profiles')
        .select()
        .eq('id', widget.userId)
        .maybeSingle();

    final messages = await _repo.getMessages(widget.userId);

    setState(() {
      _otherUser = profile;
      _messages = messages;
      _isLoading = false;
    });
    _scrollToBottom();
  }

  void _subscribeRealtime() {
    _channel = _repo.subscribeToMessages(widget.userId, (msg) {
      setState(() => _messages.add(msg));
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    _msgCtrl.clear();

    // Оптимистично добавляем сообщение сразу
    setState(() {
      _messages.add({
        'sender_id': _myId,
        'receiver_id': widget.userId,
        'content': text,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });
    });
    _scrollToBottom();

    await _repo.sendMessage(widget.userId, text);
  }

  String _formatTime(String createdAt) {
    final dt = DateTime.parse(createdAt).toLocal();
    return '${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final name = _otherUser?['name'] ?? '...';
    final avatarEmoji = _otherUser?['avatar_emoji'] ?? '💪';

    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            color: AppColors.bg,
            child: SafeArea(
              bottom: false,
              child: Container(
                height: 66,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08))),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(child: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: Colors.white)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppGradients.brand,
                      ),
                      child: Center(child: Text(avatarEmoji, style: const TextStyle(fontSize: 20))),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(name,
                        style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Messages
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Container(
                    color: AppColors.bg,
                    child: _messages.isEmpty
                        ? Center(
                            child: Text('Начните общение!',
                              style: GoogleFonts.inter(fontSize: 14, color: AppColors.textHint)),
                          )
                        : ListView.builder(
                            controller: _scrollCtrl,
                            padding: const EdgeInsets.all(20),
                            itemCount: _messages.length,
                            itemBuilder: (_, i) {
                              final m = _messages[i];
                              final isMe = m['sender_id'] == _myId;
                              return _MessageBubble(
                                text: m['content'],
                                isMe: isMe,
                                time: _formatTime(m['created_at']),
                              );
                            },
                          ),
                  ),
          ),
          // Input
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.08))),
            ),
            padding: EdgeInsets.fromLTRB(12, 10, 12, MediaQuery.of(context).padding.bottom + 10),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 40, maxHeight: 100),
                    decoration: BoxDecoration(
                      color: AppColors.input,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                    ),
                    child: TextField(
                      controller: _msgCtrl,
                      maxLines: null,
                      style: GoogleFonts.inter(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Написать сообщение…',
                        hintStyle: GoogleFonts.inter(color: AppColors.textHint, fontSize: 14),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _send,
                  child: Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      gradient: AppGradients.brand,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(child: Icon(Icons.send_rounded, color: Colors.white, size: 18)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final String text;
  final bool isMe;
  final String time;
  const _MessageBubble({required this.text, required this.isMe, required this.time});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.65),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: isMe ? AppGradients.brand : null,
              color: isMe ? null : AppColors.input,
              borderRadius: BorderRadius.circular(18).copyWith(
                bottomRight: isMe ? const Radius.circular(4) : null,
                bottomLeft: isMe ? null : const Radius.circular(4),
              ),
              border: isMe ? null : Border.all(color: Colors.white.withValues(alpha: 0.07)),
            ),
            child: Text(text, style: GoogleFonts.inter(fontSize: 14, color: Colors.white, height: 1.4)),
          ),
          const SizedBox(height: 2),
          Text(time, style: GoogleFonts.inter(fontSize: 11, color: AppColors.textHint)),
        ],
      ),
    );
  }
}
