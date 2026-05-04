import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'app/app.dart';
import 'shared/providers/notification_provider.dart';
import 'shared/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HomeWidget.setAppGroupId('group.com.example.grit');
  final notifService = LocalNotificationService();
  await notifService.initialize();
  runApp(ProviderScope(
    overrides: [
      notificationServiceProvider.overrideWithValue(notifService),
    ],
    child: const GritApp(),
  ));
}
