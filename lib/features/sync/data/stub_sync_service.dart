import 'dart:async';
import '../domain/sync_status.dart';

/// Stub implementation — replace with real backend sync when ASP.NET Core is ready.
class StubSyncService implements SyncService {
  final _controller = StreamController<SyncInfo>.broadcast();
  // ignore: prefer_final_fields
  SyncInfo _info = const SyncInfo(
    state: SyncState.idle,
    connection: SyncConnectionStatus.offline,
  );

  @override
  Stream<SyncInfo> get syncInfoStream => _controller.stream;

  @override
  SyncInfo get currentInfo => _info;

  @override
  Future<void> sync() async {
    // TODO(backend): implement real sync
  }

  void dispose() => _controller.close();
}
