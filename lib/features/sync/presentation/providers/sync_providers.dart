import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/sync_status.dart';
import '../../data/stub_sync_service.dart';

final syncServiceProvider = Provider<SyncService>((ref) {
  final service = StubSyncService();
  ref.onDispose(service.dispose);
  return service;
});

final syncInfoProvider = StreamProvider<SyncInfo>((ref) {
  final service = ref.watch(syncServiceProvider);
  return service.syncInfoStream;
});
