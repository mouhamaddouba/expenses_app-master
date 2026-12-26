import 'package:connectivity_plus/connectivity_plus.dart';

abstract class NetworkInfo {
  Future<bool> isConnected();
}

class NetworkInfoImpl implements NetworkInfo {
  NetworkInfoImpl({Connectivity? connectivity}) : _connectivity = connectivity; // ignore: prefer_initializing_formals

  final Connectivity? _connectivity;

  @override
  Future<bool> isConnected() async {
    try {
      final results = await (_connectivity ?? Connectivity()).checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      // No plugin (tests, some desktops): let the request decide.
      return true;
    }
  }
}

/// The built-in demo backend needs no network.
class AlwaysOnline implements NetworkInfo {
  @override
  Future<bool> isConnected() async => true;
}
