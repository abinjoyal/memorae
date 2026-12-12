import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memorae/app/router/route_names.dart';
import 'package:memorae/core/constants/storage_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Performs lightweight splash startup tasks and resolves the initial target route.
final splashInitProvider = FutureProvider.autoDispose<String>((ref) async {
  final results = await Future.wait([
    Future<void>.delayed(const Duration(milliseconds: 1500)),
    SharedPreferences.getInstance(),
  ]);

  final prefs = results[1] as SharedPreferences;
  final isOnboardingCompleted =
      prefs.getBool(StorageConstants.keyOnboardingCompleted) ?? false;

  return isOnboardingCompleted ? RouteNames.folders : RouteNames.onboarding;
});
