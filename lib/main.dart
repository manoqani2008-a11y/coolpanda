import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/shell.dart';
import 'state/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _loadQuranFont();
  final state = AppState();
  await state.load();
  runApp(ManoApp(state: state));
}

/// tools/build_data.py yuklab qo'ygan Amiri Quran shriftini ulaydi (bo'lsa).
Future<void> _loadQuranFont() async {
  try {
    final data = rootBundle.load('assets/fonts/AmiriQuran-Regular.ttf');
    final loader = FontLoader('AmiriQuran')..addFont(data);
    await loader.load();
    quranFontFamily = 'AmiriQuran';
  } catch (_) {
    quranFontFamily = null; // Google Fonts Amiri ishlatiladi
  }
}

class ManoApp extends StatelessWidget {
  final AppState state;
  const ManoApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) => AppScope(
        state: state,
        child: Builder(
          builder: (context) {
            final p = Pal.of(context);
            return MaterialApp(
              title: "Ma'no",
              debugShowCheckedModeBanner: false,
              theme: buildTheme(p),
              home: const Shell(),
            );
          },
        ),
      );
}
