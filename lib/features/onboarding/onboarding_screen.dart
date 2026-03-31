import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qibla/core/theme/app_theme.dart';
import 'package:qibla/providers/location_provider.dart';
import 'package:qibla/providers/prayer_times_provider.dart';
import 'package:qibla/services/audio_manager_service.dart';
import 'package:qibla/services/notification_service.dart';
import 'package:qibla/shared/widgets/neumorphic_button.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  int get _totalPages => Platform.isAndroid ? 4 : 3;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    final storage = ref.read(storageProvider);
    await storage.setOnboardingComplete(true);

    final loc = ref.read(locationProvider);
    if (loc.hasLocation) {
      ref
          .read(prayerTimesProvider.notifier)
          .calculate(loc.latitude!, loc.longitude!);
    }

    if (mounted) {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _currentPage = i),
                children: [
                  _WelcomePage(onNext: _nextPage),
                  _LocationPage(onNext: _nextPage, ref: ref),
                  _NotificationPage(onNext: _nextPage),
                  if (Platform.isAndroid) _DndPage(onNext: _nextPage),
                ],
              ),
            ),

            // Page dots
            Padding(
              padding: EdgeInsets.only(bottom: 32),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_totalPages, (i) {
                  final isActive = i == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: EdgeInsets.symmetric(horizontal: 4),
                    width: isActive ? 28 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color:
                          isActive
                              ? context.colors.accentPrimary
                              : context.colors.textDimmed,
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Onboarding Pages ───

class _WelcomePage extends StatelessWidget {
  final VoidCallback onNext;
  const _WelcomePage({required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // App icon
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: context.colors.accentGradient,
              boxShadow: [
                BoxShadow(
                  color: context.colors.accentPrimary.withValues(alpha: 0.3),
                  blurRadius: 40,
                  spreadRadius: -10,
                ),
              ],
            ),
            child: Icon(
              Icons.explore_rounded,
              color: Colors.white,
              size: 56,
            ),
          ),
          SizedBox(height: 40),
          ShaderMask(
            shaderCallback:
                (bounds) => context.colors.accentGradient.createShader(bounds),
            child: Text(
              'Qibla',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Prayer Times & Qibla Direction',
            style: TextStyle(color: context.colors.textSecondary, fontSize: 16),
          ),
          SizedBox(height: 8),
           Text(
            'Accurate offline calculations.\nNo internet required.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.colors.textDimmed,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          SizedBox(height: 48),
          NeuButton(
            text: 'Get Started',
            icon: Icons.arrow_forward_rounded,
            isFullWidth: true,
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}

class _LocationPage extends StatelessWidget {
  final VoidCallback onNext;
  final WidgetRef ref;

  const _LocationPage({required this.onNext, required this.ref});

  @override
  Widget build(BuildContext context) {
    final loc = ref.watch(locationProvider);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.colors.surface,
              boxShadow: context.colors.raised(),
            ),
            child:  Icon(
              Icons.location_on_rounded,
              color: context.colors.accentPrimary,
              size: 48,
            ),
          ),
          SizedBox(height: 32),
              Text(
            'Location Access',
            style: TextStyle(
              color: context.colors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12),
           Text(
            'We need your location to calculate accurate prayer times and Qibla direction.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.colors.textSecondary,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          SizedBox(height: 36),

          if (loc.hasLocation) ...[
            Container(
              padding: EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: context.colors.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: context.colors.success.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                   Icon(
                    Icons.check_circle_rounded,
                    color: context.colors.success,
                  ),
                  SizedBox(width: 10),
                  Text(
                    loc.locationName ?? 'Location set',
                    style:  TextStyle(
                      color: context.colors.success,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),
          ],

          if (loc.isLoading)
             CircularProgressIndicator(color: context.colors.accentPrimary)
          else
            NeuButton(
              text: loc.hasLocation ? 'Continue' : 'Allow Location',
              icon:
                  loc.hasLocation
                      ? Icons.arrow_forward_rounded
                      : Icons.my_location_rounded,
              isFullWidth: true,
              onPressed: () async {
                if (loc.hasLocation) {
                  onNext();
                } else {
                  await ref.read(locationProvider.notifier).requestLocation();
                  if (ref.read(locationProvider).hasLocation) {
                    onNext();
                  }
                }
              },
            ),

          if (loc.error != null) ...[
            SizedBox(height: 12),
            Text(
              loc.error!,
              style:  TextStyle(color: context.colors.error, fontSize: 13),
            ),
          ],

          SizedBox(height: 16),
          TextButton(
            onPressed: onNext,
            child:  Text(
              'Skip for now',
              style: TextStyle(color: context.colors.textDimmed),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationPage extends StatefulWidget {
  final VoidCallback onNext;

  const _NotificationPage({required this.onNext});

  @override
  State<_NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<_NotificationPage> {
  bool _granted = false;
  bool _loading = false;

  Future<void> _requestPermission() async {
    setState(() => _loading = true);
    final notifService = NotificationService();
    await notifService.initialize();
    final granted = await notifService.requestPermission();
    setState(() {
      _granted = granted;
      _loading = false;
    });
    if (granted) {
      widget.onNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.colors.surface,
              boxShadow: context.colors.raised(),
            ),
            child:  Icon(
              Icons.notifications_active_rounded,
              color: context.colors.info,
              size: 48,
            ),
          ),
          SizedBox(height: 32),
           Text(
            'Prayer Notifications',
            style: TextStyle(
              color: context.colors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12),
           Text(
            'Get notified for each prayer time so you never miss a prayer.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.colors.textSecondary,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          SizedBox(height: 36),
          if (_loading)
             CircularProgressIndicator(color: context.colors.accentPrimary)
          else
            NeuButton(
              text: _granted ? 'Continue' : 'Enable Notifications',
              icon: Icons.notifications_rounded,
              isFullWidth: true,
              onPressed: _granted ? widget.onNext : _requestPermission,
            ),
          SizedBox(height: 16),
          TextButton(
            onPressed: widget.onNext,
            child:  Text(
              'Skip',
              style: TextStyle(color: context.colors.textDimmed),
            ),
          ),
        ],
      ),
    );
  }
}

class _DndPage extends StatelessWidget {
  final VoidCallback onNext;
  const _DndPage({required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.colors.surface,
              boxShadow: context.colors.raised(),
            ),
            child:  Icon(
              Icons.do_not_disturb_on_rounded,
              color: context.colors.warning,
              size: 48,
            ),
          ),
          SizedBox(height: 32),
           Text(
            'Auto-Silence',
            style: TextStyle(
              color: context.colors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12),
           Text(
            'Automatically silence your device during prayer times. You can configure this in Settings.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.colors.textSecondary,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          SizedBox(height: 36),
          NeuButton(
            text: 'Grant DND Access',
            icon: Icons.settings_rounded,
            isFullWidth: true,
            onPressed: () => AudioManagerService.openDndSettings(),
          ),
          SizedBox(height: 16),
          NeuButton(
            text: 'Done',
            isFullWidth: true,
            gradient:  LinearGradient(
              colors: [context.colors.surfaceLight, context.colors.surface],
            ),
            onPressed: onNext,
            child:  Text(
              'Continue',
              style: TextStyle(
                color: context.colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
