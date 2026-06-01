import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridesquad/features/splash/presentation/splash_screen.dart';
import 'package:ridesquad/features/auth/presentation/login_screen.dart';
import 'package:ridesquad/features/auth/presentation/profile_screen.dart';
import 'package:ridesquad/features/auth/providers/auth_providers.dart';
import 'package:ridesquad/features/home/presentation/home_screen.dart';
import 'package:ridesquad/features/ride_session/presentation/create_session_screen.dart';
import 'package:ridesquad/features/ride_session/presentation/join_session_screen.dart';
import 'package:ridesquad/features/ride_session/presentation/session_lobby_screen.dart';
import 'package:ridesquad/features/live_map/presentation/live_map_screen.dart';
import 'package:ridesquad/features/ride_summary/presentation/ride_summary_screen.dart';
import 'package:ridesquad/features/ride_session/presentation/ride_recovery_screen.dart';
import 'package:ridesquad/features/emergency/presentation/emergency_contacts_screen.dart';
import 'package:ridesquad/features/history/presentation/ride_history_screen.dart';
import 'package:ridesquad/features/history/presentation/ride_details_screen.dart';
import 'package:ridesquad/features/emergency/presentation/safety_settings_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
      GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
      GoRoute(path: '/safety-settings', builder: (context, state) => const SafetySettingsScreen()),
      GoRoute(path: '/contacts', builder: (context, state) => const EmergencyContactsScreen()),
      GoRoute(path: '/create-session', builder: (context, state) => const CreateSessionScreen()),
      GoRoute(path: '/join-session', builder: (context, state) => const JoinSessionScreen()),
      GoRoute(path: '/history', builder: (context, state) => const RideHistoryScreen()),
      GoRoute(
        path: '/history/:id',
        builder: (context, state) => RideDetailsScreen(rideId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/lobby/:id',
        builder: (context, state) => SessionLobbyScreen(sessionId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/live-map/:id',
        builder: (context, state) => LiveMapScreen(sessionId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/recovery/:id',
        builder: (context, state) => RideRecoveryScreen(sessionId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/summary/:id',
        builder: (context, state) => RideSummaryScreen(sessionId: state.pathParameters['id']!),
      ),
    ],
    redirect: (context, state) {
      final isLoggedIn = authState.value != null;
      final isLoggingIn = state.matchedLocation == '/login';
      final isSplash = state.matchedLocation == '/';

      if (isSplash) return null;
      if (!isLoggedIn && !isLoggingIn) return '/login';
      if (isLoggedIn && isLoggingIn) return '/home';

      return null;
    },
  );
});
