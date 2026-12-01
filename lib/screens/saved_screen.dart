import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/repository.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'shell.dart';

/// "Saqlangan oyatlar".
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final st = AppScope.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final keys = st.bookmarks.toList()
      ..sort((a, b) {
        final x = a.split(':').map(int.parse).toList();
        final y = b.split(':').map(int.parse).toList();
        return x[0] != y[0] ? x[0] - y[0] : x[1] - y[1];
      });
    return SafeArea(
      child: ListView(
        padding: EdgeInsets.fromLTRB(wide ? 100 : 20, 20, 20, 32),
        children: [
          PageHeader(
            eyebrow: 'SAQLANGAN',
            title: 'Saqlangan oyatlar',
            subtitle: keys.isEmpty ? '' : '${keys.length} ta oyat',
          ),
          const SizedBox(height: 16),
          if (keys.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Column(
                children: [
                  Icon(Icons.bookmark_border, size: 48, color: p.dim),
                  const SizedBox(height: 10),
                  Text("Hali saqlangan oyat yo'q.\nO'qish ekranida xatchop belgisini bosing.",
                      textAlign: TextAlign.center, style: AppText.ui(15, color: p.dim)),
                ],
              ),
            ),
          for (final k in keys) _SavedTile(keyStr: k),
        ],
      ),
    );
  }
}

class _SavedTile extends StatelessWidget {
  final String keyStr;
  const _SavedTile({required this.keyStr});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final st = AppScope.of(context);
    final parts = keyStr.split(':').map(int.parse).toList();
    final sid = parts[0], an = parts[1];
    return FutureBuilder<Surah>(
      future: QuranRepository.instance.surah(sid),
      builder: (context, snap) {
        final s = snap.data;
        final a = (s != null && an <= s.ayahs.length) ? s.ayahs[an - 1] : null;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: p.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: p.line),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                st.setPosition(sid, an);
                Shell.go(context, 0);
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 8, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text(s == null ? '$sid:$an' : '${s.nameUz} $sid:$an',
                            style: AppText.ui(14, color: p.blue, weight: FontWeight.w600)),
                        const Spacer(),
                        IconButton(
                          tooltip: "O'chirish",
                          onPressed: () => st.toggleBookmark(sid, an),
                          icon: Icon(Icons.bookmark_remove_outlined, color: p.dim),
                        ),
                      ],
                    ),
                    if (a != null) ...[
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Text(a.arabic,
                            textAlign: TextAlign.right,
                            textDirection: TextDirection.rtl,
                            style: AppText.arabic(26, color: p.ink)),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Text(a.translation,
                            style: AppText.ui(15, color: p.dim).copyWith(height: 1.5)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
