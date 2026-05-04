import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grit/shared/providers/auth_provider.dart';
import 'package:grit/src/theme/grit_colors.dart';

class OnboardingTooltipsScreen extends ConsumerStatefulWidget {
  const OnboardingTooltipsScreen({super.key});

  @override
  ConsumerState<OnboardingTooltipsScreen> createState() =>
      _OnboardingTooltipsScreenState();
}

class _OnboardingTooltipsScreenState
    extends ConsumerState<OnboardingTooltipsScreen> {
  int _tip = 0;

  void _next() {
    if (_tip < 2) {
      setState(() => _tip += 1);
      return;
    }

    ref.read(authNotifierProvider).completeTooltips();
  }

  void _back() {
    if (_tip > 0) {
      setState(() => _tip -= 1);
    }
  }

  void _skip() => ref.read(authNotifierProvider).completeTooltips();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.bg,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final fabSpotlight = _ScaledSpotlight.circle(
            size: size,
            centerX: 315,
            centerY: 638,
            radius: 40,
          );
          final habitSpotlight = _ScaledSpotlight.roundedRect(
            size: size,
            x: 18,
            y: 186,
            width: 324,
            height: 64,
            radius: 14,
          );

          return Stack(
            children: [
              const Positioned.fill(child: _TodayPreview()),
              Positioned.fill(
                child: _tip == 0
                    ? Container(
                        color: Colors.black.withValues(alpha: 0.55),
                      )
                    : CustomPaint(
                        painter: _SpotlightPainter(
                          spotlight: _tip == 1 ? fabSpotlight : habitSpotlight,
                        ),
                      ),
              ),
              if (_tip == 0)
                _WelcomeTooltip(
                  maxWidth: constraints.maxWidth - 48,
                  onSkip: _skip,
                  onNext: _next,
                ),
              if (_tip == 1)
                _FabTooltip(
                  spotlight: fabSpotlight,
                  onBack: _back,
                  onNext: _next,
                ),
              if (_tip == 2)
                _HabitTooltip(
                  spotlight: habitSpotlight,
                  onBack: _back,
                  onDone: _next,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _TodayPreview extends StatelessWidget {
  const _TodayPreview();

  @override
  Widget build(BuildContext context) {
    final habits = [
      const _PreviewHabit(
        icon: Icons.self_improvement_rounded,
        name: 'Meditate',
        status: '20 min',
        color: HabitTagColor.violet,
      ),
      const _PreviewHabit(
        icon: Icons.water_drop_rounded,
        name: 'Hydration',
        status: '0/8 glasses',
        color: HabitTagColor.cobalt,
      ),
      const _PreviewHabit(
        icon: Icons.menu_book_rounded,
        name: 'Read',
        status: '20 pages',
        color: HabitTagColor.amber,
      ),
      const _PreviewHabit(
        icon: Icons.fitness_center_rounded,
        name: 'Workout',
        status: '45 min',
        color: HabitTagColor.rose,
      ),
    ];

    final tabs = [
      const _PreviewTab(
        icon: Icons.today_rounded,
        label: 'Today',
        active: true,
      ),
      const _PreviewTab(
        icon: Icons.checklist_rounded,
        label: 'Habits',
      ),
      const _PreviewTab(
        icon: Icons.insights_rounded,
        label: 'Analytics',
      ),
      const _PreviewTab(
        icon: Icons.settings_rounded,
        label: 'Settings',
      ),
    ];

    return Container(
      color: context.colors.bg,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 44, 18, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TODAY',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: context.colors.outline,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Mon, Oct 23',
                  style: GoogleFonts.manrope(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                    letterSpacing: -0.48,
                    color: context.colors.onBg,
                  ),
                ),
                const SizedBox(height: 16),
                const _WeekStrip(),
                const SizedBox(height: 14),
                for (final habit in habits) ...[
                  _HabitPreviewRow(habit: habit),
                  const SizedBox(height: 6),
                ],
              ],
            ),
          ),
          Positioned(
            right: 18,
            bottom: 92,
            child: Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: GritColors.primary,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 28,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Icons.add_rounded,
                size: 28,
                color: GritColors.onPrimary,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(6, 8, 6, 22),
              decoration: BoxDecoration(
                color: context.colors.surface.withValues(alpha: 0.9),
                border: Border(
                  top: BorderSide(color: context.colors.outlineVariant),
                ),
              ),
              child: Row(
                children: tabs
                    .map((tab) => Expanded(child: _PreviewTabItem(tab: tab)))
                    .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip();

  @override
  Widget build(BuildContext context) {
    const days = [
      ('M', '23', true),
      ('T', '24', false),
      ('W', '25', false),
      ('T', '26', false),
      ('F', '27', false),
      ('S', '28', false),
      ('S', '29', false),
    ];

    return Row(
      children: [
        for (var i = 0; i < days.length; i++) ...[
          Expanded(
            child: _WeekDayChip(
              dayLabel: days[i].$1,
              dateLabel: days[i].$2,
              active: days[i].$3,
            ),
          ),
          if (i < days.length - 1) const SizedBox(width: 6),
        ],
      ],
    );
  }
}

class _WeekDayChip extends StatelessWidget {
  final String dayLabel;
  final String dateLabel;
  final bool active;

  const _WeekDayChip({
    required this.dayLabel,
    required this.dateLabel,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: active ? GritColors.primary : context.colors.surface,
        borderRadius: BorderRadius.circular(10),
        border: active
            ? null
            : Border.all(color: context.colors.outlineVariant),
      ),
      child: Column(
        children: [
          Text(
            dayLabel,
            style: GoogleFonts.inter(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: active
                  ? GritColors.onPrimary.withValues(alpha: 0.7)
                  : context.colors.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            dateLabel,
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: active ? GritColors.onPrimary : context.colors.onBg,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitPreviewRow extends StatelessWidget {
  final _PreviewHabit habit;

  const _HabitPreviewRow({required this.habit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: habit.color.soft,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(habit.icon, size: 20, color: habit.color.bg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.name,
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.colors.onBg,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  habit.status,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: context.colors.outlineVariant,
                width: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewTabItem extends StatelessWidget {
  final _PreviewTab tab;

  const _PreviewTabItem({required this.tab});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          tab.icon,
          size: 22,
          color: tab.active ? context.colors.onBg : context.colors.outline,
        ),
        const SizedBox(height: 4),
        Text(
          tab.label,
          style: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: tab.active ? FontWeight.w700 : FontWeight.w500,
            color: tab.active ? context.colors.onBg : context.colors.outline,
          ),
        ),
      ],
    );
  }
}

class _WelcomeTooltip extends StatelessWidget {
  final double maxWidth;
  final VoidCallback onSkip;
  final VoidCallback onNext;

  const _WelcomeTooltip({
    required this.maxWidth,
    required this.onSkip,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          width: maxWidth,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 60,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _TooltipHeader(current: 0),
              const SizedBox(height: 14),
              Text(
                'Welcome, Sarah 👋',
                style: GoogleFonts.manrope(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                  letterSpacing: -0.44,
                  color: context.colors.onBg,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'This is your Today screen. Every habit you commit to shows up here, so you can check in fast and keep your streak moving.',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  height: 1.55,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _SecondaryTooltipButton(
                      label: 'Skip tour',
                      onTap: onSkip,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: _PrimaryTooltipButton(
                      label: 'Got it →',
                      onTap: onNext,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FabTooltip extends StatelessWidget {
  final _ScaledSpotlight spotlight;
  final VoidCallback onBack;
  final VoidCallback onNext;

  const _FabTooltip({
    required this.spotlight,
    required this.onBack,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final widthScale = spotlight.size.width / _ScaledSpotlight.baseWidth;
    final heightScale = spotlight.size.height / _ScaledSpotlight.baseHeight;

    return Stack(
      children: [
        Positioned.fromRect(
          rect: spotlight.rect,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ),
        Positioned(
          left: 70 * widthScale,
          right: 18 * widthScale,
          bottom: 130 * heightScale,
          child: _TooltipBubble(
            current: 1,
            title: 'Add a habit anytime',
            body:
                'Tap the + button to create a new habit. Pick a goal type, choose a color tag, and set a reminder when you need one.',
            onBack: onBack,
            actionLabel: 'Next →',
            onAction: onNext,
            arrowAlignment: Alignment.bottomRight,
            arrowOffset: 24,
          ),
        ),
      ],
    );
  }
}

class _HabitTooltip extends StatelessWidget {
  final _ScaledSpotlight spotlight;
  final VoidCallback onBack;
  final VoidCallback onDone;

  const _HabitTooltip({
    required this.spotlight,
    required this.onBack,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final widthScale = spotlight.size.width / _ScaledSpotlight.baseWidth;
    final heightScale = spotlight.size.height / _ScaledSpotlight.baseHeight;

    return Stack(
      children: [
        Positioned.fromRect(
          rect: spotlight.rect,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(spotlight.radius),
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ),
        Positioned(
          left: 18 * widthScale,
          right: 18 * widthScale,
          top: 264 * heightScale,
          child: _TooltipBubble(
            current: 2,
            title: 'Tap to log, hold for details',
            body:
                'Single tap marks a habit done. A long press is where stats, notes, and deeper progress details can live.',
            onBack: onBack,
            actionLabel: 'Done',
            onAction: onDone,
            arrowAlignment: Alignment.topLeft,
            arrowOffset: 40,
          ),
        ),
      ],
    );
  }
}

class _TooltipBubble extends StatelessWidget {
  final int current;
  final String title;
  final String body;
  final VoidCallback onBack;
  final String actionLabel;
  final VoidCallback onAction;
  final Alignment arrowAlignment;
  final double arrowOffset;

  const _TooltipBubble({
    required this.current,
    required this.title,
    required this.body,
    required this.onBack,
    required this.actionLabel,
    required this.onAction,
    required this.arrowAlignment,
    required this.arrowOffset,
  });

  bool get _arrowOnTop => arrowAlignment == Alignment.topLeft;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _TooltipHeader(current: current),
              const SizedBox(height: 8),
              Text(
                title,
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: context.colors.onBg,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                body,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  height: 1.5,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _TextTooltipButton(label: 'Back', onTap: onBack),
                  const SizedBox(width: 6),
                  _PrimaryTooltipButton(
                    label: actionLabel,
                    onTap: onAction,
                    compact: true,
                  ),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          top: _arrowOnTop ? -8 : null,
          bottom: _arrowOnTop ? null : -8,
          left: arrowAlignment == Alignment.topLeft ? arrowOffset : null,
          right: arrowAlignment == Alignment.bottomRight ? arrowOffset : null,
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 16,
              height: 16,
              color: context.colors.surface,
            ),
          ),
        ),
      ],
    );
  }
}

class _TooltipHeader extends StatelessWidget {
  final int current;

  const _TooltipHeader({required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'Tip ${current + 1} of 3',
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.88,
            color: context.colors.outline,
          ),
        ),
        const Spacer(),
        Row(
          children: List.generate(3, (index) {
            final active = index == current;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: active ? 16 : 4,
              height: 4,
              margin: EdgeInsets.only(left: index == 0 ? 0 : 4),
              decoration: BoxDecoration(
                color: active
                    ? GritColors.primary
                    : context.colors.outlineVariant,
                borderRadius: BorderRadius.circular(999),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _PrimaryTooltipButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool compact;

  const _PrimaryTooltipButton({
    required this.label,
    required this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(compact ? 8 : 12),
        child: Ink(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 14,
            vertical: compact ? 6 : 12,
          ),
          decoration: BoxDecoration(
            color: GritColors.primary,
            borderRadius: BorderRadius.circular(compact ? 8 : 12),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: compact ? 12 : 13,
                fontWeight: FontWeight.w700,
                color: GritColors.onPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SecondaryTooltipButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _SecondaryTooltipButton({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.colors.outlineVariant),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TextTooltipButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _TextTooltipButton({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  final _ScaledSpotlight spotlight;

  const _SpotlightPainter({required this.spotlight});

  @override
  void paint(Canvas canvas, Size size) {
    final overlayPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.55)
      ..style = PaintingStyle.fill;

    final outer = Path()..addRect(Offset.zero & size);
    final inner = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          spotlight.rect,
          Radius.circular(spotlight.radius),
        ),
      );

    final overlayPath = Path.combine(PathOperation.difference, outer, inner);
    canvas.drawPath(overlayPath, overlayPaint);
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter oldDelegate) {
    return oldDelegate.spotlight != spotlight;
  }
}

class _ScaledSpotlight {
  static const baseWidth = 360.0;
  static const baseHeight = 760.0;

  final Rect rect;
  final double radius;
  final Size size;

  const _ScaledSpotlight({
    required this.rect,
    required this.radius,
    required this.size,
  });

  factory _ScaledSpotlight.circle({
    required Size size,
    required double centerX,
    required double centerY,
    required double radius,
  }) {
    final widthScale = size.width / baseWidth;
    final heightScale = size.height / baseHeight;
    final scaledRadius = radius * math.min(widthScale, heightScale);

    return _ScaledSpotlight(
      rect: Rect.fromCircle(
        center: Offset(centerX * widthScale, centerY * heightScale),
        radius: scaledRadius,
      ),
      radius: scaledRadius,
      size: size,
    );
  }

  factory _ScaledSpotlight.roundedRect({
    required Size size,
    required double x,
    required double y,
    required double width,
    required double height,
    required double radius,
  }) {
    final widthScale = size.width / baseWidth;
    final heightScale = size.height / baseHeight;

    return _ScaledSpotlight(
      rect: Rect.fromLTWH(
        x * widthScale,
        y * heightScale,
        width * widthScale,
        height * heightScale,
      ),
      radius: radius * math.min(widthScale, heightScale),
      size: size,
    );
  }
}

class _PreviewHabit {
  final IconData icon;
  final String name;
  final String status;
  final HabitTagColor color;

  const _PreviewHabit({
    required this.icon,
    required this.name,
    required this.status,
    required this.color,
  });
}

class _PreviewTab {
  final IconData icon;
  final String label;
  final bool active;

  const _PreviewTab({
    required this.icon,
    required this.label,
    this.active = false,
  });
}
