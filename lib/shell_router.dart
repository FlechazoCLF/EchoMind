import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'pages/ai/ai_page.dart';
import 'pages/category/category_page.dart';
import 'pages/home/home_page.dart';
import 'pages/memory/add_memory_page.dart';
import 'pages/memory/memory_page.dart';
import 'pages/profile/profile_page.dart';
import 'pages/profile/settings_page.dart';
import 'pages/recall/recall_page.dart';

final GoRouter shellRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) => ShellScreen(child: child),
      routes: [
        GoRoute(
          path: '/',
          name: 'home',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: HomePage()),
        ),
        GoRoute(
          path: '/memory',
          name: 'memory',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: MemoryPage()),
        ),
        GoRoute(
          path: '/add-memory',
          name: 'add-memory',
          builder: (context, state) {
            return AddMemoryPage(
              initialContent: state.extra is String ? state.extra as String : null,
            );
          },
        ),
        GoRoute(
          path: '/ai',
          name: 'ai',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: AiPage()),
        ),
        GoRoute(
          path: '/category',
          name: 'category',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: CategoryPage()),
        ),
        GoRoute(
          path: '/profile',
          name: 'profile',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: ProfilePage()),
        ),
        GoRoute(
          path: '/profile/settings',
          name: 'settings',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: SettingsPage()),
        ),
      ],
    ),
    GoRoute(
      path: '/recall',
      name: 'recall',
      builder: (context, state) => const RecallPage(),
    ),
  ],
);

class ShellScreen extends StatelessWidget {
  const ShellScreen({super.key, required this.child});

  final Widget child;

  int _indexForLocation(String location) {
    if (location.startsWith('/memory') || location.startsWith('/add-memory')) {
      return 1;
    }
    if (location.startsWith('/ai')) return 2;
    if (location.startsWith('/category')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final currentIndex = _indexForLocation(location);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go('/');
              break;
            case 1:
              context.go('/memory');
              break;
            case 2:
              context.go('/ai');
              break;
            case 3:
              context.go('/category');
              break;
            case 4:
              context.go('/profile');
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: '首页',
          ),
          NavigationDestination(
            icon: Icon(Icons.library_books_outlined),
            selectedIcon: Icon(Icons.library_books),
            label: '记忆库',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome),
            label: 'AI',
          ),
          NavigationDestination(
            icon: Icon(Icons.category_outlined),
            selectedIcon: Icon(Icons.category),
            label: '分类',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: '我的',
          ),
        ],
      ),
    );
  }
}
