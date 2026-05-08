import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/bottom_nav.dart';
import '../../data/chat_repository.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});
  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final _repo = ChatRepository();
  List<Map<String, dynamic>> _conversations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final data = await _repo.getConversations();
    setState(() {
      _conversations = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: Container(decoration: const BoxDecoration(gradient: AppGradients.bgTop))),
          SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: Text('Чаты 💬',
                    style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white)),
                ),
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _conversations.isEmpty
                          ? Center(
                              child: Text('Нет активных чатов',
                                style: GoogleFonts.inter(fontSize: 15, color: AppColors.textSecondary)),
                            )
                          : RefreshIndicator(
                              onRefresh: _load,
                              color: AppColors.gradStart,
                              backgroundColor: AppColors.surface,
                              child: ListView.separated(
                                padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                                itemCount: _conversations.length,
                                separatorBuilder: (_, i) => Container(
                                  height: 1,
                                  margin: const EdgeInsets.symmetric(vertical: 6),
                                  color: AppColors.divider,
                                ),
                                itemBuilder: (ctx, i) {
                                  final conv = _conversations[i];
                                  return GestureDetector(
                                    onTap: () => ctx.push('/chat/${conv['other_user_id']}'),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 6),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 52, height: 52,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient: AppGradients.brand,
                                            ),
                                            child: Center(
                                              child: Text(
                                                conv['avatar_emoji'] ?? '💪',
                                                style: const TextStyle(fontSize: 22),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(conv['name'] ?? '',
                                                  style: GoogleFonts.inter(
                                                    fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
                                                const SizedBox(height: 3),
                                                Text(
                                                  conv['last_message'] ?? '',
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: SportMeetBottomNav(
              currentIndex: 3,
              onTap: (i) {
                if (i == 0) context.go('/home/0');
                if (i == 1) context.go('/home/1');
                if (i == 2) context.go('/home/2');
                if (i == 4) context.go('/home/4');
              },
            ),
          ),
        ],
      ),
    );
  }
}
