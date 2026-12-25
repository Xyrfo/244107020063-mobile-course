import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/routes.dart';
import 'features/ai_chat/presentation/pages/chat_page.dart';
import 'features/announcements/presentation/pages/announcement_detail_page.dart';
import 'features/announcements/presentation/pages/home_page.dart';
import 'features/announcements/presentation/pages/saved_page.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/providers/auth_providers.dart';
import 'features/preferences/presentation/providers/preferences_providers.dart';
import 'features/profile/presentation/pages/profile_page.dart';
import 'infrastructure/auth_refresh_notifier.dart';
import 'infrastructure/theme.dart';
import 'shared/app_shell.dart';

final _router = GoRouter(
  initialLocation: AppRoutes.home,
  refreshListenable: authRefreshNotifier,
  redirect: (context, state) {
    final container = ProviderScope.containerOf(context, listen: false);
    final loggedIn = container.read(authStateProvider).asData?.value ?? false;
    final goingLogin = state.matchedLocation == AppRoutes.login;
    if (!loggedIn && !goingLogin) return AppRoutes.login;
    if (loggedIn && goingLogin) return AppRoutes.home;
    return null;
  },
  routes: [
    GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginPage()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: AppRoutes.home, builder: (_, _) => const HomePage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.saved,
              builder: (_, _) => const SavedPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.profile,
              builder: (_, _) => const ProfilePage(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(path: AppRoutes.chat, builder: (_, _) => const ChatPage()),
    GoRoute(
      path: '${AppRoutes.announcement}/:id',
      builder: (_, state) =>
          AnnouncementDetailPage(id: state.pathParameters['id'] ?? ''),
    ),
  ],
);

class CampusNotifyApp extends ConsumerWidget {
  const CampusNotifyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(authStateProvider, (previous, next) {
      authRefreshNotifier.refresh();
    });
    final preferences = ref.watch(preferencesProvider).asData?.value;
    final darkMode = preferences?.darkMode ?? false;

    return MaterialApp.router(
      title: 'Campus Notify',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
    );
  }
}
