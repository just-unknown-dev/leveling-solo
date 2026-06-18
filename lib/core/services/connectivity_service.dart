import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:just_signals/just_signals.dart';

/// Exposes a reactive online/offline signal used to gate cloud sync.
class ConnectivityService {
  ConnectivityService([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  final Signal<bool> isOnline = Signal<bool>(true);

  Future<void> init() async {
    final initial = await _connectivity.checkConnectivity();
    isOnline.value = _hasConnection(initial);
    _connectivity.onConnectivityChanged.listen((results) {
      isOnline.value = _hasConnection(results);
    });
  }

  bool _hasConnection(List<ConnectivityResult> results) =>
      results.isNotEmpty && results.any((r) => r != ConnectivityResult.none);
}
