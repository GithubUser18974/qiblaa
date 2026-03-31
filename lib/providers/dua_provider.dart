import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qibla/models/dua_model.dart';

class DuaNotifier extends StateNotifier<AsyncValue<List<DuaCategory>>> {
  DuaNotifier() : super(const AsyncValue.loading()) {
    _loadDuas();
  }

  Future<void> _loadDuas() async {
    try {
      final String response = await rootBundle.loadString('assets/data/hisnul_muslim.json');
      final List<dynamic> data = json.decode(response);
      final List<DuaCategory> categories = data.map((json) => DuaCategory.fromJson(json)).toList();
      state = AsyncValue.data(categories);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  List<DuaCategory> search(String query) {
    if (state is AsyncData) {
      final data = state.value!;
      if (query.isEmpty) return data;
      
      final lowerQuery = query.toLowerCase();
      return data.where((category) {
        return category.category.toLowerCase().contains(lowerQuery) || 
               category.duas.any((dua) => 
                 dua.translation.toLowerCase().contains(lowerQuery) ||
                 dua.arabic.contains(query)
               );
      }).toList();
    }
    return [];
  }
}

final duaProvider = StateNotifierProvider<DuaNotifier, AsyncValue<List<DuaCategory>>>((ref) {
  return DuaNotifier();
});
