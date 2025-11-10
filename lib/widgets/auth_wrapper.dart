import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../plugins/app_provider.dart';

class AuthWrapper extends ConsumerWidget {
  final Widget child;
  final bool requireAuth;

  const AuthWrapper({
    super.key,
    required this.child,
    this.requireAuth = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAuthenticated = ref.watch(isAuthenticatedProvider);
    final appState = ref.watch(appNotifierProvider);

    // Show loading indicator while checking authentication
    if (appState.isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // If authentication is required and user is not authenticated
    if (requireAuth && !isAuthenticated) {
      // Redirect to login after a brief delay to avoid immediate navigation
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed('/login');
      });
      
      // Show a temporary screen while redirecting
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Redirecting to login...'),
            ],
          ),
        ),
      );
    }

    // If user is authenticated but trying to access login/signup pages
    if (isAuthenticated && !requireAuth) {
      // Redirect to home after a brief delay
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed('/home');
      });
      
      // Show a temporary screen while redirecting
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Redirecting to home...'),
            ],
          ),
        ),
      );
    }

    // User is authenticated and accessing protected route, or not authenticated and accessing public route
    return child;
  }
} 