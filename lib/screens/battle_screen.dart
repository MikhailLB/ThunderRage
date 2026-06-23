import 'package:flutter/material.dart';

import '../core/assets.dart';
import '../core/theme.dart';
import '../models/god.dart';
import '../state/battle_controller.dart';
import '../widgets/board_view.dart';
import '../widgets/common.dart';

class BattleScreen extends StatefulWidget {
  const BattleScreen({super.key, required this.god});
  final God god;

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen> {
  late BattleController _controller;

  @override
  void initState() {
    super.initState();
    _controller = BattleController(widget.god);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _restart() {
    setState(() {
      _controller.dispose();
      _controller = BattleController(widget.god);
    });
  }

  @override
  Widget build(BuildContext context) {
    final god = widget.god;
    return Scaffold(
      backgroundColor: AppColors.deepNight,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(god.locationAsset, fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.deepNight.withValues(alpha: 0.75),
                  AppColors.deepNight.withValues(alpha: 0.92),
                ],
              ),
            ),
          ),
          SafeArea(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => _buildContent(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final god = widget.god;
    return Stack(
      children: [
        Column(
          children: [
            _TopBar(turn: _controller.turn),
            _GodHud(god: god, controller: _controller),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: BoardView(controller: _controller),
              ),
            ),
            _HeroHud(controller: _controller),
            const SizedBox(height: 8),
          ],
        ),
        // Floating combat log.
        Positioned(
          top: 96,
          right: 14,
          child: _CombatLog(controller: _controller),
        ),
        if (_controller.phase == BattlePhase.won ||
            _controller.phase == BattlePhase.lost)
          _ResultOverlay(
            won: _controller.phase == BattlePhase.won,
            god: god,
            onRetry: _restart,
            onMenu: () => Navigator.of(context).pop(),
          ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.turn});
  final int turn;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back, color: AppColors.gold),
          ),
          const Spacer(),
          GreekPanel(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Text(
              'Turn $turn',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ),
          const Spacer(),
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}

class _GodHud extends StatelessWidget {
  const _GodHud({required this.god, required this.controller});
  final God god;
  final BattleController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: god.accent, width: 2),
              boxShadow: [
                BoxShadow(color: god.accent.withValues(alpha: 0.6), blurRadius: 14),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(god.portrait, fit: BoxFit.cover, alignment: Alignment.topCenter),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      god.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        god.powerName,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: god.accent,
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                StatBar(
                  fraction: controller.godHpFraction,
                  color: AppColors.health,
                  label: '${controller.godHp} / ${god.maxHp}',
                  icon: Icons.favorite,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroHud extends StatelessWidget {
  const _HeroHud({required this.controller});
  final BattleController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: GreekPanel(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.gold, width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(A.heroAchilles, fit: BoxFit.cover, alignment: Alignment.topCenter),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatBar(
                    fraction: controller.heroHpFraction,
                    color: AppColors.emerald,
                    label: '${controller.heroHp} / ${controller.heroMaxHp}',
                    icon: Icons.favorite,
                  ),
                  const SizedBox(height: 6),
                  StatBar(
                    fraction: controller.energyFraction,
                    color: AppColors.thunder,
                    label: 'Energy',
                    icon: Icons.bolt,
                    thin: true,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _Pill(
                        icon: Icons.shield,
                        value: controller.shield,
                        color: AppColors.goldDark,
                      ),
                      const SizedBox(width: 10),
                      _Pill(
                        icon: Icons.security,
                        value: controller.armor,
                        color: AppColors.emerald,
                      ),
                    ],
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

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.value, required this.color});
  final IconData icon;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 5),
          Text(
            '$value',
            style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class StatBar extends StatelessWidget {
  const StatBar({
    super.key,
    required this.fraction,
    required this.color,
    required this.label,
    required this.icon,
    this.thin = false,
  });

  final double fraction;
  final Color color;
  final String label;
  final IconData icon;
  final bool thin;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: thin ? 14 : 16, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Stack(
            children: [
              Container(
                height: thin ? 10 : 16,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                ),
              ),
              LayoutBuilder(
                builder: (context, c) => AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOut,
                  height: thin ? 10 : 16,
                  width: c.maxWidth * fraction,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: LinearGradient(
                      colors: [color.withValues(alpha: 0.7), color],
                    ),
                    boxShadow: [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 6)],
                  ),
                ),
              ),
              if (!thin)
                Positioned.fill(
                  child: Center(
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        shadows: [Shadow(color: Colors.black, blurRadius: 3)],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CombatLog extends StatelessWidget {
  const _CombatLog({required this.controller});
  final BattleController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final e in controller.events.take(4))
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              e.text,
              style: TextStyle(
                color: Color(e.color),
                fontSize: 14,
                fontWeight: FontWeight.w800,
                shadows: const [Shadow(color: Colors.black, blurRadius: 4)],
              ),
            ),
          ),
      ],
    );
  }
}

class _ResultOverlay extends StatelessWidget {
  const _ResultOverlay({
    required this.won,
    required this.god,
    required this.onRetry,
    required this.onMenu,
  });

  final bool won;
  final God god;
  final VoidCallback onRetry;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.78),
        child: Center(
          child: GreekPanel(
            padding: const EdgeInsets.all(28),
            accent: won ? AppColors.gold : AppColors.health,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  won ? Icons.emoji_events : Icons.sentiment_very_dissatisfied,
                  color: won ? AppColors.gold : AppColors.health,
                  size: 64,
                ),
                const SizedBox(height: 12),
                Text(
                  won ? 'VICTORY!' : 'DEFEAT',
                  style: TextStyle(
                    color: won ? AppColors.gold : AppColors.health,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 240,
                  child: Text(
                    won
                        ? '${god.name} has fallen! Glory to the hero of Olympus.'
                        : '${god.name} proved stronger. Gather your strength and try again.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textDim, fontSize: 14, height: 1.3),
                  ),
                ),
                const SizedBox(height: 24),
                GoldButton(
                  label: won ? 'Challenges' : 'Retry',
                  icon: won ? Icons.flag : Icons.refresh,
                  onPressed: won ? onMenu : onRetry,
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: onMenu,
                  child: const Text(
                    'Back to locations',
                    style: TextStyle(color: AppColors.textDim),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
