import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../storage/secure_storage.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/chat/presentation/screens/chat_list_screen.dart';
import '../../features/chat/presentation/screens/chat_screen.dart';
import '../../features/user/presentation/screens/profile_screen.dart';
import '../../features/user/presentation/screens/search_screen.dart';
import '../../features/user/presentation/screens/settings_screen.dart';
import '../../features/call/presentation/screens/call_screen.dart';

class AppRouter {
  AppRouter._();

  static const String splash    = '/';
  static const String login     = '/login';
  static const String register  = '/register';
  static const String chatList  = '/chats';
  static const String chat     = '/chat/:conversationId';
  static const String newChat  = '/chat/new';
  static const String profile  = '/profile';
  static const String search   = '/search';
  static const String settings = '/settings';
  static const String call     = '/call';

  static final GoRouter router = GoRouter(
    initialLocation: splash,
    redirect: (context, state) async {
      final isLoggedIn = await SecureStorage.instance.isLoggedIn();
      final isAuthRoute =
          state.matchedLocation == login    ||
          state.matchedLocation == register ||
          state.matchedLocation == splash;

      if (!isLoggedIn && !isAuthRoute) return login;
      return null;
    },
    routes: [
      GoRoute(
        path: splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: register,
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: chatList,
        builder: (_, __) => const ChatListScreen(),
      ),
      GoRoute(
        path: chat,
        builder: (context, state) {
          final conversationId =
              state.pathParameters['conversationId']!;
          final extra =
              state.extra as Map<String, dynamic>? ?? {};
          return ChatScreen(
            conversationId:  conversationId,
            otherUserId:     extra['otherUserId']    ?? '',
            otherUserName:   extra['otherUserName']  ?? '',
            otherUserAvatar: extra['otherUserAvatar'],
          );
        },
      ),
      GoRoute(
        path: profile,
        builder: (_, __) => const ProfileScreen(),
      ),
      GoRoute(
        path: search,
        builder: (_, __) => const SearchScreen(),
      ),
      GoRoute(
        path: settings,
        builder: (_, __) => const SettingsScreen(),
      ),
      GoRoute(
        path: newChat,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return ChatScreen(
            conversationId: 'new',
            otherUserId: extra['otherUserId'] ?? '',
            otherUserName: extra['otherUserName'] ?? '',
            otherUserAvatar: extra['otherUserAvatar'],
          );
        },
      ),
      GoRoute(
        path: call,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return CallScreen(
            callId:       extra['callId'],
            targetUserId: extra['targetUserId'],
            targetName:   extra['targetName'],
            targetAvatar: extra['targetAvatar'],
            callType:     extra['callType'],
            isIncoming:   extra['isIncoming'] ?? false,
          );
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: Center(
        child: Text(
          'Page not found',
          style: TextStyle(color: Colors.white),
        ),
      ),
    ),
  );
}