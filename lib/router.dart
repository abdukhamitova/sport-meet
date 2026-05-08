import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/feed/presentation/screens/home_shell.dart';
import '../features/profile/presentation/screens/user_profile_screen.dart';
import '../features/profile/presentation/screens/edit_profile_screen.dart';
import '../features/chat/presentation/screens/chat_screen.dart';

final router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (ctx, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (ctx, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/home/:tab',
      builder: (ctx, state) {
        final tab = int.tryParse(state.pathParameters['tab'] ?? '0') ?? 0;
        return HomeShell(tabIndex: tab);
      },
    ),
    GoRoute(
      path: '/profile/edit',
      builder: (ctx, state) => const EditProfileScreen(),
    ),
    GoRoute(
      path: '/user/:id',
      builder: (ctx, state) {
        final id = state.pathParameters['id'] ?? '1';
        return UserProfileScreen(userId: id);
      },
    ),
    GoRoute(
      path: '/chat/:userId',
      builder: (ctx, state) {
        final id = state.pathParameters['userId'] ?? '';
        final initialMessage = state.uri.queryParameters['msg'];
        return ChatScreen(userId: id, initialMessage: initialMessage);
      },
    ),
  ],
  errorBuilder: (ctx, state) => Scaffold(
    body: Center(
      child: Text('Page not found: ${state.uri}', style: const TextStyle(color: Colors.white)),
    ),
  ),
);
