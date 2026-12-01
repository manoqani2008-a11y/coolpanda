import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mano/data/models.dart';
import 'package:mano/visuals/word_visual.dart';

void main() {
  test("Fotiha JSON to'g'ri o'qiladi", () {
    final raw = File('tools/curated/001.json').readAsStringSync();
    final s = Surah.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    expect(s.ayahs.length, 7);
    expect(s.ayahs[1].words.length, 4);
    for (final a in s.ayahs) {
      for (final w in a.words) {
        expect(visualTemplates, contains(w.visual), reason: '${a.n}:${w.position}');
        expect(w.meaning, isNotEmpty);
      }
    }
  });

  test("114 sura (yaratilgan bo'lsa) to'liq va to'g'ri o'qiladi", () {
    if (!File('assets/data/surahs/002.json').existsSync()) return;
    var ayahs = 0;
    for (var i = 1; i <= 114; i++) {
      final f = File('assets/data/surahs/${i.toString().padLeft(3, '0')}.json');
      final s = Surah.fromJson(jsonDecode(f.readAsStringSync()) as Map<String, dynamic>);
      expect(s.id, i);
      for (final a in s.ayahs) {
        expect(a.words, isNotEmpty, reason: '$i:${a.n}');
        expect(a.translation, isNotEmpty, reason: '$i:${a.n}');
        expect(RegExp('[\u0400-\u04FF]').hasMatch(a.translation), isFalse,
            reason: 'kirill harf qoldi: $i:${a.n}');
      }
      ayahs += s.ayahs.length;
    }
    expect(ayahs, 6236);
  });

  test('arabcha raqamlar', () {
    expect(arabicDigits(7), '٧');
    expect(arabicDigits(114), '١١٤');
  });
}
