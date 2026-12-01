import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mano/data/models.dart';
import 'package:mano/visuals/word_visual.dart';

void main() {
  test("Fotiha JSON to'g'ri o'qiladi", () {
    final raw = File('assets/data/surahs/001.json').readAsStringSync();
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

  test('arabcha raqamlar', () {
    expect(arabicDigits(7), '٧');
    expect(arabicDigits(114), '١١٤');
  });
}
