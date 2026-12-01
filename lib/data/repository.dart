import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'models.dart';

/// Suralar ilova ichidagi JSON fayllardan o'qiladi (internetsiz ishlaydi).
/// Keyinchalik yangilanishlarni serverdan yuklash shu klass orqali qo'shiladi.
class QuranRepository {
  QuranRepository._();
  static final QuranRepository instance = QuranRepository._();

  List<SurahInfo>? _index;
  final Map<int, Surah> _cache = {};

  Future<List<SurahInfo>> index() async {
    if (_index != null) return _index!;
    final raw = await rootBundle.loadString('assets/data/index.json');
    final j = jsonDecode(raw) as Map<String, dynamic>;
    _index = (j['surahs'] as List<dynamic>)
        .map((s) => SurahInfo.fromJson(s as Map<String, dynamic>))
        .toList();
    return _index!;
  }

  Future<Surah> surah(int id) async {
    final cached = _cache[id];
    if (cached != null) return cached;
    final file = id.toString().padLeft(3, '0');
    final raw = await rootBundle.loadString('assets/data/surahs/$file.json');
    final s = Surah.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    _cache[id] = s;
    return s;
  }
}
