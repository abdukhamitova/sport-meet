import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../domain/models/event_post.dart';
import '../cubit/events_feed_cubit.dart';
import 'comments_bottom_sheet.dart';

class EventCard extends StatefulWidget {
  final EventPost post;
  const EventCard({super.key, required this.post});

  @override
  State<EventCard> createState() => _EventCardState();
}

class _EventCardState extends State<EventCard> with SingleTickerProviderStateMixin {
  late AnimationController _likeController;
  late Animation<double> _likeScale;

  @override
  void initState() {
    super.initState();
    _likeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _likeScale = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.4), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.4, end: 1.0), weight: 50),
    ]).animate(_likeController);
  }

  @override
  void dispose() {
    _likeController.dispose();
    super.dispose();
  }

  void _onLike() {
    _likeController.forward(from: 0);
    context.read<EventsFeedCubit>().toggleLike(widget.post.id);
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'только что';
    if (diff.inMinutes < 60) return '${diff.inMinutes} м.';
    if (diff.inHours < 24) return '${diff.inHours} ч.';
    return '${diff.inDays} д.';
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppGradients.brand,
            ),
            child: Center(
              child: Text(
                post.authorName.isNotEmpty ? post.authorName[0].toUpperCase() : '?',
                style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Text(post.authorName,
                      style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
                    const Spacer(),
                    Text(_timeAgo(post.createdAt),
                      style: GoogleFonts.inter(fontSize: 12, color: AppColors.textHint)),
                  ],
                ),
                const SizedBox(height: 6),
                // Content
                Text(post.content,
                  style: GoogleFonts.inter(fontSize: 14, color: AppColors.textPrimary, height: 1.5)),
                // Tags
                if (post.sport != null || post.location != null || post.eventTime != null) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6, runSpacing: 6,
                    children: [
                      if (post.sport != null) _Tag(post.sport!),
                      if (post.location != null) _Tag('📍 ${post.location!}'),
                      if (post.eventTime != null) _Tag('🕐 ${post.eventTime!}'),
                    ],
                  ),
                ],
                if (post.imageUrl != null) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      post.imageUrl!,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) => const SizedBox.shrink(),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                // Actions
                Row(
                  children: [
                    // Like
                    GestureDetector(
                      onTap: _onLike,
                      child: Row(
                        children: [
                          ScaleTransition(
                            scale: _likeScale,
                            child: Icon(
                              post.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              size: 20,
                              color: post.isLiked ? Colors.redAccent : AppColors.textHint,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text('${post.likesCount}',
                            style: GoogleFonts.inter(fontSize: 13, color: AppColors.textHint)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    // Comment
                    GestureDetector(
                      onTap: () => CommentsBottomSheet.show(context, post),
                      child: Row(
                        children: [
                          Icon(Icons.chat_bubble_outline_rounded, size: 20, color: AppColors.textHint),
                          const SizedBox(width: 4),
                          Text('${post.commentsCount}',
                            style: GoogleFonts.inter(fontSize: 13, color: AppColors.textHint)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  const _Tag(this.label);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.input,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
    ),
    child: Text(label, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
  );
}
