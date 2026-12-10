import 'dart:async';

import 'package:flutter/foundation.dart';

enum WriteStatus { confirmed, pending, failed }

class SyncController extends ChangeNotifier {
  int _pendingWrites = 0;
  String? _errorMessage;
  bool _isDisposed = false;

  int get pendingWrites => _pendingWrites;

  bool get hasPendingWrites => _pendingWrites > 0;

  String? get errorMessage => _errorMessage;

  bool get hasError => _errorMessage != null;

  Future<WriteStatus> executeWrite(Future<void> Function() operation) async {
    if (_isDisposed) {
      return WriteStatus.failed;
    }

    _pendingWrites++;
    _notifySafely();

    final completion = Completer<WriteStatus>();

    unawaited(_completeWrite(operation, completion));

    return completion.future.timeout(
      const Duration(seconds: 2),
      onTimeout: () => WriteStatus.pending,
    );
  }

  Future<void> _completeWrite(
    Future<void> Function() operation,
    Completer<WriteStatus> completion,
  ) async {
    try {
      await operation();

      completion.complete(WriteStatus.confirmed);
    } catch (_) {
      _errorMessage =
          'A change could not be synchronized. '
          'Refresh your data and try again.';

      completion.complete(WriteStatus.failed);
    } finally {
      _pendingWrites--;
      _notifySafely();
    }
  }

  void clearError() {
    _errorMessage = null;
    _notifySafely();
  }

  void _notifySafely() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
