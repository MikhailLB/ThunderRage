import 'package:flutter/material.dart';

import '../core/assets.dart';
import '../core/links.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'location_select_screen.dart';
import 'webview_screen.dart';

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  void _open(BuildContext context, String title, String url) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => WebViewScreen(title: title, url: url)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Full-screen loading_vertical art as the menu background.
          Image.asset(A.loadingVertical, fit: BoxFit.cover),
          // Dark gradient scrim so UI remains readable over the artwork.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x66000000), Color(0xDD040810)],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  const Text(
                    'THUNDER',
                    style: TextStyle(
                      fontSize: 46,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 8,
                      color: Colors.white,
                      height: 1.0,
                      shadows: [
                        Shadow(color: AppColors.thunder, blurRadius: 24),
                      ],
                    ),
                  ),
                  const Text(
                    'RAGE',
                    style: TextStyle(
                      fontSize: 46,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 18,
                      color: AppColors.gold,
                      height: 1.0,
                      shadows: [
                        Shadow(color: AppColors.goldDark, blurRadius: 18),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Match-3 Battle Against the Gods of Olympus',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textDim,
                      fontSize: 13,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const Spacer(flex: 3),
                  GoldButton(
                    label: 'BATTLE',
                    icon: Icons.bolt,
                    expand: true,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const LocationSelectScreen(),
                      ),
                    ),
                  ),
                  const Spacer(flex: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _FooterLink(
                        label: 'Privacy Policy',
                        onTap: () => _open(
                          context,
                          'Privacy Policy',
                          Links.privacyPolicy,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 14,
                        color: AppColors.textDim.withValues(alpha: 0.4),
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      _FooterLink(
                        label: 'Support',
                        onTap: () => _open(context, 'Support', Links.support),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.textDim,
          fontSize: 13,
          decoration: TextDecoration.underline,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
