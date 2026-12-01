# Ma'no — Qur'onni so'zma-so'z tushun

O'zbek tilidagi ilova: har bir oyatni so'zma-so'z ochadi. Har bir so'zning ma'nosi, o'qilishi, o'zagi va o'z animatsiyasi bor.

Hozirgi holat: **0.1.0** — Fotiha surasi (qoralama tarjima), 6 ta animatsiya shabloni.

## Kompyuterda ishga tushirish

1. Flutter o'rnating: https://docs.flutter.dev/get-started/install (Android Studio bilan birga).
2. Loyiha papkasida bir marta platforma fayllarini yarating:
   ```
   flutter create . --org uz.mano --project-name mano --platforms android,ios,web
   ```
   (Bu buyruq mavjud `lib/` fayllarini o'zgartirmaydi, faqat `android/`, `ios/`, `web/` papkalarini qo'shadi.)
3. ```
   flutter pub get
   flutter test
   flutter run
   ```
   Telefonni USB orqali ulang (Developer options → USB debugging) yoki emulyatorda ishga tushiring.

> Shriftlar hozircha Google Fonts orqali birinchi ochilishda yuklanadi. Release build uchun `android/app/src/main/AndroidManifest.xml` ga `<uses-permission android:name="android.permission.INTERNET"/>` qo'shing (keyinroq shriftlarni ilova ichiga joylab, bu kerak bo'lmay qoladi).

## Tuzilma

```
lib/
  main.dart                 ilova kirish nuqtasi
  theme.dart                ranglar, shriftlar
  data/models.dart          Surah, Ayah, Word modellari
  data/repository.dart      JSON'dan o'qish (internetsiz)
  screens/                  bosh sahifa, sura, oyat (so'zma-so'z)
  visuals/word_visual.dart  animatsiya shablonlari (CustomPainter)
  widgets/common.dart       umumiy vidjetlar
assets/data/                sura fayllari
docs/DATA.md                ma'lumot tuzilmasi, shablonlar, litsenziyalar
```

## Yo'l xaritasi

- [x] 0.1 — Fotiha, asosiy ekranlar, 6 ta shablon
- [ ] Ma'lumot quvuri: Tanzil + Quranic Corpus → 114 ta JSON fayl (skript `tools/` da)
- [ ] 30-pora (Amma) — so'zma-so'z qoralama + ulamo tekshiruvi
- [ ] Shriftlarni ilova ichiga joylash (internetsiz), qori ovozi
- [ ] Progress, kunlik eslatma, qidiruv
- [ ] Din ishlari bo'yicha qo'mita ekspertizasi
- [ ] Play Console: 12 tester × 14 kun yopiq test → chiqarish
