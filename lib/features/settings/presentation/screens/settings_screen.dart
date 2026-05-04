import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grit/src/theme/grit_colors.dart';
import 'package:grit/src/theme/grit_gradients.dart';
import 'package:grit/src/widgets/grit_level_badge.dart';
import 'package:grit/src/widgets/grit_toggle.dart';
import 'package:grit/shared/providers/theme_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final isAppDark = Theme.of(context).brightness == Brightness.dark;
    final headingColor = isAppDark
        ? const Color(0xFFE9D5FF)
        : const Color(0xFF6D28D9);

    return Scaffold(
      backgroundColor: context.colors.bg,
      body: Container(
        decoration: BoxDecoration(
          gradient:
              isAppDark ? GritGradients.skyWashDark : GritGradients.skyWash,
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Text(
                'Settings',
                style: GoogleFonts.manrope(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: headingColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tune the experience to your liking',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              const GritLevelBadge(),
              const SizedBox(height: 22),

              const _SectionHeader('APP'),
              _SettingsCard(
                children: [
                  _Tile(
                    icon: Icons.dark_mode,
                    iconGradient: GritGradients.aurora,
                    glowColor: const Color(0xFF06B6D4),
                    title: 'Dark Mode',
                    subtitle: isDark ? 'Enabled' : 'Following manual',
                    trailing: GritToggle(
                      on: isDark,
                      onChanged: (v) => ref
                          .read(themeModeProvider.notifier)
                          .state = v ? ThemeMode.dark : ThemeMode.light,
                    ),
                  ),
                  _Divider(),
                  _Tile(
                    icon: Icons.notifications_outlined,
                    iconGradient: GritGradients.sunrise,
                    glowColor: const Color(0xFFFF7E5F),
                    title: 'Notifications',
                    subtitle: 'Coming soon',
                    trailing: const GritToggle(on: false, onChanged: null),
                  ),
                ],
              ),

              const SizedBox(height: 18),
              const _SectionHeader('DATA'),
              _SettingsCard(
                children: [
                  _Tile(
                    icon: Icons.sync,
                    iconGradient: GritGradients.ocean,
                    glowColor: const Color(0xFF3B82F6),
                    title: 'Device Sync',
                    subtitle: 'Mirror habits across devices',
                    onTap: () => context.push('/sync'),
                  ),
                  _Divider(),
                  _Tile(
                    icon: Icons.upload_file_outlined,
                    iconGradient: GritGradients.meadow,
                    glowColor: const Color(0xFF10B981),
                    title: 'Export Data',
                    subtitle: 'Download a backup',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Export coming soon')),
                      );
                    },
                  ),
                  _Divider(),
                  _Tile(
                    icon: Icons.delete_forever_outlined,
                    iconGradient: GritGradients.ember,
                    glowColor: const Color(0xFFEF4444),
                    title: 'Clear All Data',
                    subtitle: 'Remove all habits and logs',
                    titleColor: GritColors.error,
                    onTap: () => _showClearDataDialog(context),
                  ),
                ],
              ),

              const SizedBox(height: 18),
              const _SectionHeader('ABOUT'),
              _SettingsCard(
                children: [
                  _Tile(
                    icon: Icons.info_outline,
                    iconGradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF818CF8), Color(0xFF4338CA)],
                    ),
                    glowColor: const Color(0xFF6366F1),
                    title: 'Version',
                    subtitle: '1.0.0',
                  ),
                  _Divider(),
                  _Tile(
                    icon: Icons.feedback_outlined,
                    iconGradient: GritGradients.cosmic,
                    glowColor: const Color(0xFF7C3AED),
                    title: 'Feedback',
                    subtitle: 'Tell us what to improve',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Feedback coming soon')),
                      );
                    },
                  ),
                  _Divider(),
                  _Tile(
                    icon: Icons.shield_outlined,
                    iconGradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF64748B), Color(0xFF334155)],
                    ),
                    glowColor: const Color(0xFF475569),
                    title: 'Privacy Policy',
                    subtitle: 'How your data is handled',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Privacy policy coming soon')),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showClearDataDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Clear All Data',
          style: GoogleFonts.manrope(fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'This will delete all your habits and logs. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Data cleared (not implemented yet)')),
              );
            },
            child: Text('Delete', style: TextStyle(color: GritColors.error)),
          ),
        ],
      ),
    );
  }
}

// ─── Section header ─────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 0, 8),
        child: Text(
          title,
          style: GoogleFonts.manrope(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: context.colors.onSurfaceVariant,
            letterSpacing: 1.0,
          ),
        ),
      );
}

// ─── Settings card ──────────────────────────────────────────────────────────

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 64),
      child: Divider(height: 1, color: context.colors.outlineVariant),
    );
  }
}

// ─── Tile ───────────────────────────────────────────────────────────────────

class _Tile extends StatelessWidget {
  final IconData icon;
  final LinearGradient iconGradient;
  final Color glowColor;
  final String title;
  final String? subtitle;
  final Color? titleColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _Tile({
    required this.icon,
    required this.iconGradient,
    required this.glowColor,
    required this.title,
    this.subtitle,
    this.titleColor,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final defaultTrailing = onTap == null
        ? null
        : Icon(Icons.chevron_right,
            color: context.colors.onSurfaceVariant);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: iconGradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: glowColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: titleColor ?? context.colors.onSurface,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing ?? defaultTrailing ?? const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}
