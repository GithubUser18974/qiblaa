import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qibla/services/qaza_service.dart';

final qazaServiceProvider = Provider<QazaService>((ref) {
  throw UnimplementedError('qazaServiceProvider must be overridden');
});

class QazaNotifier extends StateNotifier<Map<int, int>> {
  final QazaService _service;

  QazaNotifier(this._service) : super({}) {
    _loadData();
  }

  void _loadData() {
    state = _service.loadQazaData();
  }

  void increment(int prayerIndex) {
    final count = state[prayerIndex] ?? 0;
    _update(prayerIndex, count + 1);
  }

  void decrement(int prayerIndex) {
    final count = state[prayerIndex] ?? 0;
    if (count > 0) {
      _update(prayerIndex, count - 1);
    }
  }

  void setAmount(int prayerIndex, int amount) {
    if (amount >= 0) {
      _update(prayerIndex, amount);
    }
  }
  
  void setAll(int amount) {
    final newState = Map<int, int>.from(state);
    for (int i = 0; i < 6; i++) {
      newState[i] = amount;
    }
    state = newState;
    _service.saveQazaData(state);
  }

  void _update(int prayerIndex, int value) {
    final newState = Map<int, int>.from(state);
    newState[prayerIndex] = value;
    state = newState;
    _service.saveQazaData(state);
  }
}

final qazaProvider = StateNotifierProvider<QazaNotifier, Map<int, int>>((ref) {
  final service = ref.watch(qazaServiceProvider);
  return QazaNotifier(service);
});
