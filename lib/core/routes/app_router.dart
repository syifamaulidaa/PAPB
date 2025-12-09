// lib/core/routes/app_router.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:grow_stroberi/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:grow_stroberi/features/auth/presentation/pages/login_page.dart';
import 'package:grow_stroberi/features/auth/presentation/pages/register_page.dart';
import 'package:grow_stroberi/features/auth/presentation/pages/splash_page.dart';

// Shell dan Home
import 'package:grow_stroberi/features/home/presentation/pages/main_navigation_shell.dart';
import 'package:grow_stroberi/features/home/presentation/pages/home_page.dart';

// Guide
import 'package:grow_stroberi/features/guide/presentation/pages/guide_list_page.dart';
import 'package:grow_stroberi/features/guide/presentation/pages/guide_detail_page.dart';

// Reminder
import 'package:grow_stroberi/features/reminder/presentation/pages/reminder_list_page.dart';
import 'package:grow_stroberi/features/reminder/presentation/pages/add_edit_reminder_page.dart';

// Troubleshoot
import 'package:grow_stroberi/features/troubleshoot/presentation/pages/troubleshoot_page.dart';

// ⭐ BARU — Profile Pages
import 'package:grow_stroberi/features/profile/presentation/pages/profile_page.dart';
import 'package:grow_stroberi/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:grow_stroberi/features/profile/presentation/pages/photo_gallery_page.dart';

class AppRouter {
  final AuthBloc authBloc;

  AppRouter({required this.authBloc});

  late final GoRouter router = GoRouter(
    initialLocation: '/splash',
    routes: [
      // ----- AUTH ROUTES -----
      GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(path: '/register', builder: (context, state) => const RegisterPage()),

      // ===============================================================
      // ⭐ BARU — PROFILE ROUTES (TANPA BOTTOM NAV)
      // ===============================================================
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfilePage(),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (context, state) => const EditProfilePage(),
          ),
          GoRoute(
            path: 'photos',
            builder: (context, state) => const PhotoGalleryPage(),
          ),
        ],
      ),

      // ===============================================================
      // SHELL ROUTE (BOTTOM NAVIGATION)
      // ===============================================================
      ShellRoute(
        builder: (context, state, child) {
          HomeTab currentTab = HomeTab.home;
          final path = state.matchedLocation;

          if (path.startsWith('/home/guides')) {
            currentTab = HomeTab.guides;
          } else if (path.startsWith('/home/reminders')) {
            currentTab = HomeTab.reminders;
          } else if (path.startsWith('/home/troubleshoot')) {
            currentTab = HomeTab.troubleshoot;
          }

          return MainNavigationShell(
            child: child,
            selectedTab: currentTab,
          );
        },

        routes: [
          // ---- HOME TAB ----
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomePage(),
          ),

          // ---- GUIDES TAB ----
          GoRoute(
            path: '/home/guides',
            builder: (context, state) => const GuideListPage(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) => GuideDetailPage(
                  id: state.pathParameters['id']!,
                ),
              ),
            ],
          ),

          // ---- REMINDERS TAB ----
          GoRoute(
            path: '/home/reminders',
            builder: (context, state) => const ReminderListPage(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const AddEditReminderPage(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) => AddEditReminderPage(
                  reminderId: int.tryParse(state.pathParameters['id'] ?? ''),
                ),
              ),
            ],
          ),

          // ---- TROUBLESHOOT TAB ----
          GoRoute(
            path: '/home/troubleshoot',
            builder: (context, state) => const TroubleshootPage(),
          ),
        ],
      ),
    ],

    // ===============================================================
    // REDIRECT LOGIC (TIDAK BERUBAH)
    // ===============================================================
    redirect: (BuildContext context, GoRouterState state) {
      final authState = authBloc.state;

      final loggingIn = state.matchedLocation == '/login';
      final registering = state.matchedLocation == '/register';
      final splashing = state.matchedLocation == '/splash';

      final isInShell = state.matchedLocation.startsWith('/home');

      if (authState is AuthUnauthenticated && !loggingIn && !registering) {
        return '/login';
      }

      if (authState is AuthAuthenticated &&
          (loggingIn || registering || splashing)) {
        return '/home';
      }

      return null;
    },

    refreshListenable: GoRouterRefreshStream(authBloc.stream),
  );
}

// STREAM WATCHER
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
          (_) => notifyListeners(),
    );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
