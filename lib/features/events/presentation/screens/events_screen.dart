import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/bottom_nav.dart';
import '../../data/events_repository.dart';
import '../cubit/events_feed_cubit.dart';
import '../widgets/event_card.dart';
import 'create_event_screen.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EventsFeedCubit(EventsRepository())..loadFeed(),
      child: const _EventsView(),
    );
  }
}

class _EventsView extends StatelessWidget {
  const _EventsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // AppBar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(
                    children: [
                      Text('События',
                        style: GoogleFonts.inter(
                          fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: AppColors.bg,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                          ),
                          builder: (_) => BlocProvider.value(
                            value: context.read<EventsFeedCubit>(),
                            child: const FractionallySizedBox(
                              heightFactor: 0.92,
                              child: CreateEventScreen(),
                            ),
                          ),
                        ),
                        child: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            gradient: AppGradients.brand,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.add, color: Colors.white, size: 22),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(height: 1, color: AppColors.divider),
                // Feed
                Expanded(
                  child: BlocBuilder<EventsFeedCubit, EventsFeedState>(
                    builder: (context, state) {
                      if (state.status == EventsFeedStatus.loading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (state.status == EventsFeedStatus.failure) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Ошибка загрузки',
                                style: GoogleFonts.inter(color: AppColors.textSecondary)),
                              const SizedBox(height: 12),
                              GestureDetector(
                                onTap: () => context.read<EventsFeedCubit>().loadFeed(),
                                child: Text('Повторить',
                                  style: GoogleFonts.inter(color: AppColors.textAccent)),
                              ),
                            ],
                          ),
                        );
                      }
                      if (state.posts.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Пока нет событий',
                                style: GoogleFonts.inter(fontSize: 16, color: AppColors.textSecondary)),
                              const SizedBox(height: 8),
                              Text('Будь первым — создай событие!',
                                style: GoogleFonts.inter(fontSize: 13, color: AppColors.textHint)),
                            ],
                          ),
                        );
                      }
                      return RefreshIndicator(
                        onRefresh: () => context.read<EventsFeedCubit>().loadFeed(),
                        color: AppColors.gradStart,
                        backgroundColor: AppColors.surface,
                        child: ListView.builder(
                          padding: const EdgeInsets.only(bottom: 100),
                          itemCount: state.posts.length,
                          itemBuilder: (_, i) => EventCard(post: state.posts[i]),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: SportMeetBottomNav(
              currentIndex: 2,
              onTap: (i) {
                if (i == 0) context.go('/home/0');
                if (i == 1) context.go('/home/1');
                if (i == 3) context.go('/home/3');
                if (i == 4) context.go('/home/4');
              },
            ),
          ),
        ],
      ),
    );
  }
}
