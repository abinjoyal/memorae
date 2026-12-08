import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memorae/app/router/app_router.dart';

// Application-level Riverpod providers only.
// Feature-specific providers belong in their respective feature folders.

/// Provides the singleton [GoRouter] instance for the application.
final appRouterProvider = Provider<GoRouter>((ref) {
  return createAppRouter();
});

