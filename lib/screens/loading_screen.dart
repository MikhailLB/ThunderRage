import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/assets.dart';
import '../core/theme.dart';
import 'main_menu_screen.dart';

/// First screen the player sees. Supports both portrait and landscape (it picks
/// the matching artwork), shows an animated "Loading..." label and a horizontal
/// progress bar that fills left-to-right. The bar reaches 100% only at the very
/// last moment, right before the game launches.
class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with TickerProviderStateMixin {
  late final AnimationController _progressCtrl;
  late final AnimationController _dotsCtrl;
  bool _launching = false;

  @override
  void initState() {
    super.initState();

    _dotsCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _progressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );

    // Ease up to 90% to mimic real loading, then snap to 100% just before
    // launching so the bar is only ever full at the final instant.
    _progressCtrl.animateTo(0.9, curve: Curves.easeOut).whenComplete(_finish);
    _progressCtrl.addListener(() => setState(() {}));
  }

  Future<void> _finish() async {
    if (_launching) return;
    _launching = true;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    await _progressCtrl.animateTo(1.0, duration: const Duration(milliseconds: 380));
    await Future<void>.delayed(const Duration(milliseconds: 220));

    if (!mounted) return;
    // From here on the game is strictly portrait.
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, _, _) => const MainMenuScreen(),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _progressCtrl.dispose();
    _dotsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepNight,
      body: OrientationBuilder(
        builder: (context, orientation) {
          final isPortrait = orientation == Orientation.portrait;
          return Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                isPortrait ? A.loadingVertical : A.loadingHorizontal,
                fit: BoxFit.cover,
                alignment: Alignment.center,
              ),
              // Subtle dark scrim to keep UI readable over any artwork.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.center,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xCC04060F)],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.only(
                    left: 28,
                    right: 28,
                    bottom: isPortrait ? 64 : 32,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _LoadingLabel(controller: _dotsCtrl),
                      const SizedBox(height: 14),
                      _ProgressBar(value: _progressCtrl.value),
                      const SizedBox(height: 10),
                      Text(
                        '${(_progressCtrl.value * 100).round()}%',
                        style: const TextStyle(
                          color: AppColors.textDim,
                          fontSize: 13,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LoadingLabel extends StatelessWidget {
  const _LoadingLabel({required this.controller});
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final dotCount = (controller.value * 4).floor() % 4; // 0..3
        final dots = '.' * dotCount;
        // Render "Loading" + dots as a single centered text so the whole
        // string stays visually centered regardless of dot count.
        return Center(
          child: Text(
            'Loading$dots',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
              shadows: [Shadow(color: AppColors.thunder, blurRadius: 16)],
            ),
          ),
        );
      },
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value});
  final double value;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return Container(
          height: 16,
          decoration: BoxDecoration(
            color: const Color(0x66000000),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.7), width: 1.5),
          ),
          child: Stack(
            children: [
              // Fill grows from the left toward the right.
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: width * value,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: const LinearGradient(
                      colors: [AppColors.thunderDeep, AppColors.thunder, Colors.white],
                    ),
                    boxShadow: const [
                      BoxShadow(color: AppColors.thunder, blurRadius: 12),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
