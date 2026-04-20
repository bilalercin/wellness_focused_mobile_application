import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/services/local_storage_service.dart';
import 'home_shell.dart';

class LaunchGate extends StatefulWidget {
  const LaunchGate({super.key});

  @override
  State<LaunchGate> createState() => _LaunchGateState();
}

enum _LaunchStage { splash, onboarding, home }

class _LaunchGateState extends State<LaunchGate> {
  _LaunchStage _stage = _LaunchStage.splash;
  final _pageController = PageController();
  int _pageIndex = 0;

  static const _pages = [
    _OnboardingContent(
      title: 'Welcome to Welness',
      description:
          'A calm wellness companion where nutrition, movement, posture, and mindfulness coaches live in one place.',
      icon: Icons.spa_rounded,
    ),
    _OnboardingContent(
      title: 'Choose the right coach',
      description:
          'Start a focused conversation with a dietitian, fitness coach, pilates coach, or yoga teacher based on your goal.',
      icon: Icons.groups_rounded,
    ),
    _OnboardingContent(
      title: 'Continue anytime',
      description:
          'Your conversations stay on the device so you can return to past guidance and keep the same context going.',
      icon: Icons.history_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _prepareLaunch();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _prepareLaunch() async {
    final storage = context.read<LocalStorageService>();
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    final hasSeenOnboarding = await storage.hasSeenOnboarding();

    if (!mounted) {
      return;
    }

    setState(() {
      _stage = hasSeenOnboarding ? _LaunchStage.home : _LaunchStage.onboarding;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 360),
      child: switch (_stage) {
        _LaunchStage.splash => const _SplashView(),
        _LaunchStage.home => const HomeShell(),
        _LaunchStage.onboarding => _OnboardingView(
          pageController: _pageController,
          pageIndex: _pageIndex,
          pages: _pages,
          onPageChanged: (index) => setState(() => _pageIndex = index),
          onPrimaryPressed: _handlePrimaryAction,
          onSkip: _finishOnboarding,
        ),
      },
    );
  }

  Future<void> _handlePrimaryAction() async {
    if (_pageIndex < _pages.length - 1) {
      await _pageController.nextPage(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
      return;
    }

    await _finishOnboarding();
  }

  Future<void> _finishOnboarding() async {
    await context.read<LocalStorageService>().markOnboardingSeen();
    if (!mounted) {
      return;
    }

    setState(() {
      _stage = _LaunchStage.home;
    });
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF7F3EA), Color(0xFFE9F2EE)],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 116,
                width: 116,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.86),
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x16000000),
                      blurRadius: 28,
                      offset: Offset(0, 14),
                    ),
                  ],
                ),
                child: Image.asset('assets/branding/app_logo.png'),
              ),
              const SizedBox(height: 24),
              Text(
                'Welness',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 36,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Move gently. Eat well. Stay grounded.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingView extends StatelessWidget {
  const _OnboardingView({
    required this.pageController,
    required this.pageIndex,
    required this.pages,
    required this.onPageChanged,
    required this.onPrimaryPressed,
    required this.onSkip,
  });

  final PageController pageController;
  final int pageIndex;
  final List<_OnboardingContent> pages;
  final ValueChanged<int> onPageChanged;
  final Future<void> Function() onPrimaryPressed;
  final Future<void> Function() onSkip;

  @override
  Widget build(BuildContext context) {
    final isLastPage = pageIndex == pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: onSkip,
                  child: const Text('Skip'),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: pageController,
                  itemCount: pages.length,
                  onPageChanged: onPageChanged,
                  itemBuilder: (context, index) {
                    final page = pages[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 132,
                          width: 132,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF5AA98C), Color(0xFFCB8B67)],
                            ),
                            borderRadius: BorderRadius.circular(36),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x18000000),
                                blurRadius: 24,
                                offset: Offset(0, 12),
                              ),
                            ],
                          ),
                          child: Icon(
                            page.icon,
                            color: Colors.white,
                            size: 58,
                          ),
                        ),
                        const SizedBox(height: 34),
                        Text(
                          page.title,
                          textAlign: TextAlign.center,
                          style: Theme.of(
                            context,
                          ).textTheme.headlineMedium?.copyWith(fontSize: 32),
                        ),
                        const SizedBox(height: 16),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 320),
                          child: Text(
                            page.description,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(pages.length, (index) {
                  final isActive = index == pageIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: isActive ? 28 : 8,
                    decoration: BoxDecoration(
                      color: isActive
                          ? const Color(0xFF0E7C66)
                          : const Color(0xFFD4DED7),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onPrimaryPressed,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  child: Text(isLastPage ? 'Start with Welness' : 'Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingContent {
  const _OnboardingContent({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;
}
