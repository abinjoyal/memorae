import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memorae/core/constants/storage_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Total number of onboarding slides.
const int onboardingPageCount = 3;

/// Manages the active onboarding page index and completion persistence.
class OnboardingNotifier extends AutoDisposeNotifier<int> {
  @override
  int build() => 0;

  void setPage(int index) {
    if (index < 0 || index >= onboardingPageCount) return;
    state = index;
  }

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(StorageConstants.keyOnboardingCompleted, true);
  }
}

/// Provides the current onboarding page index and completion actions.
final onboardingProvider =
    NotifierProvider.autoDispose<OnboardingNotifier, int>(
  OnboardingNotifier.new,
);

