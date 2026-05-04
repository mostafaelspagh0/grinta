import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grit/shared/providers/auth_provider.dart';
import 'package:grit/src/theme/grit_colors.dart';

class OnboardingFormScreen extends ConsumerStatefulWidget {
  const OnboardingFormScreen({super.key});

  @override
  ConsumerState<OnboardingFormScreen> createState() =>
      _OnboardingFormScreenState();
}

class _OnboardingFormScreenState extends ConsumerState<OnboardingFormScreen> {
  final _nameController = TextEditingController(text: 'Sarah');
  final _nameFocusNode = FocusNode();

  int _step = 0;
  int _selectedGoalIndex = 0;
  int _selectedTimeIndex = 1;
  bool _quietHoursEnabled = true;

  final Set<int> _selectedHabitIndices = {0, 1, 2, 4, 8};
  final Set<int> _activeDayIndices = {0, 1, 2, 3, 4};
  final List<bool> _permissionEnabled = [true, true, true, false];

  static const _goals = [
    _GoalOption(Icons.self_improvement, 'Build healthier routines'),
    _GoalOption(Icons.psychology, 'Improve focus & productivity'),
    _GoalOption(Icons.fitness_center, 'Get in better shape'),
    _GoalOption(Icons.spa, 'Reduce stress & sleep better'),
  ];

  static const _habits = [
    _HabitOption(
      icon: Icons.self_improvement,
      title: 'Meditate',
      subtitle: 'Mindfulness',
      tag: HabitTagColor.violet,
    ),
    _HabitOption(
      icon: Icons.water_drop,
      title: 'Drink water',
      subtitle: 'Health',
      tag: HabitTagColor.cobalt,
    ),
    _HabitOption(
      icon: Icons.menu_book,
      title: 'Read',
      subtitle: 'Learning',
      tag: HabitTagColor.amber,
    ),
    _HabitOption(
      icon: Icons.directions_run,
      title: 'Run',
      subtitle: 'Outdoor',
      tag: HabitTagColor.lime,
    ),
    _HabitOption(
      icon: Icons.fitness_center,
      title: 'Workout',
      subtitle: 'Fitness',
      tag: HabitTagColor.rose,
    ),
    _HabitOption(
      icon: Icons.edit_note,
      title: 'Journal',
      subtitle: 'Reflection',
      tag: HabitTagColor.slate,
    ),
    _HabitOption(
      icon: Icons.bedtime,
      title: 'Sleep early',
      subtitle: 'Recovery',
      tag: HabitTagColor.indigo,
    ),
    _HabitOption(
      icon: Icons.no_food,
      title: 'No sugar',
      subtitle: 'Diet',
      tag: HabitTagColor.pink,
    ),
    _HabitOption(
      icon: Icons.language,
      title: 'Study language',
      subtitle: 'Focus',
      tag: HabitTagColor.indigo,
    ),
  ];

  static const _startTimes = [
    _StartTimeOption(label: 'Early bird', value: '6:30'),
    _StartTimeOption(label: 'Morning', value: '8:00'),
    _StartTimeOption(label: 'Afternoon', value: '12:00'),
    _StartTimeOption(label: 'Custom', icon: Icons.schedule),
  ];

  static const _permissions = [
    _PermissionOption(
      icon: Icons.notifications_active,
      title: 'Notifications',
      description: 'Daily reminders + streak warnings',
      tag: HabitTagColor.amber,
    ),
    _PermissionOption(
      icon: Icons.favorite,
      title: 'Apple Health',
      description: 'Auto-track workouts & sleep',
      tag: HabitTagColor.rose,
    ),
    _PermissionOption(
      icon: Icons.cloud_sync,
      title: 'iCloud sync',
      description: 'Backup & sync across your devices',
      tag: HabitTagColor.cobalt,
    ),
    _PermissionOption(
      icon: Icons.location_on,
      title: 'Location',
      description: 'Smart reminders by place',
      tag: HabitTagColor.teal,
    ),
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _handleBack() {
    FocusScope.of(context).unfocus();
    if (_step > 0) {
      setState(() => _step -= 1);
      return;
    }
    if (context.canPop()) {
      context.pop();
    }
  }

  void _handleContinue() {
    FocusScope.of(context).unfocus();
    if (_step < 3) {
      setState(() => _step += 1);
      return;
    }
    _completeForm();
  }

  void _completeForm() {
    FocusScope.of(context).unfocus();
    ref.read(authNotifierProvider).completeOnboardingForm();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBack();
      },
      child: Scaffold(
        backgroundColor: context.colors.bg,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
                  child: switch (_step) {
                    0 => _buildStepOne(context),
                    1 => _buildStepTwo(context),
                    2 => _buildStepThree(context),
                    _ => _buildStepFour(context),
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
                child: _step == 3
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _PrimaryButton(
                            label: 'Finish setup',
                            icon: Icons.check_circle,
                            onTap: _completeForm,
                          ),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: _completeForm,
                            behavior: HitTestBehavior.opaque,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Text(
                                'Maybe later',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : _PrimaryButton(label: 'Continue', onTap: _handleContinue),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepOne(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepHeader(step: 1, onSkip: _completeForm),
        const SizedBox(height: 24),
        const _ProgressBar(filledSegments: 1),
        const SizedBox(height: 28),
        Text(
          'What should we call you?',
          style: GoogleFonts.manrope(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            height: 1.15,
            letterSpacing: -0.7,
            color: context.colors.onBg,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'This is just for greetings — you can change it anytime.',
          style: GoogleFonts.inter(
            fontSize: 14,
            height: 1.5,
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 28),
        const _SectionLabel('NAME'),
        const SizedBox(height: 6),
        _NameField(controller: _nameController, focusNode: _nameFocusNode),
        const SizedBox(height: 20),
        const _SectionLabel('WHY ARE YOU HERE?'),
        const SizedBox(height: 6),
        ...List.generate(_goals.length, (index) {
          final option = _goals[index];
          final selected = index == _selectedGoalIndex;
          return Padding(
            padding: EdgeInsets.only(
              bottom: index == _goals.length - 1 ? 0 : 8,
            ),
            child: _GoalTile(
              icon: option.icon,
              label: option.label,
              selected: selected,
              onTap: () => setState(() => _selectedGoalIndex = index),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStepTwo(BuildContext context) {
    final count = _selectedHabitIndices.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _BackHeader(step: 2, onBack: _handleBack),
        const SizedBox(height: 24),
        const _ProgressBar(filledSegments: 2),
        const SizedBox(height: 22),
        Text(
          'Pick a few habits to start',
          style: GoogleFonts.manrope(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            height: 1.15,
            letterSpacing: -0.6,
            color: context.colors.onBg,
          ),
        ),
        const SizedBox(height: 6),
        Text.rich(
          TextSpan(
            text: 'You can add more later. ',
            style: GoogleFonts.inter(
              fontSize: 13,
              height: 1.5,
              color: context.colors.onSurfaceVariant,
            ),
            children: [
              TextSpan(
                text: '$count selected',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: context.colors.onBg,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _habits.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            mainAxisExtent: 112,
          ),
          itemBuilder: (context, index) {
            final option = _habits[index];
            final selected = _selectedHabitIndices.contains(index);
            return _HabitCard(
              option: option,
              selected: selected,
              onTap: () {
                setState(() {
                  if (selected) {
                    _selectedHabitIndices.remove(index);
                  } else {
                    _selectedHabitIndices.add(index);
                  }
                });
              },
            );
          },
        ),
        const SizedBox(height: 16),
        _DashedButton(label: 'Create my own', onTap: () {}),
      ],
    );
  }

  Widget _buildStepThree(BuildContext context) {
    const dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _BackHeader(step: 3, onBack: _handleBack),
        const SizedBox(height: 24),
        const _ProgressBar(filledSegments: 3),
        const SizedBox(height: 22),
        Text(
          'When do you want reminders?',
          style: GoogleFonts.manrope(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            height: 1.15,
            letterSpacing: -0.6,
            color: context.colors.onBg,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'We\'ll nudge you gently. Quiet hours auto-apply.',
          style: GoogleFonts.inter(
            fontSize: 13,
            height: 1.5,
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 22),
        const _SectionLabel('DAILY START TIME'),
        const SizedBox(height: 8),
        Row(
          children: List.generate(_startTimes.length, (index) {
            final option = _startTimes[index];
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: index == _startTimes.length - 1 ? 0 : 8,
                ),
                child: _TimeChip(
                  option: option,
                  selected: index == _selectedTimeIndex,
                  onTap: () => setState(() => _selectedTimeIndex = index),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 18),
        const _SectionLabel('ACTIVE DAYS'),
        const SizedBox(height: 8),
        Row(
          children: List.generate(dayLabels.length, (index) {
            final selected = _activeDayIndices.contains(index);
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: index == dayLabels.length - 1 ? 0 : 6,
                ),
                child: _DayToggle(
                  label: dayLabels[index],
                  selected: selected,
                  onTap: () {
                    setState(() {
                      if (selected) {
                        _activeDayIndices.remove(index);
                      } else {
                        _activeDayIndices.add(index);
                      }
                    });
                  },
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 18),
        const _SectionLabel('QUIET HOURS'),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: context.colors.outlineVariant),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '10:00 PM — 7:00 AM',
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: context.colors.onBg,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'No notifications during these hours',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _SwitchPill(
                value: _quietHoursEnabled,
                onTap: () {
                  setState(() => _quietHoursEnabled = !_quietHoursEnabled);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepFour(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _BackHeader(step: 4, onBack: _handleBack),
        const SizedBox(height: 24),
        const _ProgressBar(filledSegments: 4),
        const SizedBox(height: 24),
        Text(
          'Last thing — permissions',
          style: GoogleFonts.manrope(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            height: 1.15,
            letterSpacing: -0.65,
            color: context.colors.onBg,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'All optional. Skip and enable later in Settings.',
          style: GoogleFonts.inter(
            fontSize: 13,
            height: 1.5,
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 22),
        ...List.generate(_permissions.length, (index) {
          final option = _permissions[index];
          return Padding(
            padding: EdgeInsets.only(
              bottom: index == _permissions.length - 1 ? 0 : 8,
            ),
            child: _PermissionRow(
              option: option,
              enabled: _permissionEnabled[index],
              onTap: () {
                setState(() {
                  _permissionEnabled[index] = !_permissionEnabled[index];
                });
              },
            ),
          );
        }),
      ],
    );
  }
}

class _StepHeader extends StatelessWidget {
  final int step;
  final VoidCallback onSkip;

  const _StepHeader({required this.step, required this.onSkip});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'STEP $step OF 4',
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.72,
            color: context.colors.outline,
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: onSkip,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              'Skip',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: context.colors.outline,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BackHeader extends StatelessWidget {
  final int step;
  final VoidCallback onBack;

  const _BackHeader({required this.step, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: onBack,
          behavior: HitTestBehavior.opaque,
          child: SizedBox(
            width: 22,
            height: 22,
            child: Icon(Icons.arrow_back, size: 22, color: context.colors.onBg),
          ),
        ),
        Expanded(
          child: Text(
            'STEP $step OF 4',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.72,
              color: context.colors.outline,
            ),
          ),
        ),
        const SizedBox(width: 22),
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final int filledSegments;

  const _ProgressBar({required this.filledSegments});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(4, (index) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index == 3 ? 0 : 4),
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: index < filledSegments
                    ? GritColors.primary
                    : context.colors.outlineVariant,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.66,
        color: context.colors.onSurfaceVariant,
      ),
    );
  }
}

class _NameField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;

  const _NameField({required this.controller, required this.focusNode});

  @override
  Widget build(BuildContext context) {
    return Focus(
      child: Builder(
        builder: (ctx) {
          final hasFocus = Focus.of(ctx).hasFocus;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: hasFocus
                    ? GritColors.primary
                    : context.colors.outlineVariant,
                width: hasFocus ? 2 : 1,
              ),
            ),
            child: TextFormField(
              controller: controller,
              focusNode: focusNode,
              autofocus: true,
              style: GoogleFonts.manrope(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: context.colors.onBg,
              ),
              decoration: InputDecoration(
                hintText: 'Sarah',
                hintStyle: GoogleFonts.manrope(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: context.colors.outline,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: InputBorder.none,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GoalTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _GoalTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? GritColors.primary : context.colors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? GritColors.primary
                : context.colors.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: selected ? Colors.white : context.colors.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : context.colors.onBg,
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle, size: 20, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  final _HabitOption option;
  final bool selected;
  final VoidCallback onTap;

  const _HabitCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final subtitleColor = selected
        ? Colors.white.withValues(alpha: 0.7)
        : context.colors.outline;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected ? option.tag.bg : context.colors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? Colors.transparent
                : context.colors.outlineVariant,
          ),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.22)
                        : option.tag.soft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    option.icon,
                    size: 18,
                    color: selected ? Colors.white : option.tag.bg,
                  ),
                ),
                const Spacer(),
                Text(
                  option.title,
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                    color: selected ? Colors.white : context.colors.onBg,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  option.subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                    color: subtitleColor,
                  ),
                ),
              ],
            ),
            if (selected)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.check, size: 12, color: option.tag.text),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DashedButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _DashedButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: _DashedBorderPainter(
          color: context.colors.outlineVariant,
          radius: 14,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add, size: 16, color: context.colors.onSurfaceVariant),
              const SizedBox(width: 4),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeChip extends StatelessWidget {
  final _StartTimeOption option;
  final bool selected;
  final VoidCallback onTap;

  const _TimeChip({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? GritColors.primary : context.colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? GritColors.primary
                : context.colors.outlineVariant,
          ),
        ),
        child: Column(
          children: [
            Text(
              option.label,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: selected
                    ? Colors.white.withValues(alpha: 0.7)
                    : context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            if (option.value != null)
              Text(
                option.value!,
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : context.colors.onBg,
                ),
              )
            else
              Icon(
                option.icon,
                size: 16,
                color: selected ? Colors.white : context.colors.onBg,
              ),
          ],
        ),
      ),
    );
  }
}

class _DayToggle extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DayToggle({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: selected ? GritColors.primary : context.colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? GritColors.primary
                : context.colors.outlineVariant,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : context.colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  final _PermissionOption option;
  final bool enabled;
  final VoidCallback onTap;

  const _PermissionRow({
    required this.option,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: option.tag.soft,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(option.icon, size: 20, color: option.tag.bg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  option.title,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.colors.onBg,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  option.description,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _SwitchPill(value: enabled, onTap: onTap),
        ],
      ),
    );
  }
}

class _SwitchPill extends StatelessWidget {
  final bool value;
  final VoidCallback onTap;

  const _SwitchPill({required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 44,
        height: 26,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: value ? GritColors.primary : context.colors.outlineVariant,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Align(
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  const _PrimaryButton({required this.label, required this.onTap, this.icon});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: GritColors.primary,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: GritColors.onPrimary),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: GritColors.onPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  const _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    const dashWidth = 6.0;
    const dashSpace = 4.0;

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}

class _GoalOption {
  final IconData icon;
  final String label;

  const _GoalOption(this.icon, this.label);
}

class _HabitOption {
  final IconData icon;
  final String title;
  final String subtitle;
  final HabitTagColor tag;

  const _HabitOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tag,
  });
}

class _StartTimeOption {
  final String label;
  final String? value;
  final IconData? icon;

  const _StartTimeOption({required this.label, this.value, this.icon});
}

class _PermissionOption {
  final IconData icon;
  final String title;
  final String description;
  final HabitTagColor tag;

  const _PermissionOption({
    required this.icon,
    required this.title,
    required this.description,
    required this.tag,
  });
}
