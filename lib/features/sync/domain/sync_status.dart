enum SyncConnectionStatus { online, offline }

enum SyncState { idle, syncing, synced, pending, failed }

class SyncInfo {
  final SyncState state;
  final SyncConnectionStatus connection;
  final DateTime? lastSyncedAt;
  final String? errorMessage;
  final int pendingChanges;

  const SyncInfo({
    this.state = SyncState.idle,
    this.connection = SyncConnectionStatus.offline,
    this.lastSyncedAt,
    this.errorMessage,
    this.pendingChanges = 0,
  });

  SyncInfo copyWith({
    SyncState? state,
    SyncConnectionStatus? connection,
    DateTime? lastSyncedAt,
    String? errorMessage,
    int? pendingChanges,
  }) => SyncInfo(
    state: state ?? this.state,
    connection: connection ?? this.connection,
    lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    errorMessage: errorMessage ?? this.errorMessage,
    pendingChanges: pendingChanges ?? this.pendingChanges,
  );
}

abstract interface class SyncService {
  Stream<SyncInfo> get syncInfoStream;
  SyncInfo get currentInfo;
  // TODO(backend): implement actual sync when ASP.NET Core backend is ready
  Future<void> sync();
}
