class DuaCategory {
  final int id;
  final String category;
  final List<DuaItem> duas;

  DuaCategory({
    required this.id,
    required this.category,
    required this.duas,
  });

  factory DuaCategory.fromJson(Map<String, dynamic> json) {
    var list = json['duas'] as List;
    List<DuaItem> duasList = list.map((i) => DuaItem.fromJson(i)).toList();
    return DuaCategory(
      id: json['id'],
      category: json['category'],
      duas: duasList,
    );
  }
}

class DuaItem {
  final int id;
  final String arabic;
  final String transliteration;
  final String translation;
  final String reference;

  DuaItem({
    required this.id,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    required this.reference,
  });

  factory DuaItem.fromJson(Map<String, dynamic> json) {
    return DuaItem(
      id: json['id'],
      arabic: json['arabic'],
      transliteration: json['transliteration'],
      translation: json['translation'],
      reference: json['reference'],
    );
  }
}
