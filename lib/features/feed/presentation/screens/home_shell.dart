import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../feed/presentation/screens/feed_screen.dart';
import '../../../events/presentation/screens/events_screen.dart';
import '../../../chat/presentation/screens/chat_list_screen.dart';
import '../../../profile/presentation/screens/my_profile_screen.dart';

// Simple placeholder for "Главная" tab
class _HomeTab extends StatelessWidget {
  const _HomeTab();
  @override
  Widget build(BuildContext context) {
    // Redirect to feed immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.go('/home/1');
    });
    return const SizedBox.shrink();
  }
}

class HomeShell extends StatelessWidget {
  final int tabIndex;
  const HomeShell({super.key, required this.tabIndex});

  @override
  Widget build(BuildContext context) {
    return switch (tabIndex) {
      0 => const FeedScreen(), // Главная → shows feed
      1 => const FeedScreen(),
      2 => const EventsScreen(),
      3 => const ChatListScreen(),
      4 => const MyProfileScreen(),
      _ => const FeedScreen(),
    };
  }
}
