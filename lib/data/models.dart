/// Ma'lumot modellari. JSON tuzilmasi docs/DATA.md da tasvirlangan.
library;

class SurahInfo {
  final int id;
  final String nameUz;
  final String nameAr;
  final String meaningUz;
  final int ayahCount;
  final bool available;

  const SurahInfo({
    required this.id,
    required this.nameUz,
    required this.nameAr,
    required this.meaningUz,
    required this.ayahCount,
    required this.available,
  });

  factory SurahInfo.fromJson(Map<String, dynamic> j) => SurahInfo(
        id: j['id'] as int,
        nameUz: j['nameUz'] as String,
        nameAr: j['nameAr'] as String,
        meaningUz: j['meaningUz'] as String? ?? '',
        ayahCount: j['ayahCount'] as int,
        available: j['available'] as bool? ?? false,
      );
}

class Word {
  final int position;
  final String ar;
  final String translit;
  final String meaning;
  final String? root;
  final String note;
  final String visual;
  final List<String> keys;

  const Word({
    required this.position,
    required this.ar,
    required this.translit,
    required this.meaning,
    required this.root,
    required this.note,
    required this.visual,
    required this.keys,
  });

  factory Word.fromJson(Map<String, dynamic> j) => Word(
        position: j['position'] as int,
        ar: j['ar'] as String,
        translit: j['translit'] as String? ?? '',
        meaning: j['meaning'] as String,
        root: j['root'] as String?,
        note: j['note'] as String? ?? '',
        visual: j['visual'] as String? ?? 'waves',
        keys: (j['keys'] as List<dynamic>? ?? const []).cast<String>(),
      );
}

class Ayah {
  final int n;
  final String translation;
  final bool reviewed;
  final List<Word> words;

  const Ayah({
    required this.n,
    required this.translation,
    required this.reviewed,
    required this.words,
  });

  factory Ayah.fromJson(Map<String, dynamic> j) => Ayah(
        n: j['n'] as int,
        translation: j['translation'] as String,
        reviewed: j['reviewed'] as bool? ?? false,
        words: (j['words'] as List<dynamic>)
            .map((w) => Word.fromJson(w as Map<String, dynamic>))
            .toList(),
      );
}

class Surah {
  final int id;
  final String nameUz;
  final String nameAr;
  final String meaningUz;
  final String revelation;
  final String translationSource;
  final List<Ayah> ayahs;

  const Surah({
    required this.id,
    required this.nameUz,
    required this.nameAr,
    required this.meaningUz,
    required this.revelation,
    required this.translationSource,
    required this.ayahs,
  });

  factory Surah.fromJson(Map<String, dynamic> j) => Surah(
        id: j['id'] as int,
        nameUz: j['nameUz'] as String,
        nameAr: j['nameAr'] as String,
        meaningUz: j['meaningUz'] as String? ?? '',
        revelation: j['revelation'] as String? ?? '',
        translationSource: j['translationSource'] as String? ?? 'draft',
        ayahs: (j['ayahs'] as List<dynamic>)
            .map((a) => Ayah.fromJson(a as Map<String, dynamic>))
            .toList(),
      );

  bool get isDraft => translationSource == 'draft';
}

/// 12 -> "١٢"
String arabicDigits(int n) {
  const d = '٠١٢٣٤٥٦٧٨٩';
  return n.toString().split('').map((c) => d[int.parse(c)]).join();
}
