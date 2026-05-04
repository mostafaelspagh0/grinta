import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/grit_colors.dart';

class GritTabBar extends StatelessWidget {
  final int activeIndex;
  final ValueChanged<int>? onTabChanged;

  const GritTabBar({
    super.key,
    this.activeIndex = 0,
    this.onTabChanged,
  });

  static const _tabs = [
    _TabItem(label: 'Today', activeIcon: Icons.today, outlineIcon: Icons.today_outlined),
    _TabItem(label: 'Calendar', activeIcon: Icons.calendar_month, outlineIcon: Icons.calendar_month_outlined),
    _TabItem(label: 'Stats', activeIcon: Icons.insights, outlineIcon: Icons.insights_outlined),
    _TabItem(label: 'Settings', activeIcon: Icons.settings, outlineIcon: Icons.settings_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.85),
            border: Border(
              top: BorderSide(color: context.colors.outlineVariant, width: 0.5),
            ),
          ),
          padding: const EdgeInsets.only(top: 8, bottom: 22, left: 8, right: 8),
          child: Row(
            children: List.generate(_tabs.length, (i) {
              final tab = _tabs[i];
              final isActive = i == activeIndex;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onTabChanged != null ? () => onTabChanged!(i) : null,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isActive ? tab.activeIcon : tab.outlineIcon,
                        size: 24,
                        color: isActive
                            ? GritColors.primary
                            : context.colors.outline,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        tab.label,
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: isActive
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: isActive
                              ? GritColors.primary
                              : context.colors.outline,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _TabItem {
  final String label;
  final IconData activeIcon;
  final IconData outlineIcon;

  const _TabItem({
    required this.label,
    required this.activeIcon,
    required this.outlineIcon,
  });
}
