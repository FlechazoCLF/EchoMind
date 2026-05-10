import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'pages/home/home_page.dart';
import 'pages/memory/memory_page.dart';
import 'pages/memory/add_memory_page.dart';
import 'pages/ai/ai_page.dart';
import 'pages/category/category_page.dart';
import 'pages/profile/profile_page.dart';

final router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/memory',
      builder: (context, state) => const MemoryPage(),
    ),
    GoRoute(
      path: '/add-memory',
      builder: (context, state) => const AddMemoryPage(),
    ),
    GoRoute(
      path: '/ai',
      builder: (context, state) => const AiPage(),
    ),
    GoRoute(
      path: '/category',
      builder: (context, state) => const CategoryPage(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfilePage(),
    ),
  ],
);