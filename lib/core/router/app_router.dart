import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/auth/providers/auth_provider.dart';
import '../../presentation/auth/screens/login_screen.dart';
import '../../presentation/auth/screens/signup_screen.dart';
import '../../presentation/auth/screens/forgot_password_screen.dart';
import '../../presentation/home/screens/home_screen.dart';
import '../../presentation/onboarding/screens/onboarding_screen.dart';
import '../../presentation/pantry/screens/add_pantry_item_screen.dart';
import '../../presentation/grocery/screens/grocery_list_screen.dart';
import '../providers/shared_prefs_provider.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final isFirstLaunch = !(ref.watch(onboardingCompleteProvider));

  return GoRouter(
    initialLocation: isFirstLaunch ? '/onboarding' : '/',
    routes: [
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/add-pantry-item',
        name: 'add-pantry-item',
        builder: (context, state) => const AddPantryItemScreen(),
      ),
      GoRoute(
        path: '/grocery-list/:id',
        name: 'grocery-list',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return GroceryListScreen(listId: id);
        },
      ),
    ],
    redirect: (context, state) {
      if (isFirstLaunch) {
        if (state.uri.toString() == '/onboarding') return null;
        return '/onboarding';
      }

      if (authState.isLoading) return null;

      final isAuth = authState.value != null;
      final isLoggingIn =
          state.uri.toString() == '/login' ||
          state.uri.toString() == '/signup' ||
          state.uri.toString() == '/forgot-password';

      if (!isFirstLaunch && state.uri.toString() == '/onboarding') {
        return isAuth ? '/' : '/login';
      }

      if (!isAuth && !isLoggingIn) {
        return '/login';
      }

      if (isAuth && isLoggingIn) {
        return '/';
      }

      return null;
    },
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Route not found: ${state.uri.toString()}')),
    ),
  );
});
