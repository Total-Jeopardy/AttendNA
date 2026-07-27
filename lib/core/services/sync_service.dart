import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum SyncStatus { synced, syncing, pending, offline }

class SyncService {
  SyncService({
    required Box<dynamic> syncQueue,
    required SupabaseClient? supabase,
    Connectivity? connectivity,
  }) : _syncQueue = syncQueue,
       _supabase = supabase,
       _connectivity = connectivity ?? Connectivity() {
    _status = _supabase == null
        ? SyncStatus.offline
        : (_syncQueue.isEmpty ? SyncStatus.synced : SyncStatus.pending);
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _handleConnectivityChange,
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('SyncService connectivity stream failed: $error');
        _emit(_syncQueue.isEmpty ? SyncStatus.synced : SyncStatus.offline);
      },
    );
    unawaited(_primeConnectivityStatus());
  }

  static const int _deadLetterAttemptLimit = 5;
  static const Duration _reconnectDebounce = Duration(seconds: 2);

  final Box<dynamic> _syncQueue;
  final SupabaseClient? _supabase;
  final Connectivity _connectivity;
  final StreamController<SyncStatus> _statusController =
      StreamController<SyncStatus>.broadcast();

  late final StreamSubscription<List<ConnectivityResult>>
  _connectivitySubscription;

  Timer? _drainDebounce;
  SyncStatus _status = SyncStatus.synced;
  bool _isDraining = false;

  Stream<SyncStatus> get statusStream async* {
    yield _status;
    yield* _statusController.stream;
  }

  Future<void> drain() async {
    if (_isDraining) {
      return;
    }

    _isDraining = true;
    _emit(SyncStatus.syncing);

    try {
      if (_supabase == null) {
        _emit(_syncQueue.isEmpty ? SyncStatus.synced : SyncStatus.offline);
        _isDraining = false;
        return;
      }

      final entries = await _readQueueEntries();
      for (final entry in entries) {
        try {
          await _supabase.from(entry.table).upsert(entry.payload);
          await _syncQueue.delete(entry.key);
        } catch (error) {
          final nextAttempts = entry.attempts + 1;
          if (nextAttempts >= _deadLetterAttemptLimit) {
            debugPrint(
              'SyncService dead letter: ${entry.table} ${entry.key} $error',
            );
            await _syncQueue.delete(entry.key);
          } else {
            await _syncQueue.put(entry.key, {
              ...entry.raw,
              'attempts': nextAttempts,
            });
          }
        }
      }

      _emit(_syncQueue.isEmpty ? SyncStatus.synced : SyncStatus.pending);
    } catch (error) {
      debugPrint('SyncService drain failed: $error');
      _emit(_syncQueue.isEmpty ? SyncStatus.synced : SyncStatus.offline);
    } finally {
      _isDraining = false;
    }
  }

  Future<void> dispose() async {
    _drainDebounce?.cancel();
    await _connectivitySubscription.cancel();
    await _statusController.close();
  }

  Future<List<_QueueEntry>> _readQueueEntries() async {
    final entries = <_QueueEntry>[];
    final keys = _syncQueue.keys.toList(growable: false);

    for (final key in keys) {
      final value = _syncQueue.get(key);
      final entry = _QueueEntry.tryParse(key, value);
      if (entry == null) {
        debugPrint('SyncService removing invalid queue entry: $key');
        try {
          await _syncQueue.delete(key);
        } catch (error) {
          debugPrint('SyncService failed to remove invalid entry: $error');
        }
        continue;
      }
      entries.add(entry);
    }

    entries.sort((a, b) => a.queuedAt.compareTo(b.queuedAt));
    return entries;
  }

  void _handleConnectivityChange(List<ConnectivityResult> results) {
    if (_isOffline(results)) {
      _drainDebounce?.cancel();
      _emit(SyncStatus.offline);
      return;
    }

    _drainDebounce?.cancel();
    _drainDebounce = Timer(_reconnectDebounce, () {
      unawaited(drain());
    });
  }

  Future<void> _primeConnectivityStatus() async {
    try {
      final results = await _connectivity.checkConnectivity();
      if (_isOffline(results)) {
        _emit(SyncStatus.offline);
        return;
      }

      if (_syncQueue.isNotEmpty) {
        _drainDebounce?.cancel();
        _drainDebounce = Timer(_reconnectDebounce, () {
          unawaited(drain());
        });
      } else {
        _emit(SyncStatus.synced);
      }
    } catch (error) {
      debugPrint('SyncService connectivity check failed: $error');
      _emit(_syncQueue.isEmpty ? SyncStatus.synced : SyncStatus.offline);
    }
  }

  bool _isOffline(List<ConnectivityResult> results) {
    return results.length == 1 && results.first == ConnectivityResult.none;
  }

  void _emit(SyncStatus status) {
    _status = status;
    if (!_statusController.isClosed) {
      _statusController.add(status);
    }
  }
}

class _QueueEntry {
  const _QueueEntry({
    required this.key,
    required this.table,
    required this.payload,
    required this.queuedAt,
    required this.attempts,
    required this.raw,
  });

  final dynamic key;
  final String table;
  final Map<String, dynamic> payload;
  final DateTime queuedAt;
  final int attempts;
  final Map<String, dynamic> raw;

  static _QueueEntry? tryParse(dynamic key, Object? value) {
    if (value is! Map) {
      return null;
    }

    final raw = Map<String, dynamic>.from(value);
    final table = raw['table'];
    final payload = raw['payload'];
    final queuedAt = raw['queued_at'];
    final attempts = raw['attempts'];

    if (table is! String ||
        table.isEmpty ||
        payload is! Map ||
        queuedAt is! String) {
      return null;
    }

    return _QueueEntry(
      key: key,
      table: table,
      payload: Map<String, dynamic>.from(payload),
      queuedAt:
          DateTime.tryParse(queuedAt) ?? DateTime.fromMillisecondsSinceEpoch(0),
      attempts: attempts is int ? attempts : 0,
      raw: raw,
    );
  }
}
