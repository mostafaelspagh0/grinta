import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/grit_gradients.dart';

/// Full-screen confetti + medal overlay shown when the user completes every
/// habit scheduled for today. Auto-dismisses after [duration].
class GritCelebrationOverlay extends StatefulWidget {
  final VoidCallback onDismiss;
  final Duration duration;

  const GritCelebrationOverlay({
    super.key,
    required this.onDismiss,
    this.duration = const Duration(milliseconds: 3200),
  });

  @override
  State<GritCelebrationOverlay> createState() => _GritCelebrationOverlayState();
}

class _GritCelebrationOverlayState extends State<GritCelebrationOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_Confetto> _confetti;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration)
      ..forward().whenComplete(widget.onDismiss);
    final rng = math.Random();
    _confetti = List.generate(48, (_) => _Confetto.random(rng));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final t = _ctrl.value;
        final fadeIn = t < 0.15 ? t / 0.15 : 1.0;
        final fadeOut = t > 0.85 ? 1.0 - (t - 0.85) / 0.15 : 1.0;
        final opacity = (fadeIn * fadeOut).clamp(0.0, 1.0);
        return GestureDetector(
          onTap: widget.onDismiss,
          child: ColoredBox(
            color: Colors.black.withValues(alpha: 0.55 * opacity),
            child: Stack(
              children: [
                // Confetti
                ..._confetti.map((c) => _buildConfetto(c, t)),
                // Center medal
                Center(
                  child: Opacity(
                    opacity: opacity,
                    child: Transform.scale(
                      scale: 0.7 + 0.3 * Curves.elasticOut.transform(t.clamp(0.0, 1.0)),
                      child: _buildMedal(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildConfetto(_Confetto c, double t) {
    final size = MediaQuery.of(context).size;
    final dx = c.startX * size.width + c.driftX * t * size.width;
    final dy = -40 + (size.height + 80) * Curves.easeIn.transform(t) * c.fallSpeed;
    final rot = c.spin * t * 4 * math.pi;
    return Positioned(
      left: dx,
      top: dy,
      child: Transform.rotate(
        angle: rot,
        child: Container(
          width: c.size,
          height: c.size * 0.5,
          decoration: BoxDecoration(
            color: c.color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }

  Widget _buildMedal() {
    return Container(
      padding: const EdgeInsets.fromLTRB(28, 26, 28, 28),
      decoration: BoxDecoration(
        gradient: GritGradients.cosmic,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withValues(alpha: 0.5),
            blurRadius: 36,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: GritGradients.sunrise,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF7E5F).withValues(alpha: 0.6),
                  blurRadius: 24,
                ),
              ],
            ),
            child: const Icon(
              Icons.emoji_events,
              color: Colors.white,
              size: 44,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'All done!',
            style: GoogleFonts.manrope(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "You crushed today's habits",
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}

class _Confetto {
  final double startX;
  final double driftX;
  final double fallSpeed;
  final double size;
  final double spin;
  final Color color;

  const _Confetto({
    required this.startX,
    required this.driftX,
    required this.fallSpeed,
    required this.size,
    required this.spin,
    required this.color,
  });

  factory _Confetto.random(math.Random rng) {
    const palette = [
      Color(0xFFFF7E5F),
      Color(0xFFFEB47B),
      Color(0xFFF59E0B),
      Color(0xFF10B981),
      Color(0xFF06B6D4),
      Color(0xFF8B5CF6),
      Color(0xFFDB2777),
      Color(0xFF60A5FA),
    ];
    return _Confetto(
      startX: rng.nextDouble(),
      driftX: (rng.nextDouble() - 0.5) * 0.6,
      fallSpeed: 0.7 + rng.nextDouble() * 0.6,
      size: 8 + rng.nextDouble() * 10,
      spin: (rng.nextDouble() - 0.5) * 2,
      color: palette[rng.nextInt(palette.length)],
    );
  }
}
