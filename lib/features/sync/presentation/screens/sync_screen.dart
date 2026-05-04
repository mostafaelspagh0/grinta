import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grit/src/theme/grit_colors.dart';

class SyncScreen extends StatefulWidget {
  const SyncScreen({super.key});

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen>
    with SingleTickerProviderStateMixin {
  static const _stepPadding = EdgeInsets.fromLTRB(22, 12, 22, 24);
  static const _pairCode = ['4', '7', '2', '9', '1', '5'];

  late final AnimationController _pulseController;
  Timer? _transitionTimer;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _transitionTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _setStep(int nextStep) {
    _transitionTimer?.cancel();
    setState(() => _step = nextStep);
    _scheduleTransition();
  }

  void _scheduleTransition() {
    if (_step == 1) {
      _transitionTimer = Timer(const Duration(seconds: 4), () {
        if (mounted) {
          _setStep(2);
        }
      });
    } else if (_step == 2) {
      _transitionTimer = Timer(const Duration(seconds: 4), () {
        if (mounted) {
          _setStep(3);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _step > 0) {
          _setStep(_step - 1);
        }
      },
      child: Scaffold(
        backgroundColor: context.colors.bg,
        body: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: KeyedSubtree(
              key: ValueKey(_step),
              child: switch (_step) {
                0 => _buildStartStep(context),
                1 => _buildCodeStep(context),
                2 => _buildTransferStep(context),
                _ => _buildSuccessStep(context),
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStartStep(BuildContext context) {
    return _ScrollableStep(
      padding: _stepPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HeaderRow(
            leading: IconButton(
              onPressed: () => context.pop(),
              icon: Icon(Icons.arrow_back, color: context.colors.onSurface),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 22, height: 22),
            ),
            title: 'Device sync',
          ),
          const SizedBox(height: 18),
          _buildHeroBanner(context),
          const SizedBox(height: 14),
          _SyncOptionCard(
            icon: Icons.send,
            accent: HabitTagColor.cobalt,
            title: 'Send from this device',
            subtitle: 'Generate a code for the new phone',
            onTap: () => _setStep(1),
          ),
          const SizedBox(height: 8),
          _SyncOptionCard(
            icon: Icons.download,
            accent: HabitTagColor.emerald,
            title: 'Receive on this device',
            subtitle: 'Get habits from your old phone',
            onTap: () {},
          ),
          const SizedBox(height: 14),
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How it works',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: context.colors.onSurfaceVariant,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 10),
                ...[
                  'Both devices need GritFlow installed',
                  'Same Wi-Fi network, or Bluetooth on',
                  'Enter a 6-digit code to pair',
                  'Encrypted transfer - usually < 30s',
                ].asMap().entries.map(
                  (entry) => Padding(
                    padding: EdgeInsets.only(bottom: entry.key == 3 ? 0 : 8),
                    child: Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: context.colors.surfaceContainer,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${entry.key + 1}',
                            style: GoogleFonts.manrope(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            entry.value,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: context.colors.onSurface,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCodeStep(BuildContext context) {
    return _ScrollableStep(
      padding: _stepPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HeaderRow(
            leading: IconButton(
              onPressed: () => _setStep(0),
              icon: Icon(Icons.close, color: context.colors.onSurface),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 22, height: 22),
            ),
            title: 'Sending',
          ),
          const SizedBox(height: 24),
          Column(
            children: [
              _PillChip(
                backgroundColor: HabitTagColor.cobalt.soft,
                dot: _AnimatedPulseDot(
                  color: HabitTagColor.cobalt.bg,
                  controller: _pulseController,
                ),
                label: 'Waiting for the other device',
                labelColor: HabitTagColor.cobalt.text,
              ),
              const SizedBox(height: 14),
              Text(
                'Enter this on your other phone',
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: context.colors.onSurface,
                  letterSpacing: -0.38,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Open GritFlow -> Settings -> Sync -> Receive, then type this code.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: context.colors.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: _pairCode
                .map(
                  (digit) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Container(
                      width: 42,
                      height: 56,
                      decoration: BoxDecoration(
                        color: context.colors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: GritColors.primary, width: 2),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        digit,
                        style: GoogleFonts.manrope(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: context.colors.onBg,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: Divider(color: context.colors.outlineVariant, height: 1),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'Or scan',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: context.colors.outline,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
              Expanded(
                child: Divider(color: context.colors.outlineVariant, height: 1),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Center(child: _QrPlaceholder()),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: HabitTagColor.amber.soft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.schedule, size: 18, color: HabitTagColor.amber.text),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Code expires in 4:32',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: HabitTagColor.amber.text,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        'For your security, codes are single-use',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          color: HabitTagColor.amber.text.withValues(
                            alpha: 0.85,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.colors.outlineVariant),
            ),
            child: Row(
              children: [
                Icon(Icons.wifi, size: 18, color: HabitTagColor.emerald.text),
                const SizedBox(width: 10),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: context.colors.onSurface,
                      ),
                      children: [
                        const TextSpan(text: 'Discoverable as '),
                        TextSpan(
                          text: 'iPhone of Sarah',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
                Icon(
                  Icons.bluetooth,
                  size: 16,
                  color: context.colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransferStep(BuildContext context) {
    return _ScrollableStep(
      padding: _stepPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HeaderRow(title: 'Transferring'),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 24),
            child: Row(
              children: [
                const _PhoneTransferFigure(
                  label: 'This phone',
                  showCheck: true,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    children: [
                      SizedBox(
                        height: 22,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              height: 2,
                              decoration: BoxDecoration(
                                color: context.colors.outlineVariant,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: FractionallySizedBox(
                                widthFactor: 0.6,
                                child: Container(
                                  height: 2,
                                  decoration: BoxDecoration(
                                    color: GritColors.primary,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: const [
                                _ConnectionDot(),
                                _ConnectionDot(),
                                _ConnectionDot(),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Encrypted',
                        style: GoogleFonts.inter(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: context.colors.onSurfaceVariant,
                          letterSpacing: 0.9,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _PhoneTransferFigure(
                  label: 'iPhone 14 Pro',
                  borderColor: HabitTagColor.cobalt.bg,
                  pulseController: _pulseController,
                ),
              ],
            ),
          ),
          _SectionCard(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Sending data',
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: context.colors.onSurface,
                      ),
                    ),
                    Text(
                      '62%',
                      style: GoogleFonts.manrope(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: context.colors.onSurface,
                        letterSpacing: -0.18,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: SizedBox(
                    height: 6,
                    child: Stack(
                      children: [
                        Container(color: context.colors.surfaceVariant),
                        FractionallySizedBox(
                          widthFactor: 0.62,
                          child: Container(color: GritColors.primary),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '1.4 MB of 2.3 MB',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '~12s left',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _SectionCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: const [
                _TransferItemRow(
                  icon: Icons.check_circle,
                  accent: HabitTagColor.emerald,
                  title: 'Account & profile',
                  status: 'Done',
                ),
                _TransferItemRow(
                  icon: Icons.check_circle,
                  accent: HabitTagColor.emerald,
                  title: '12 habits',
                  status: 'Done',
                ),
                _TransferItemRow(
                  icon: Icons.sync,
                  accent: HabitTagColor.cobalt,
                  title: 'Streak history',
                  status: '847 of 1,240 entries',
                ),
                _TransferItemRow(
                  icon: Icons.pending,
                  accent: HabitTagColor.slate,
                  title: 'Notes & journals',
                  status: 'Queued',
                  muted: true,
                ),
                _TransferItemRow(
                  icon: Icons.pending,
                  accent: HabitTagColor.slate,
                  title: 'Settings & themes',
                  status: 'Queued',
                  muted: true,
                  showDivider: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: HabitTagColor.amber.soft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info, size: 18, color: HabitTagColor.amber.text),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Keep both screens on. Don't lock until transfer completes.",
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: HabitTagColor.amber.text,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessStep(BuildContext context) {
    return _ScrollableStep(
      padding: _stepPadding,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 86,
                height: 86,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: HabitTagColor.emerald.bg,
                  boxShadow: [
                    BoxShadow(
                      color: HabitTagColor.emerald.bg.withValues(alpha: 0.33),
                      blurRadius: 40,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.check, size: 48, color: Colors.white),
              ),
              const SizedBox(height: 22),
              Text(
                'All transferred',
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: context.colors.onSurface,
                  letterSpacing: -0.52,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Your habits and history are now on the other device. You can keep using either - they'll stay in sync next time you connect.",
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: context.colors.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.phone_iphone,
                      size: 16,
                      color: context.colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Sent to iPhone 14 Pro',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: context.colors.onSurfaceVariant,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.52,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  children: const [
                    _SuccessStatTile(
                      accent: HabitTagColor.violet,
                      value: '12',
                      label: 'Habits',
                    ),
                    _SuccessStatTile(
                      accent: HabitTagColor.amber,
                      value: '1,240',
                      label: 'Streak entries',
                    ),
                    _SuccessStatTile(
                      accent: HabitTagColor.cobalt,
                      value: '47',
                      label: 'Notes',
                    ),
                    _SuccessStatTile(
                      accent: HabitTagColor.slate,
                      value: '2.3 MB',
                      label: 'Total size',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(color: context.colors.surfaceContainer, height: 1),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.schedule,
                      size: 14,
                      color: context.colors.outline,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Completed in 24 seconds',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: GritColors.primary,
                foregroundColor: GritColors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: GoogleFonts.manrope(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Done'),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => _setStep(0),
            style: TextButton.styleFrom(
              foregroundColor: context.colors.onSurfaceVariant,
              textStyle: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Text('Sync another device'),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: GritColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.04),
              ),
            ),
          ),
          Positioned(
            right: 10,
            bottom: 10,
            child: Icon(
              Icons.wifi_off,
              size: 56,
              color: Colors.white.withValues(alpha: 0.15),
            ),
          ),
          Positioned(
            left: 170,
            top: 44,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.04),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PillChip(
                backgroundColor: HabitTagColor.lime.bg.withValues(alpha: 0.20),
                dot: Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF84CC16),
                  ),
                ),
                label: 'Offline · No internet needed',
                labelColor: HabitTagColor.lime.bg,
              ),
              const SizedBox(height: 10),
              Text(
                'Move your habits to a new phone',
                style: GoogleFonts.manrope(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.2,
                  letterSpacing: -0.38,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Send all habits, streaks & history directly. Encrypted peer-to-peer over local Wi-Fi or Bluetooth.',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.75),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScrollableStep extends StatelessWidget {
  const _ScrollableStep({required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.maxHeight - padding.vertical,
          ),
          child: child,
        ),
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.title, this.leading});

  final String title;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 22, height: 22, child: leading),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              fontSize: title == 'Device sync' ? 18 : 16,
              fontWeight: FontWeight.w800,
              color: context.colors.onSurface,
              letterSpacing: -0.18,
            ),
          ),
        ),
        const SizedBox(width: 22, height: 22),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: child,
    );
  }
}

class _SyncOptionCard extends StatelessWidget {
  const _SyncOptionCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final HabitTagColor accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: context.colors.outlineVariant),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.soft,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 22, color: accent.bg),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: context.colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: context.colors.outline),
            ],
          ),
        ),
      ),
    );
  }
}

class _PillChip extends StatelessWidget {
  const _PillChip({
    required this.backgroundColor,
    required this.dot,
    required this.label,
    required this.labelColor,
  });

  final Color backgroundColor;
  final Widget dot;
  final String label;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          dot,
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: labelColor,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedPulseDot extends StatelessWidget {
  const _AnimatedPulseDot({required this.color, required this.controller});

  final Color color;
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) =>
          Opacity(opacity: 0.45 + (controller.value * 0.55), child: child),
      child: Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}

class _QrPlaceholder extends StatelessWidget {
  const _QrPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      height: 130,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: CustomPaint(painter: _QrPainter(color: context.colors.onSurface)),
    );
  }
}

class _QrPainter extends CustomPainter {
  const _QrPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const grid = 21;
    final cell = size.width / grid;

    for (var y = 0; y < grid; y++) {
      for (var x = 0; x < grid; x++) {
        if (_shouldFillCell(x, y)) {
          canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), paint);
        }
      }
    }
  }

  bool _shouldFillCell(int x, int y) {
    final isCorner = (x < 7 && y < 7) || (x > 13 && y < 7) || (x < 7 && y > 13);

    if (isCorner) {
      final onOuterFrame =
          x == 0 ||
          x == 6 ||
          x == 14 ||
          x == 20 ||
          y == 0 ||
          y == 6 ||
          y == 14 ||
          y == 20;
      final inInnerSquare =
          ((x >= 2 && x <= 4) && (y >= 2 && y <= 4)) ||
          ((x >= 16 && x <= 18) && (y >= 2 && y <= 4)) ||
          ((x >= 2 && x <= 4) && (y >= 16 && y <= 18));
      return onOuterFrame || inInnerSquare;
    }

    return ((x * 3) + (y * 7) + (x ^ y)) % 5 < 2;
  }

  @override
  bool shouldRepaint(covariant _QrPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _PhoneTransferFigure extends StatelessWidget {
  const _PhoneTransferFigure({
    required this.label,
    this.showCheck = false,
    this.borderColor,
    this.pulseController,
  });

  final String label;
  final bool showCheck;
  final Color? borderColor;
  final AnimationController? pulseController;

  @override
  Widget build(BuildContext context) {
    final phone = Container(
      width: 64,
      height: 88,
      decoration: BoxDecoration(
        color: GritColors.primary,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Center(
            child: Container(
              width: 48,
              height: 72,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF2A2722), Color(0xFF1A1916)],
                ),
              ),
            ),
          ),
          if (showCheck)
            Positioned(
              top: -6,
              left: -6,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: HabitTagColor.emerald.bg,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.colors.bg, width: 2),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.check, size: 11, color: Colors.white),
              ),
            ),
          if (borderColor != null && pulseController != null)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: pulseController!,
                builder: (context, _) => DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: borderColor!.withValues(
                        alpha: 0.40 + (pulseController!.value * 0.60),
                      ),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    return Column(
      children: [
        phone,
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: context.colors.onSurfaceVariant,
            letterSpacing: 0.7,
          ),
        ),
      ],
    );
  }
}

class _ConnectionDot extends StatelessWidget {
  const _ConnectionDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: GritColors.primary,
      ),
    );
  }
}

class _TransferItemRow extends StatelessWidget {
  const _TransferItemRow({
    required this.icon,
    required this.accent,
    required this.title,
    required this.status,
    this.muted = false,
    this.showDivider = true,
  });

  final IconData icon;
  final HabitTagColor accent;
  final String title;
  final String status;
  final bool muted;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        border: showDivider
            ? Border(bottom: BorderSide(color: context.colors.surfaceContainer))
            : null,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: muted ? context.colors.outline : accent.bg,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: muted
                        ? context.colors.outline
                        : context.colors.onSurface,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  status,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    color: context.colors.outline,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SuccessStatTile extends StatelessWidget {
  const _SuccessStatTile({
    required this.accent,
    required this.value,
    required this.label,
  });

  final HabitTagColor accent;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: accent.soft,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: GoogleFonts.manrope(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: accent.text,
              height: 1,
              letterSpacing: -0.36,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: accent.text.withValues(alpha: 0.80),
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
