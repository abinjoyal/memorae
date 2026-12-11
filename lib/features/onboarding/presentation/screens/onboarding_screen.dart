import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memorae/app/router/route_names.dart';
import 'package:memorae/core/constants/app_constants.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:memorae/features/onboarding/presentation/widgets/onboarding_indicator.dart';
import 'package:memorae/features/onboarding/presentation/widgets/onboarding_navigation.dart';
import 'package:memorae/features/onboarding/presentation/widgets/onboarding_page.dart';

/// Three-step onboarding flow introducing MEMORAE's core capabilities.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const List<OnboardingPageData> _pages = [
    OnboardingPageData(
      title: 'All Documents in One Place',
      description:
          'Store your important documents securely in one convenient place.',
      illustrationType: OnboardingIllustrationType.documentsVault,
    ),
    OnboardingPageData(
      title: 'Organize Your Documents',
      description:
          'Create custom folders and keep all your documents organized your way.',
      illustrationType: OnboardingIllustrationType.organizedFolders,
    ),
    OnboardingPageData(
      title: 'Never Miss an Expiry Date',
      description:
          'Get timely reminders before your important documents expire.',
      illustrationType: OnboardingIllustrationType.expiryReminders,
    ),
  ];

  late final PageController _pageController;
  bool _isCompleting = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    if (index < 0 || index >= _pages.length) return;
    _pageController.animateToPage(
      index,
      duration: AppConstants.defaultAnimationDuration,
      curve: Curves.easeInOutCubic,
    );
  }

  Future<void> _finishOnboarding() async {
    if (_isCompleting) return;
    setState(() => _isCompleting = true);

    await ref.read(onboardingProvider.notifier).completeOnboarding();
    if (!mounted) return;
    context.go(RouteNames.folders);
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(onboardingProvider);

    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: AppDimensions.spacingLg),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) {
                  ref.read(onboardingProvider.notifier).setPage(index);
                },
                itemBuilder: (context, index) {
                  return OnboardingPage(data: _pages[index]);
                },
              ),
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            OnboardingIndicator(
              pageCount: _pages.length,
              currentIndex: currentIndex,
            ),
            const SizedBox(height: AppDimensions.spacingXl),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.screenPadding,
              ),
              child: OnboardingNavigation(
                currentIndex: currentIndex,
                pageCount: _pages.length,
                isCompleting: _isCompleting,
                onBack: () => _goToPage(currentIndex - 1),
                onNext: () => _goToPage(currentIndex + 1),
                onSkip: _finishOnboarding,
                onGetStarted: _finishOnboarding,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingXl),
          ],
        ),
      ),
    );
  }
}

