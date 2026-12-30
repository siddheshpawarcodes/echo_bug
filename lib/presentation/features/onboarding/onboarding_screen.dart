import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/repository_providers.dart';
import '../../../core/di/usecase_providers.dart';
import '../../../core/theme/app_theme.dart';

class _Slide {
  const _Slide({required this.icon, required this.title, required this.description});
  final IconData icon;
  final String title;
  final String description;
}

const _slides = [
  _Slide(
    icon: Icons.mic_rounded,
    title: 'Record or pick a file',
    description: 'Capture audio right in the app, or bring in an existing recording to enhance.',
  ),
  _Slide(
    icon: Icons.equalizer_rounded,
    title: 'Choose a Backdrop',
    description: 'Backdrops are saved background-music profiles — pick one, or create your own.',
  ),
  _Slide(
    icon: Icons.layers_rounded,
    title: 'Batch or Dataset',
    description: 'Process one file, up to 50 at once, or a whole folder — same great result every time.',
  ),
  _Slide(
    icon: Icons.library_music_rounded,
    title: 'Find it in your Library',
    description: 'Every export lands in your Library, ready to replay, rename, or share.',
  ),
];

/// First-run walkthrough. Shown once, automatically, before
/// [AppSettings.hasSeenOnboarding] is set; also reachable any time from
/// Settings → "Show app walkthrough".
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isLast => _page == _slides.length - 1;

  Future<void> _finish() async {
    final settings = await ref.read(settingsRepositoryProvider).get();
    if (!settings.hasSeenOnboarding) {
      await ref.read(updateSettingsUseCaseProvider).call(settings.copyWith(hasSeenOnboarding: true));
    }
    // On first run there is no router yet; saving the flag is what moves on.
    if (mounted && (GoRouter.maybeOf(context)?.canPop() ?? false)) context.pop();
  }

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _controller.nextPage(duration: const Duration(milliseconds: 260), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(Spacing.sm),
                child: TextButton(onPressed: _finish, child: const Text('Skip')),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => _SlideView(slide: _slides[i], colors: colors),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.lg, 0, Spacing.lg, Spacing.lg),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < _slides.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: i == _page ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _page ? colors.primary : colors.border,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: Spacing.lg),
                  FilledButton(
                    onPressed: _next,
                    child: Text(_isLast ? 'Get started' : 'Next'),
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

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide, required this.colors});
  final _Slide slide;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
      padding: const EdgeInsets.all(Spacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [colors.gradientStart, colors.gradientEnd]),
            ),
            child: Icon(slide.icon, size: 56, color: AppColors.ink),
          ),
          const SizedBox(height: Spacing.xl),
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: Spacing.sm),
          Text(
            slide.description,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: colors.textSecondary, height: 1.4),
          ),
        ],
      ),
      ),
    );
  }
}
