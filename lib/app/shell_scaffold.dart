import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import '../src/theme/grit_colors.dart';

class ShellScaffold extends StatelessWidget {
  final Widget child;
  const ShellScaffold({super.key, required this.child});

  static const _tabs = [
    _TabItem(path: '/today', icon: Icons.today_outlined, activeIcon: Icons.today, label: 'Today'),
    _TabItem(path: '/habits', icon: Icons.checklist_outlined, activeIcon: Icons.checklist, label: 'Habits'),
    _TabItem(path: '/analytics', icon: Icons.insights_outlined, activeIcon: Icons.insights, label: 'Analytics'),
    _TabItem(path: '/settings', icon: Icons.settings_outlined, activeIcon: Icons.settings, label: 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final currentIndex = _tabs.indexWhere((t) => location.startsWith(t.path));
    final index = currentIndex < 0 ? 0 : currentIndex;

    return Scaffold(
      backgroundColor: context.colors.bg,
      body: child,
      bottomNavigationBar: _GlassTabBar(tabs: _tabs, currentIndex: index),
    );
  }
}

class _TabItem {
  final String path;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _TabItem({required this.path, required this.icon, required this.activeIcon, required this.label});
}

class _GlassTabBar extends StatelessWidget {
  final List<_TabItem> tabs;
  final int currentIndex;
  const _GlassTabBar({required this.tabs, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          decoration: BoxDecoration(
            color: context.colors.surface.withValues(alpha: 0.85),
            border: Border(top: BorderSide(color: context.colors.outlineVariant)),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 56,
              child: Row(
                children: List.generate(tabs.length, (i) {
                  final isActive = i == currentIndex;
                  final tab = tabs[i];
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => context.go(tab.path),
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isActive ? tab.activeIcon : tab.icon,
                            size: 22,
                            color: isActive ? context.colors.onSurface : context.colors.outline,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tab.label,
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                              color: isActive ? context.colors.onSurface : context.colors.outline,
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
        ),
      ),
    );
  }
}
