import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grit/shared/providers/auth_provider.dart';
import 'package:grit/src/theme/grit_colors.dart';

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

  void _next() {
    if (_page < 2) {
      _controller.animateToPage(
        _page + 1,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOut,
      );
    } else {
      ref.read(authNotifierProvider).completeOnboarding();
    }
  }

  void _skip() => ref.read(authNotifierProvider).completeOnboarding();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.bg,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(page: _page, onSkip: _skip),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (p) => setState(() => _page = p),
                children: const [_Slide1(), _Slide2(), _Slide3()],
              ),
            ),
            _Dots(page: _page),
            _CtaButton(page: _page, onTap: _next),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final int page;
  final VoidCallback onSkip;
  const _TopBar({required this.page, required this.onSkip});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
      child: Align(
        alignment: Alignment.centerRight,
        child: AnimatedOpacity(
          opacity: page < 2 ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: GestureDetector(
            onTap: onSkip,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Text(
                'Skip',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  final int page;
  const _Dots({required this.page});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(3, (i) {
          final active = i == page;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: active ? 24 : 5,
            height: 5,
            decoration: BoxDecoration(
              color: active ? GritColors.primary : context.colors.outlineVariant,
              borderRadius: BorderRadius.circular(999),
            ),
          );
        }),
      ),
    );
  }
}

class _CtaButton extends StatelessWidget {
  final int page;
  final VoidCallback onTap;
  const _CtaButton({required this.page, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: GritColors.primary,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                page < 2 ? 'Continue' : 'Start tracking',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: GritColors.onPrimary,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward, size: 16, color: GritColors.onPrimary),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Slide layout ──────────────────────────────────────────────────────────────

class _SlideLayout extends StatelessWidget {
  final Widget visual;
  final String title;
  final String subtitle;
  const _SlideLayout({required this.visual, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Expanded(
            child: Center(child: visual),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: context.colors.onBg,
              letterSpacing: -0.52,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 14,
              height: 1.5,
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ── Slide 1: "Build habits with grit" ────────────────────────────────────────

class _Slide1 extends StatelessWidget {
  const _Slide1();

  @override
  Widget build(BuildContext context) {
    return _SlideLayout(
      visual: SizedBox(
        width: 220,
        height: 220,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 10, top: 20,
              child: Transform.rotate(
                angle: -0.14,
                child: _HabitCard(tag: HabitTagColor.violet, icon: Icons.self_improvement),
              ),
            ),
            Positioned(
              right: 10, top: 30,
              child: Transform.rotate(
                angle: 0.10,
                child: _HabitCard(tag: HabitTagColor.cobalt, icon: Icons.water_drop),
              ),
            ),
            Positioned(
              left: 15, bottom: 20,
              child: Transform.rotate(
                angle: 0.17,
                child: _HabitCard(tag: HabitTagColor.amber, icon: Icons.menu_book),
              ),
            ),
            Positioned(
              right: 15, bottom: 25,
              child: Transform.rotate(
                angle: -0.10,
                child: _HabitCard(tag: HabitTagColor.rose, icon: Icons.fitness_center),
              ),
            ),
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 32,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: const Icon(Icons.bolt, size: 40, color: GritColors.primary),
            ),
          ],
        ),
      ),
      title: 'Build habits with grit',
      subtitle: 'Daily streaks, gentle nudges, and stats that actually motivate.',
    );
  }
}

class _HabitCard extends StatelessWidget {
  final HabitTagColor tag;
  final IconData icon;
  const _HabitCard({required this.tag, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: tag.bg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: tag.bg.withValues(alpha: 0.40),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Icon(icon, size: 28, color: Colors.white),
    );
  }
}

// ── Slide 2: "See your year at a glance" ─────────────────────────────────────

class _Slide2 extends StatelessWidget {
  const _Slide2();

  @override
  Widget build(BuildContext context) {
    return _SlideLayout(
      visual: Container(
        width: 220,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 13,
            crossAxisSpacing: 3,
            mainAxisSpacing: 3,
          ),
          itemCount: 91,
          itemBuilder: (_, i) {
            final v = (i * 17 + 5) % 10;
            final opacity = v < 2 ? 0.10 : v < 4 ? 0.35 : v < 6 ? 0.55 : v < 8 ? 0.78 : 1.0;
            return Container(
              decoration: BoxDecoration(
                color: HabitTagColor.emerald.bg.withValues(alpha: opacity),
                borderRadius: BorderRadius.circular(2),
              ),
            );
          },
        ),
      ),
      title: 'See your year at a glance',
      subtitle: 'GitHub-style heatmaps, streaks, and calendars track every day.',
    );
  }
}

// ── Slide 3: "Reach milestones" ───────────────────────────────────────────────

class _Slide3 extends StatelessWidget {
  const _Slide3();

  @override
  Widget build(BuildContext context) {
    return _SlideLayout(
      visual: SizedBox(
        width: 200,
        height: 200,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(200, 200),
              painter: _RingPainter(
                progress: 0.75,
                trackColor: context.colors.surfaceVariant,
                progressColor: HabitTagColor.amber.bg,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.emoji_events, size: 48, color: HabitTagColor.amber.bg),
                Text(
                  '75%',
                  style: GoogleFonts.manrope(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: context.colors.onBg,
                    letterSpacing: -0.5,
                    height: 1.1,
                  ),
                ),
                Text(
                  'To 30-day streak',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      title: 'Reach milestones',
      subtitle: 'Earn achievements as you build streaks and hit goals.',
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;

  const _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 14;
    const strokeWidth = 14.0;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    paint.color = trackColor;
    canvas.drawCircle(center, radius, paint);

    paint.color = progressColor;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.trackColor != trackColor ||
      old.progressColor != progressColor;
}
