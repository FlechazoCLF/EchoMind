import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'pages/home/home_page.dart';
import 'pages/memory/memory_page.dart';
import 'pages/memory/add_memory_page.dart';
import 'pages/ai/ai_page.dart';
import 'pages/category/category_page.dart';
import 'pages/profile/profile_page.dart';

final GoRouter shellRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return ShellScreen(child: child);
      },
      routes: [
        GoRoute(
          path: '/',
          name: 'home',
          pageBuilder: (context, state) => NoTransitionPage(child: const HomePage()),
        ),
        GoRoute(
          path: '/memory',
          name: 'memory',
          pageBuilder: (context, state) => NoTransitionPage(child: const MemoryPage()),
        ),
        GoRoute(
          path: '/add-memory',
          name: 'add-memory',
          pageBuilder: (context, state) => NoTransitionPage(child: const AddMemoryPage()),
        ),
        GoRoute(
          path: '/ai',
          name: 'ai',
          pageBuilder: (context, state) => NoTransitionPage(child: const AiPage()),
        ),
        GoRoute(
          path: '/category',
          name: 'category',
          pageBuilder: (context, state) => NoTransitionPage(child: const CategoryPage()),
        ),
        GoRoute(
          path: '/profile',
          name: 'profile',
          pageBuilder: (context, state) => NoTransitionPage(child: const ProfilePage()),
        ),
      ],
    ),
  ],
);

class ShellScreen extends StatefulWidget {
  const ShellScreen({Key? key, required this.child}) : super(key: key);

  final Widget child;

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _currentIndex = 0;

  final List<String> _locationByIndex = [
    '/',
    '/memory',
    '/ai',
    '/category',
    '/profile',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _currentIndex = index;
          });
          context.go(_locationByIndex[index]);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: '首页',
          ),
          NavigationDestination(
            icon: Icon(Icons.book_outlined),
            selectedIcon: Icon(Icons.book),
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
            icon: Icon(Icons.person_outlined),
            selectedIcon: Icon(Icons.person),
            label: '我的',
          ),
        ],
      ),
    );
  }
}