import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Keeps legacy listener-based unit tests working while production widgets use
/// BlocBuilder and BlocProvider exclusively.
mixin ListenerCompatCubit on Cubit<int> {
  final Set<VoidCallback> _listeners = {};

  void addListener(VoidCallback listener) {
    _listeners.add(listener);
  }

  void removeListener(VoidCallback listener) {
    _listeners.remove(listener);
  }

  @override
  void emit(int state) {
    super.emit(state);
    for (final listener in _listeners.toList(growable: false)) {
      listener();
    }
  }

  @override
  Future<void> close() {
    _listeners.clear();
    return super.close();
  }
}
