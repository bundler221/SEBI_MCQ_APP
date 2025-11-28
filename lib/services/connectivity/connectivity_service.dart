import 'package:connectivity_plus/connectivity_plus.dart';
import '../../core/network/network_info.dart';

class ConnectivityService implements NetworkInfo {
  final Connectivity _connectivity;
  
  ConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();
  
  @override
  Future<bool> get isConnected async {
    final result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }
  
  @override
  Stream<ConnectivityResult> get connectivityStream {
    return _connectivity.onConnectivityChanged;
  }
}
