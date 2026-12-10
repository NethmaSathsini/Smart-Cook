import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

class ConnectivityController extends ChangeNotifier {
  final Connectivity _connectivity;

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  bool _hasConnection = false;
  bool _isChecking = true;
  bool _hasError = false;
  bool _isDisposed = false;

  ConnectivityController({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity() {
    _subscription = _connectivity.onConnectivityChanged.listen(
      _updateConnection,
      onError: (Object error) {
        _handleError();
      },
    );

    unawaited(checkConnection());
  }

  bool get hasConnection => _hasConnection;

  bool get isOffline => !_isChecking && !_hasError && !_hasConnection;

  bool get isChecking => _isChecking;

  bool get hasError => _hasError;

  Future<void> checkConnection() async {
    if (_isDisposed) {
      return;
    }

    try {
      final results = await _connectivity.checkConnectivity();

      _updateConnection(results);
    } catch (_) {
      _handleError();
    }
  }

  void _updateConnection(List<ConnectivityResult> results) {
    if (_isDisposed) {
      return;
    }

    final hasConnection = results.any(
      (result) => result != ConnectivityResult.none,
    );

    final hasChanged =
        _hasConnection != hasConnection || _isChecking || _hasError;

    _hasConnection = hasConnection;
    _isChecking = false;
    _hasError = false;

    if (hasChanged) {
      notifyListeners();
    }
  }

  void _handleError() {
    if (_isDisposed) {
      return;
    }

    _isChecking = false;
    _hasError = true;

    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;

    unawaited(_subscription?.cancel());

    super.dispose();
  }
}
