import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grit/src/theme/grit_colors.dart';
import 'package:grit/features/habits/presentation/providers/habit_providers.dart';
import 'package:grit/features/habits/presentation/providers/habit_form_providers.dart';
import 'package:grit/features/habits/domain/entities/habit_entity.dart';
import 'package:grit/shared/providers/notification_provider.dart';

class AddHabitScreen extends ConsumerStatefulWidget {
  final String? habitId;
  const AddHabitScreen({super.key, this.habitId});

  @override
  ConsumerState<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends ConsumerState<AddHabitScreen> {
  late final TextEditingController _nameController;
  final TextEditingController _countController = TextEditingController();
  final TextEditingController _minutesController = TextEditingController();

  static const _iconKeys = [
    'fitness_center',
    'self_improvement',
    'book',
    'water_drop',
    'bed',
    'restaurant',
    'timer',
    'favorite',
  ];

  static const _iconData = {
    'fitness_center': Icons.fitness_center,
    'self_improvement': Icons.self_improvement,
    'book': Icons.book,
    'water_drop': Icons.water_drop,
    'bed': Icons.bed,
    'restaurant': Icons.restaurant,
    'timer': Icons.timer,
    'favorite': Icons.favorite,
  };

  static const _colorSwatches = {
    'emerald': Color(0xFF059669),
    'cobalt': Color(0xFF2563EB),
    'rose': Color(0xFFE11D48),
    'amber': Color(0xFFD97706),
    'violet': Color(0xFF7C3AED),
    'teal': Color(0xFF0D9488),
  };

  static const _dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  void initState() {
    super.initState();
    final initialState = ref.read(habitFormProvider);
    _nameController = TextEditingController(text: initialState.name);
    _countController.text = initialState.targetCount.toStringAsFixed(0);
    _minutesController.text =
        (initialState.targetDurationSeconds ~/ 60).toString();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadHabitIfEditing();
    });
  }

  void _loadHabitIfEditing() async {
    if (widget.habitId == null) return;
    final habit =
        await ref.read(habitRepositoryProvider).getHabitById(widget.habitId!);
    if (habit != null && mounted) {
      ref.read(habitFormProvider.notifier).loadHabit(habit);
      _nameController.text = habit.name;
      _countController.text =
          (habit.targetCount ?? 1).toStringAsFixed(0);
      _minutesController.text =
          ((habit.targetDurationSeconds ?? 1200) ~/ 60).toString();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _countController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(habitFormProvider);
    final notifier = ref.read(habitFormProvider.notifier);

    return Scaffold(
      backgroundColor: context.colors.bg,
      appBar: AppBar(
        backgroundColor: context.colors.bg,
        elevation: 0,
        title: Text(
          widget.habitId == null ? 'New Habit' : 'Edit Habit',
          style: GoogleFonts.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: context.colors.onSurface,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: context.colors.onSurface),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          // Section 1: Name
          _sectionHeader(context, 'Habit Name'),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.colors.outlineVariant),
            ),
            child: TextField(
              controller: _nameController,
              onChanged: notifier.setName,
              style: GoogleFonts.inter(
                fontSize: 15,
                color: context.colors.onSurface,
              ),
              decoration: InputDecoration(
                hintText: 'e.g. Morning Run',
                hintStyle: GoogleFonts.inter(
                  fontSize: 15,
                  color: context.colors.onSurfaceVariant,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Section 2: Icon & Color
          _sectionHeader(context, 'Icon'),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.colors.outlineVariant),
            ),
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _iconKeys.map((key) {
                final selected = state.iconKey == key;
                return GestureDetector(
                  onTap: () => notifier.setIconKey(key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: selected
                          ? GritColors.primary
                          : context.colors.surfaceVariant,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _iconData[key]!,
                      size: 22,
                      color: selected
                          ? GritColors.onPrimary
                          : context.colors.onSurfaceVariant,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          _sectionHeader(context, 'Color'),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.colors.outlineVariant),
            ),
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _colorSwatches.entries.map((entry) {
                final selected = state.colorValue == entry.key;
                return GestureDetector(
                  onTap: () => notifier.setColorValue(entry.key),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: entry.value,
                      shape: BoxShape.circle,
                      border: selected
                          ? Border.all(color: GritColors.primary, width: 2.5)
                          : null,
                    ),
                    child: selected
                        ? const Icon(Icons.check, color: Colors.white, size: 18)
                        : null,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),

          // Section 3: Frequency
          _sectionHeader(context, 'Frequency'),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.colors.outlineVariant),
            ),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _freqChip(context, 'Daily', FrequencyType.daily, state, notifier),
                    const SizedBox(width: 8),
                    _freqChip(context, 'Specific Days', FrequencyType.specificDays,
                        state, notifier),
                    const SizedBox(width: 8),
                    _freqChip(context,
                        'X/Week', FrequencyType.timesPerWeek, state, notifier),
                  ],
                ),
                if (state.frequencyType == FrequencyType.specificDays) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    children: List.generate(7, (i) {
                      final day = i + 1;
                      final active = state.specificDays.contains(day);
                      return GestureDetector(
                        onTap: () {
                          final days = List<int>.from(state.specificDays);
                          if (active) {
                            days.remove(day);
                          } else {
                            days.add(day);
                            days.sort();
                          }
                          notifier.setSpecificDays(days);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: active
                                ? GritColors.primary
                                : context.colors.surfaceVariant,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              _dayLabels[i],
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: active
                                    ? GritColors.onPrimary
                                    : context.colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
                if (state.frequencyType == FrequencyType.timesPerWeek) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _stepButton(
                        context,
                        icon: Icons.remove,
                        onTap: state.timesPerWeek > 1
                            ? () => notifier
                                .setTimesPerWeek(state.timesPerWeek - 1)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${state.timesPerWeek} day${state.timesPerWeek > 1 ? 's' : ''} / week',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: context.colors.onSurface,
                        ),
                      ),
                      const SizedBox(width: 12),
                      _stepButton(
                        context,
                        icon: Icons.add,
                        onTap: state.timesPerWeek < 7
                            ? () => notifier
                                .setTimesPerWeek(state.timesPerWeek + 1)
                            : null,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Section 4: Goal Type
          _sectionHeader(context, 'Goal Type'),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.colors.outlineVariant),
            ),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _goalChip(context, 'Check-in', GoalType.check, state, notifier),
                    const SizedBox(width: 8),
                    _goalChip(context, 'Count', GoalType.count, state, notifier),
                    const SizedBox(width: 8),
                    _goalChip(context, 'Timer', GoalType.timer, state, notifier),
                  ],
                ),
                if (state.goalType == GoalType.count) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'Target count:',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 80,
                        child: TextField(
                          controller: _countController,
                          keyboardType: TextInputType.number,
                          onChanged: (v) {
                            final parsed = double.tryParse(v);
                            if (parsed != null) {
                              notifier.setTargetCount(parsed);
                            }
                          },
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            color: context.colors.onSurface,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                  color: context.colors.outlineVariant),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                  color: context.colors.outlineVariant),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (state.goalType == GoalType.timer) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'Duration (minutes):',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 80,
                        child: TextField(
                          controller: _minutesController,
                          keyboardType: TextInputType.number,
                          onChanged: (v) {
                            final parsed = int.tryParse(v);
                            if (parsed != null) {
                              notifier
                                  .setTargetDurationSeconds(parsed * 60);
                            }
                          },
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            color: context.colors.onSurface,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                  color: context.colors.outlineVariant),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                  color: context.colors.outlineVariant),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: state.isValid
                  ? () async {
                      await ref
                          .read(habitFormProvider.notifier)
                          .save(ref, existingId: widget.habitId);
                      if (widget.habitId != null) {
                        final reminderRepo = ref.read(reminderRepositoryProvider);
                        final notifService = ref.read(notificationServiceProvider);
                        final reminders = await reminderRepo.getRemindersForHabit(widget.habitId!);
                        await notifService.cancelHabitReminder(widget.habitId!);
                        for (final r in reminders) {
                          if (r.isEnabled && r.deletedAt == null) {
                            await notifService.scheduleHabitReminder(
                              habitId: r.habitId,
                              habitName: state.name,
                              hour: r.hour,
                              minute: r.minute,
                              daysOfWeek: r.daysOfWeek,
                            );
                          }
                        }
                      }
                      if (context.mounted) context.pop();
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: GritColors.primary,
                disabledBackgroundColor: context.colors.surfaceVariant,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                widget.habitId == null ? 'Create Habit' : 'Save Changes',
                style: GoogleFonts.manrope(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: state.isValid
                      ? GritColors.onPrimary
                      : context.colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    return Text(
      title,
      style: GoogleFonts.manrope(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: context.colors.onSurfaceVariant,
        letterSpacing: 0.8,
      ),
    );
  }

  Widget _freqChip(
    BuildContext context,
    String label,
    FrequencyType type,
    HabitFormState state,
    HabitFormNotifier notifier,
  ) {
    final selected = state.frequencyType == type;
    return GestureDetector(
      onTap: () => notifier.setFrequencyType(type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color:
              selected ? GritColors.primary : context.colors.surfaceVariant,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected
                ? GritColors.onPrimary
                : context.colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _goalChip(
    BuildContext context,
    String label,
    GoalType type,
    HabitFormState state,
    HabitFormNotifier notifier,
  ) {
    final selected = state.goalType == type;
    return GestureDetector(
      onTap: () => notifier.setGoalType(type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color:
              selected ? GritColors.primary : context.colors.surfaceVariant,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected
                ? GritColors.onPrimary
                : context.colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _stepButton(BuildContext context, {required IconData icon, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: onTap != null
              ? GritColors.primary
              : context.colors.surfaceVariant,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 18,
          color: onTap != null
              ? GritColors.onPrimary
              : context.colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
