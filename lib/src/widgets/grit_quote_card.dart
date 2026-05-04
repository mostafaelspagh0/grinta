import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/grit_gradients.dart';

class _Quote {
  final String text;
  final String author;
  const _Quote(this.text, this.author);
}

const List<_Quote> _quotes = [
  _Quote('Small steps every day add up to big change.', 'Anonymous'),
  _Quote("We are what we repeatedly do. Excellence, then, is not an act, but a habit.", 'Aristotle'),
  _Quote('Discipline is choosing between what you want now and what you want most.', 'Abraham Lincoln'),
  _Quote('You do not rise to the level of your goals. You fall to the level of your systems.', 'James Clear'),
  _Quote("Don't count the days. Make the days count.", 'Muhammad Ali'),
  _Quote('Motivation gets you going. Habit keeps you growing.', 'John C. Maxwell'),
  _Quote('Success is the sum of small efforts repeated day in and day out.', 'Robert Collier'),
  _Quote('A year from now you will wish you had started today.', 'Karen Lamb'),
  _Quote('The secret of getting ahead is getting started.', 'Mark Twain'),
  _Quote("Habits are the compound interest of self-improvement.", 'James Clear'),
  _Quote('Quality is not an act, it is a habit.', 'Aristotle'),
  _Quote("It's not about being the best. It's about being better than yesterday.", 'Anonymous'),
  _Quote('First we make our habits, then our habits make us.', 'John Dryden'),
  _Quote('You can have results or excuses. Not both.', 'Arnold Schwarzenegger'),
  _Quote('Tiny gains, big wins.', 'Anonymous'),
  _Quote('Consistency beats intensity.', 'Anonymous'),
  _Quote('Progress, not perfection.', 'Anonymous'),
  _Quote('Show up, even when you don’t feel like it.', 'Anonymous'),
  _Quote('Your future is created by what you do today, not tomorrow.', 'Robert Kiyosaki'),
  _Quote('The chains of habit are too light to be felt until they are too heavy to be broken.', 'Warren Buffett'),
];

class GritQuoteCard extends StatelessWidget {
  const GritQuoteCard({super.key});

  static _Quote _quoteForToday() {
    final now = DateTime.now();
    final dayOfYear = int.parse(
      '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}',
    );
    return _quotes[dayOfYear % _quotes.length];
  }

  @override
  Widget build(BuildContext context) {
    final q = _quoteForToday();
    return Container(
      decoration: BoxDecoration(
        gradient: GritGradients.cosmic,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Stack(
        children: [
          Positioned(
            right: -6,
            top: -10,
            child: Text(
              '“',
              style: GoogleFonts.manrope(
                fontSize: 84,
                fontWeight: FontWeight.w900,
                color: Colors.white.withValues(alpha: 0.18),
                height: 1,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.auto_awesome, size: 11, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          'DAILY SPARK',
                          style: GoogleFonts.manrope(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                q.text,
                style: GoogleFonts.manrope(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '— ${q.author}',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

