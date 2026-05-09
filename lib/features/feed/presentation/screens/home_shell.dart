import '../../../feed/presentation/screens/feed_screen.dart';
import '../../../events/presentation/screens/events_screen.dart';
import '../../../chat/presentation/screens/chat_list_screen.dart';
import '../../../profile/presentation/screens/my_profile_screen.dart';
import 'package:flutter/material.dart';

class HomeShell extends StatelessWidget {
  final int tabIndex;
  const HomeShell({super.key, required this.tabIndex});

  @override
  Widget build(BuildContext context) {
    return switch (tabIndex) {
      0 => const FeedScreen(),
      1 => const EventsScreen(),
      2 => const ChatListScreen(),
      3 => const MyProfileScreen(),
      _ => const FeedScreen(),
    };
  }
}
