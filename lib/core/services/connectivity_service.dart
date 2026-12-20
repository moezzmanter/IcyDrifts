import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  ConnectivityService({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  bool _hasActiveInterface(List<ConnectivityResult> results) {
    return results.any((r) => r != ConnectivityResult.none);
  }

  Future<bool> hasConnection() async {
    final results = await _connectivity.checkConnectivity();
    return _hasActiveInterface(results);
  }

  Stream<bool> get onStatusChange {
    return _connectivity.onConnectivityChanged
        .map(_hasActiveInterface)
        .distinct();
  }
}
