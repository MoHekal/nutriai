import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/progress_dots.dart';
import 'allergy_selection_page.dart';
import 'dietary_preferences_page.dart';
import 'goal_selection_page.dart';
import 'profile_setup_page.dart';
import 'welcome_page.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late PageController _pageController;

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

  void _goToPage(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
    ref.read(onboardingProvider.notifier).setPage(page);
  }

  void _nextPage() {
    final data = ref.read(onboardingProvider);
    if (data.currentPage < OnboardingNotifier.totalPages - 1) {
      _goToPage(data.currentPage + 1);
    }
  }

  void _previousPage() {
    final data = ref.read(onboardingProvider);
    if (data.currentPage > 0) {
      _goToPage(data.currentPage - 1);
    }
  }

  Future<void> _finish() async {
    final success =
        await ref.read(onboardingProvider.notifier).submitOnboarding();
    if (success && mounted) {
      context.go(RouteNames.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(onboardingProvider);
    final isLastPage =
        data.currentPage == OnboardingNotifier.totalPages - 1;
    final isFirstPage = data.currentPage == 0;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Progress dots at top
            if (data.currentPage > 0) ...[
              const SizedBox(height: AppSpacing.md),
              ProgressDots(
                currentPage: data.currentPage,
                totalPages: OnboardingNotifier.totalPages,
              ),
            ],

            // Pages
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (page) {
                  ref.read(onboardingProvider.notifier).setPage(page);
                },
                children: [
                  WelcomePage(onGetStarted: _nextPage),
                  const ProfileSetupPage(),
                  const GoalSelectionPage(),
                  const DietaryPreferencesPage(),
                  const AllergySelectionPage(),
                ],
              ),
            ),

            // Error message
            if (data.error != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius:
                        BorderRadius.circular(AppSpacing.borderRadiusSmall),
                  ),
                  child: Text(
                    data.error!,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.error,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),

            // Bottom navigation buttons (hidden on welcome page)
            if (data.currentPage > 0)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    // Back button
                    if (!isFirstPage)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _previousPage,
                          child: const Text('Back'),
                        ),
                      ),
                    if (!isFirstPage && !isLastPage)
                      const SizedBox(width: AppSpacing.md),
                    // Next / Finish button
                    Expanded(
                      flex: isFirstPage ? 1 : 2,
                      child: ElevatedButton(
                        onPressed: data.isSubmitting
                            ? null
                            : (isLastPage ? _finish : _nextPage),
                        child: data.isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(isLastPage ? 'Complete Setup' : 'Next'),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
