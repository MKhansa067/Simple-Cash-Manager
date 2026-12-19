import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers.dart';
import 'features/main_shell.dart';
import 'features/add_transaction/add_transaction_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/widgets/notification_drafts_screen.dart';
import 'features/widgets/quick_widget_home_screen.dart';
import 'package:go_router/go_router.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/home',
        builder: (context, state) => const MainShell(),
      ),
      GoRoute(
        path: '/add-tx',
        builder: (context, state) => const AddTransactionScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/notifications-drafts',
        builder: (context, state) => const NotificationDraftsScreen(),
      ),
      GoRoute(
        path: '/quick-widget',
        builder: (context, state) => const QuickWidgetHomeScreen(),
      ),
    ],
  );
});
