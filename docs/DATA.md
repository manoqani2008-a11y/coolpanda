# Ma'lumot tuzilmasi

Har bir sura — `assets/data/surahs/NNN.json` (masalan `001.json`).
Suralar ro'yxati — `assets/data/index.json`.

## Sura fayli

```json
{
  "id": 1,
  "nameUz": "Al-Fotiha",
  "nameAr": "الفاتحة",
  "meaningUz": "Ochuvchi",
  "revelation": "makkiy",
  "translationSource": "draft",
  "ayahs": [
    {
      "n": 2,
      "translation": "Barcha hamd olamlarning Robbi — Alloh uchundir.",
      "reviewed": false,
      "words": [
        {
          "position": 1,
          "ar": "ٱلْحَمْدُ",
          "translit": "al-hamdu",
          "meaning": "Barcha hamd",
          "root": "ح م د",
          "note": "Muhabbat va minnatdorlik bilan aytiladigan maqtov.",
          "visual": "waves",
          "keys": ["MUHABBAT", "SHUKR"]
        }
      ]
    }
  ]
}
```

| Maydon | Ma'nosi |
|---|---|
| `translationSource` | `draft` — o'zimiz yozgan qoralama; tasdiqlangan tarjima ulanganda uning kaliti (masalan `uzbek_sadiq`) |
| `reviewed` | Oyatni ulamo tekshirganmi. Chiqarishdan oldin hammasi `true` bo'lishi shart |
| `root` | O'zak harflari bo'sh joy bilan; o'zagi yo'q so'zlar (olmosh, yuklama) uchun `null` |
| `visual` | Animatsiya shabloni (pastdagi ro'yxatdan) |
| `keys` | Manzarada yonadigan ikkita kalit tushuncha (ixtiyoriy) |

## Animatsiya shablonlari

Har bir so'zga alohida animatsiya chizilmaydi. O'zak shablonga bog'lanadi.

| Shablon | Qachon ishlatiladi |
|---|---|
| `waves` | rahmat, hamd, his-tuyg'u, keng qamrovli tushunchalar |
| `burst` | Alloh ismlari, nur, ne'mat, ta'kid |
| `rings` | tarbiya, o'sish, ibodat, takrorlanuvchi narsa |
| `orbits` | olamlar, vaqt, kunlar, osmon |
| `path` | yo'l, hidoyat, to'g'rilik |
| `scatter` | adashish, inkor, g'azab |

Rejadagi shablonlar (25–30 tagacha): suv, olov, yer, tog', o'simlik, kitob/qalam, inson, yurak, eshik, tarozi, bulut/yomg'ir, yulduz, tun/kun.

## Manbalar va litsenziyalar

- **Arabcha matn:** Tanzil (tanzil.net) — matn o'zgartirilmaydi, manba ko'rsatiladi.
- **So'zlar bo'linishi va o'zaklar:** Quranic Arabic Corpus (corpus.quran.com) — litsenziya shartlarini tekshirish kerak.
- **Oyat tarjimasi:** Muhammad Sodiq Muhammad Yusuf, QuranEnc.com (`uzbek_sadiq`) — o'zgartirmaslik, manbani ko'rsatish, tarjima yonida reklama bermaslik.
- **So'zma-so'z o'zbekcha ma'nolar:** loyihaning o'z mahsuloti. Qoralama → ulamo tekshiruvi → `reviewed: true`.
