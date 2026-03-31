import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qibla/services/storage_service.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError('StorageService must be overridden');
});

// A simple structure to represent the currently selected Dhikr
class Dhikr {
  final String id;
  final String arabic;
  final String translation;

  const Dhikr({
    required this.id,
    required this.arabic,
    required this.translation,
  });
}

const kAvailableDhikr = [
  Dhikr(
    id: 'subhanallah',
    arabic: 'سُبْحَانَ ٱللَّٰهِ',
    translation: 'Glory be to Allah',
  ),
  Dhikr(
    id: 'alhamdulillah',
    arabic: 'ٱلْحَمْدُ لِلَّٰهِ',
    translation: 'Praise be to Allah',
  ),
  Dhikr(
    id: 'allahu_akbar',
    arabic: 'ٱللَّٰهُ أَكْبَرُ',
    translation: 'Allah is the Greatest',
  ),
  Dhikr(
    id: 'la_ilaha_illallah',
    arabic: 'لَا إِلَٰهَ إِلَّا ٱللَّٰهُ',
    translation: 'There is no deity but Allah',
  ),
  Dhikr(
    id: 'astaghfirullah',
    arabic: 'أَسْتَغْفِرُ ٱللَّٰهَ',
    translation: 'I seek forgiveness from Allah',
  ),
  Dhikr(id: 'custom', arabic: '...', translation: 'Custom Goal'),
];

class TasbeehState {
  final int count;
  final int goal;
  final String dhikrId;

  const TasbeehState({
    this.count = 0,
    this.goal = 33,
    this.dhikrId = 'subhanallah',
  });

  TasbeehState copyWith({int? count, int? goal, String? dhikrId}) {
    return TasbeehState(
      count: count ?? this.count,
      goal: goal ?? this.goal,
      dhikrId: dhikrId ?? this.dhikrId,
    );
  }

  Dhikr get currentDhikr {
    return kAvailableDhikr.firstWhere(
      (d) => d.id == dhikrId,
      orElse: () => kAvailableDhikr.first,
    );
  }
}

class TasbeehNotifier extends StateNotifier<TasbeehState> {
  final StorageService _storage;

  TasbeehNotifier(this._storage) : super(const TasbeehState()) {
    _loadState();
  }

  void _loadState() {
    state = TasbeehState(
      count: _storage.tasbeehCount,
      goal: _storage.tasbeehGoal,
      dhikrId: _storage.tasbeehDhikrId,
    );
  }

  void increment() {
    final nextCount = state.count + 1;
    _storage.setTasbeehCount(nextCount);
    state = state.copyWith(count: nextCount);
  }

  void decrement() {
    if (state.count > 0) {
      final nextCount = state.count - 1;
      _storage.setTasbeehCount(nextCount);
      state = state.copyWith(count: nextCount);
    }
  }

  void resetCount() {
    _storage.setTasbeehCount(0);
    state = state.copyWith(count: 0);
  }

  void setGoal(int targetGoal) {
    _storage.setTasbeehGoal(targetGoal);
    state = state.copyWith(goal: targetGoal);
  }

  void setDhikr(String id) {
    _storage.setTasbeehDhikrId(id);
    state = state.copyWith(dhikrId: id);
    // Optionally reset count when dhikr changes
    // resetCount();
  }
}

final tasbeehProvider = StateNotifierProvider<TasbeehNotifier, TasbeehState>((
  ref,
) {
  final storage = ref.watch(storageServiceProvider);
  return TasbeehNotifier(storage);
});
