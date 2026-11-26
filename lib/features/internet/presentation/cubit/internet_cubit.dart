import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class InternetState {
  const InternetState();
}

class InternetInitialState extends InternetState {
  const InternetInitialState();
}

class InternetOnState extends InternetState {
  const InternetOnState();
}

class InternetOffState extends InternetState {
  const InternetOffState();
}

/// Watches the device connection: [InternetOffState] when there is no
/// wifi / mobile / ethernet network, [InternetOnState] otherwise.
class InternetCubit extends Cubit<InternetState> {
  InternetCubit() : super(const InternetInitialState()) {
    _connectivity.checkConnectivity().then(_emitConnectionState);
    _subscription = _connectivity.onConnectivityChanged.listen(
      _emitConnectionState,
    );
  }

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  void _emitConnectionState(List<ConnectivityResult> result) {
    if (isClosed) return;
    final online =
        result.contains(ConnectivityResult.mobile) ||
        result.contains(ConnectivityResult.wifi) ||
        result.contains(ConnectivityResult.ethernet);
    emit(online ? const InternetOnState() : const InternetOffState());
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
