import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/ambience/home_screen.dart';
import '../../features/ambience/ambience_details_screen.dart';
import '../../features/player/session_player_screen.dart';
import '../../features/journal/reflection_screen.dart';
import '../../features/journal/journal_history_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/details/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return AmbienceDetailsScreen(id: id);
        },
      ),
      GoRoute(
        path: '/player/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return SessionPlayerScreen(id: id);
        },
      ),
      GoRoute(
        path: '/reflection/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ReflectionScreen(ambienceId: id);
        },
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const JournalHistoryScreen(),
      ),
    ],
  );
});
