import 'dart:io';
import 'package:home_widget/home_widget.dart';
import 'package:grit/features/habits/presentation/providers/today_providers.dart';

class WidgetUpdateService {
  static const _androidName = 'GritWidgetProvider';
  static const _iOSName = 'GritWidget';

  static Future<void> update(List<TodayHabitItem> items) async {
    if (!Platform.isAndroid && !Platform.isIOS) return;
    final completed = items.where((i) => i.isCompleted).length;
    final total = items.length;
    final now = DateTime.now();
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final dateLabel = '${weekdays[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';

    await Future.wait([
      HomeWidget.saveWidgetData<int>('completed_count', completed),
      HomeWidget.saveWidgetData<int>('total_count', total),
      HomeWidget.saveWidgetData<String>('date_label', dateLabel),
    ]);
    await HomeWidget.updateWidget(
      androidName: _androidName,
      iOSName: _iOSName,
    );
  }
}
