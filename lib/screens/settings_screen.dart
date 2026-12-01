import 'package:flutter/material.dart';

import '../audio/audio.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// "Sozlamalar": matn o'lchami, rejim, ovozlar, qori.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final st = AppScope.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 720;

    Widget card(Widget child) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.line),
          ),
          child: child,
        );

    Widget toggle(String title, String sub, bool v, ValueChanged<bool> f) => card(
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.ui(16, color: p.ink, weight: FontWeight.w600)),
                    Text(sub, style: AppText.ui(13, color: p.dim)),
                  ],
                ),
              ),
              Switch(value: v, onChanged: f),
            ],
          ),
        );

    return SafeArea(
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: wide ? 640 : double.infinity),
          child: ListView(
            padding: EdgeInsets.fromLTRB(wide ? 100 : 20, 20, 20, 32),
            children: [
              const PageHeader(
                eyebrow: 'SOZLAMALAR',
                title: "O'zingizga moslang",
                subtitle: "Matn o'lchami, rejim va qiroat.",
              ),
              const SizedBox(height: 18),
              card(Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text("Matn o'lchami",
                          style: AppText.ui(16, color: p.ink, weight: FontWeight.w600)),
                      const Spacer(),
                      Text('${(st.fontScale * 100).round()}%',
                          style: AppText.ui(14, color: p.dim)),
                    ],
                  ),
                  Slider(
                    value: st.fontScale,
                    min: .7,
                    max: 1.8,
                    divisions: 11,
                    onChanged: st.setFontScale,
                  ),
                  Text('ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَٰلَمِينَ',
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: AppText.arabic(30 * st.fontScale, color: p.ink)),
                ],
              )),
              toggle('Kunduzgi rejim', "Oqish fon va to'q matn", st.light, st.setLight),
              toggle("Ovoz effektlari", "Yumshoq, musiqasiz tovushlar", st.sfx, (v) {
                st.setSfx(v);
                if (v) AudioService.instance.sfx(Sfx.open, enabled: true);
              }),
              card(Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Qori', style: AppText.ui(16, color: p.ink, weight: FontWeight.w600)),
                  Text('Tinglash uchun ovoz', style: AppText.ui(13, color: p.dim)),
                  const SizedBox(height: 8),
                  for (final r in reciters)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      title: Text(r.name, style: AppText.ui(15, color: p.ink)),
                      trailing: r.id == st.reciterId ? Icon(Icons.check, color: p.blue) : null,
                      selected: r.id == st.reciterId,
                      onTap: () => st.setReciter(r.id),
                    ),
                ],
              )),
              const SourceNote(
                "Arabcha matn va tarjima: Muhammad Sodiq Muhammad Yusuf, QuranEnc.com "
                "(lotin yozuviga o'girilgan). Qiroat: everyayah.com. So'z ma'nolari — "
                "Ma'no loyihasi lug'ati, ulamo tekshiruvidan o'tkaziladi.",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
