import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the phone has a network, now and after each change.
final networkChangesProvider = Provider<Stream<bool>>((ref) {
  bool hasNetwork(List<ConnectivityResult> networks) =>
      networks.any((network) => network != ConnectivityResult.none);
  final connectivity = Connectivity();

  return (() async* {
    yield hasNetwork(await connectivity.checkConnectivity());
    yield* connectivity.onConnectivityChanged.map(hasNetwork);
  })();
});

/// Whether the phone has a network. That does not mean that the server can be
/// reached: only its answer tells. So this explains a problem and starts new
/// tries, but it never prevents one.
class NetworkStatus extends Notifier<bool> {
  @override
  bool build() {
    final changes = ref
        .watch(networkChangesProvider)
        .listen((hasNetwork) => state = hasNetwork, onError: (_) {});
    ref.onDispose(changes.cancel);
    return stateOrNull ?? true;
  }
}

final networkStatusProvider = NotifierProvider<NetworkStatus, bool>(
  NetworkStatus.new,
);
