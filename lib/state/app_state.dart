import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Qori: ko'rsatiladigan nomi va everyayah.com dagi papkasi.
class Reciter {
  final String id;
  final String name;
  final String folder;
  const Reciter(this.id, this.name, this.folder);
}

const reciters = [
  Reciter('alafasy', 'Mishary al-Afasy', 'Alafasy_128kbps'),
  Reciter('husary', 'Mahmud Xalil al-Husariy', 'Husary_128kbps'),
  Reciter('minshawi', 'Muhammad al-Minshoviy', 'Minshawy_Murattal_128kbps'),
  Reciter('abdulbasit', 'Abdulbosit Abdussamad', 'Abdul_Basit_Murattal_192kbps'),
];

/// Foydalanuvchi sozlamalari, xatchoplar va oxirgi o'qilgan joy.
/// Hammasi qurilmada saqlanadi (internet va akkaunt kerak emas).
class AppState extends ChangeNotifier {
  SharedPreferences? _p;

  int surah = 1;
  int ayah = 1; // 1 dan boshlanadi
  double fontScale = 1.0;
  bool light = false;
  bool sfx = true;
  String reciterId = reciters.first.id;
  final Set<String> bookmarks = {}; // "sura:oyat"
  final Map<int, int> progress = {}; // sura -> eng uzoq o'qilgan oyat

  Reciter get reciter =>
      reciters.firstWhere((r) => r.id == reciterId, orElse: () => reciters.first);

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      _p = p;
      surah = p.getInt('surah') ?? 1;
      ayah = p.getInt('ayah') ?? 1;
      fontScale = p.getDouble('fontScale') ?? 1.0;
      light = p.getBool('light') ?? false;
      sfx = p.getBool('sfx') ?? true;
      reciterId = p.getString('reciter') ?? reciters.first.id;
      bookmarks
        ..clear()
        ..addAll(p.getStringList('bookmarks') ?? const []);
      for (final e in p.getStringList('progress') ?? const <String>[]) {
        final parts = e.split(':');
        if (parts.length == 2) progress[int.parse(parts[0])] = int.parse(parts[1]);
      }
    } catch (_) {
      // Saqlash imkoni bo'lmasa ham ilova ishlayveradi.
    }
    notifyListeners();
  }

  void setPosition(int s, int a) {
    if (s == surah && a == ayah) return;
    surah = s;
    ayah = a;
    if ((progress[s] ?? 0) < a) progress[s] = a;
    _p?.setInt('surah', s);
    _p?.setInt('ayah', a);
    _p?.setStringList('progress', [for (final e in progress.entries) '${e.key}:${e.value}']);
    notifyListeners();
  }

  void setFontScale(double v) {
    fontScale = v;
    _p?.setDouble('fontScale', v);
    notifyListeners();
  }

  void setLight(bool v) {
    light = v;
    _p?.setBool('light', v);
    notifyListeners();
  }

  void setSfx(bool v) {
    sfx = v;
    _p?.setBool('sfx', v);
    notifyListeners();
  }

  void setReciter(String id) {
    reciterId = id;
    _p?.setString('reciter', id);
    notifyListeners();
  }

  bool isSaved(int s, int a) => bookmarks.contains('$s:$a');

  void toggleBookmark(int s, int a) {
    final k = '$s:$a';
    bookmarks.contains(k) ? bookmarks.remove(k) : bookmarks.add(k);
    _p?.setStringList('bookmarks', bookmarks.toList());
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Qayta qurilishga obuna bo'lmasdan o'qish (tugma bosilganda).
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
