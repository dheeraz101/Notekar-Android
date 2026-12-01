import 'package:flutter/material.dart';
import 'package:notekar/services/nk_haptics.dart';
import 'package:notekar/utils/nk_icons.dart';
import 'package:notekar/utils/nk_tokens.dart';

/// 3-card onboarding flow introducing NoteKar's chronometer,
/// one-tap interaction, and offline-first privacy.
class OnboardingCoordinator extends StatefulWidget {
  const OnboardingCoordinator({super.key, required this.onComplete});

  /// Called when the user skips or finishes onboarding.
  final VoidCallback onComplete;

  @override
  State<OnboardingCoordinator> createState() => _OnboardingCoordinatorState();
}

class _OnboardingCoordinatorState extends State<OnboardingCoordinator> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _demoRunning = false;

  static const int _pageCount = 3;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _handleSkip() {
    NkHaptics.light();
    widget.onComplete();
  }

  void _handleNext() {
    NkHaptics.light();
    if (_currentPage < _pageCount - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onComplete();
    }
  }

  void _toggleDemo() {
    NkHaptics.light();
    setState(() {
      _demoRunning = !_demoRunning;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: TextButton(
                  onPressed: _handleSkip,
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  child: Text(
                    'Skip',
                    style: NkTypo.headline(colors.onSurfaceVariant),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                children: [
                  _OnboardingCard(
                    icon: NkIcons.timer,
                    title: 'Your time, beautifully tracked',
                    subtitle:
                        'A distraction-free chronometer built for focus and clarity.',
                    colors: colors,
                  ),
                  _OnboardingCard(
                    icon: _demoRunning ? NkIcons.stop : NkIcons.play,
                    title: 'Tap once to start',
                    subtitle: _demoRunning
                        ? 'Running — tap again to pause the demo.'
                        : 'Try it right here: tap the button below.',
                    colors: colors,
                    interactiveChild: FilledButton.tonalIcon(
                      onPressed: _toggleDemo,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      icon: Icon(_demoRunning ? NkIcons.stop : NkIcons.play),
                      label: Text(_demoRunning ? 'Stop Demo' : 'Start Demo'),
                    ),
                  ),
                  _OnboardingCard(
                    icon: NkIcons.lock,
                    title: 'Everything stays on your phone',
                    subtitle:
                        '100% offline-first. Zero telemetry, zero accounts, total privacy.',
                    colors: colors,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_pageCount, (index) {
                      final active = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 20 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active
                              ? colors.primary
                              : colors.outlineVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _handleNext,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(48, 52),
                      ),
                      child: Text(
                        _currentPage == _pageCount - 1 ? 'Get Started' : 'Next',
                        style: NkTypo.headline(colors.onPrimary),
                      ),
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

class _OnboardingCard extends StatelessWidget {
  const _OnboardingCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.colors,
    this.interactiveChild,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final ColorScheme colors;
  final Widget? interactiveChild;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Icon(icon, size: 40, color: colors.onPrimaryContainer),
          ),
          const SizedBox(height: 32),
          Text(
            title,
            textAlign: TextAlign.center,
            style: NkTypo.title(colors.onSurface),
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: NkTypo.body(colors.onSurfaceVariant),
          ),
          if (interactiveChild != null) ...[
            const SizedBox(height: 24),
            interactiveChild!,
          ],
        ],
      ),
    );
  }
}
