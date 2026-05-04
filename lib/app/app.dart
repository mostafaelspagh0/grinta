import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router.dart';
import 'theme.dart';
import '../shared/providers/theme_provider.dart';
import '../shared/services/widget_update_service.dart';
import '../features/habits/presentation/providers/today_providers.dart';

class GritApp extends ConsumerWidget {
  const GritApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(routerProvider);

    ref.listen(todayHabitsProvider, (_, next) {
      next.whenData(WidgetUpdateService.update);
    });

    return MaterialApp.router(
      title: 'GritFlow',
      theme: GritTheme.light,
      darkTheme: GritTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
