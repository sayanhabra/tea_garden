abstract class NetworkInfo {
  Future<bool> get isConnected;
}

class DefaultNetworkInfo implements NetworkInfo {
  const DefaultNetworkInfo();

  @override
  Future<bool> get isConnected async => true;
}
