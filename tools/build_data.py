#!/usr/bin/env python3
"""Ma'no ma'lumot quvuri.

Internetdan haqiqiy manbalarni yuklab, assets/data ichiga 114 ta sura faylini yaratadi:
  - Arabcha Usmoniy matn va o'zbekcha tarjima: QuranEnc, "uzbek_sadiq"
    (Muhammad Sodiq Muhammad Yusuf). Manba kirill yozuvida — bu skript uni
    lotin yozuviga harfma-harf o'giradi (ma'nosi o'zgarmaydi).
  - Sura nomlari (arabcha), oyatlar soni, nozil bo'lgan joy: api.alquran.cloud
  - Qur'on shrifti: Amiri Quran (SIL Open Font License)

Ishlatish (loyiha ildizidan):  python3 tools/build_data.py
Faqat Python standart kutubxonasi kerak.
"""
from __future__ import annotations

import json
import re
import sys
import time
import urllib.request
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "data"
SURAH_DIR = OUT / "surahs"
CURATED = ROOT / "tools" / "curated"
FONT = ROOT / "assets" / "fonts" / "AmiriQuran-Regular.ttf"

TRANSLATION_KEY = "uzbek_sadiq"
QURANENC = "https://quranenc.com/api/v1/translation/sura/{key}/{n}"
META = "https://api.alquran.cloud/v1/surah"
FONT_URL = "https://github.com/google/fonts/raw/main/ofl/amiriquran/AmiriQuran-Regular.ttf"

NAMES_UZ = [
    "Al-Fotiha", "Al-Baqara", "Oli Imron", "An-Niso", "Al-Moida", "Al-An'om", "Al-A'rof",
    "Al-Anfol", "At-Tavba", "Yunus", "Hud", "Yusuf", "Ar-Ra'd", "Ibrohim", "Al-Hijr",
    "An-Nahl", "Al-Isro", "Al-Kahf", "Maryam", "Toho", "Al-Anbiyo", "Al-Haj",
    "Al-Mo'minun", "An-Nur", "Al-Furqon", "Ash-Shuaro", "An-Naml", "Al-Qosos",
    "Al-Ankabut", "Ar-Rum", "Luqmon", "As-Sajda", "Al-Ahzob", "Saba'", "Fotir",
    "Yosin", "As-Soffot", "Sod", "Az-Zumar", "G'ofir", "Fussilat", "Ash-Shuro",
    "Az-Zuxruf", "Ad-Duxon", "Al-Josiya", "Al-Ahqof", "Muhammad", "Al-Fath",
    "Al-Hujurot", "Qof", "Az-Zoriyot", "At-Tur", "An-Najm", "Al-Qamar", "Ar-Rahmon",
    "Al-Voqi'a", "Al-Hadid", "Al-Mujodala", "Al-Hashr", "Al-Mumtahana", "As-Soff",
    "Al-Jumu'a", "Al-Munofiqun", "At-Tag'obun", "At-Taloq", "At-Tahrim", "Al-Mulk",
    "Al-Qalam", "Al-Hoqqa", "Al-Ma'orij", "Nuh", "Al-Jin", "Al-Muzzammil",
    "Al-Muddassir", "Al-Qiyoma", "Al-Inson", "Al-Mursalot", "An-Naba'", "An-Nozi'ot",
    "Abasa", "At-Takvir", "Al-Infitor", "Al-Mutoffifin", "Al-Inshiqoq", "Al-Buruj",
    "At-Toriq", "Al-A'lo", "Al-G'oshiya", "Al-Fajr", "Al-Balad", "Ash-Shams",
    "Al-Layl", "Az-Zuho", "Ash-Sharh", "At-Tin", "Al-Alaq", "Al-Qadr", "Al-Bayyina",
    "Az-Zalzala", "Al-Odiyot", "Al-Qori'a", "At-Takosur", "Al-Asr", "Al-Humaza",
    "Al-Fil", "Quraysh", "Al-Mo'un", "Al-Kavsar", "Al-Kofirun", "An-Nasr", "Al-Masad",
    "Al-Ixlos", "Al-Falaq", "An-Nos",
]
assert len(NAMES_UZ) == 114, len(NAMES_UZ)

# ---------------------------------------------------------------- kirill -> lotin
_VOWELS = set("аеёиоуўэюяыАЕЁИОУЎЭЮЯЫ")
_MAP = {
    "а": "a", "б": "b", "в": "v", "г": "g", "д": "d", "ё": "yo", "ж": "j", "з": "z",
    "и": "i", "й": "y", "к": "k", "л": "l", "м": "m", "н": "n", "о": "o", "п": "p",
    "р": "r", "с": "s", "т": "t", "у": "u", "ф": "f", "х": "x", "ц": "s", "ч": "ch",
    "ш": "sh", "щ": "sh", "ъ": "ʼ", "ы": "i", "ь": "", "э": "e", "ю": "yu", "я": "ya",
    "ў": "oʻ", "қ": "q", "ғ": "gʻ", "ҳ": "h",
}


def cyr2lat(text: str) -> str:
    out = []
    for i, ch in enumerate(text):
        low = ch.lower()
        if low == "е":
            prev = text[i - 1] if i else " "
            lat = "ye" if (not prev.isalpha() or prev in _VOWELS or prev in "ъЪьЬ") else "e"
        elif low == "ц":
            prev = text[i - 1] if i else " "
            lat = "ts" if (prev in _VOWELS) else "s"
        elif low in _MAP:
            lat = _MAP[low]
        else:
            out.append(ch)
            continue
        if ch != low and lat:  # bosh harf
            nxt = text[i + 1] if i + 1 < len(text) else " "
            lat = lat.upper() if (nxt.isupper()) else lat[0].upper() + lat[1:]
        out.append(lat)
    return "".join(out)


# ---------------------------------------------------------------- arabcha normallash
_STRIP = re.compile("[ؐ-ًؚ-ٰٟۖ-ۭـ]")


def norm(word: str) -> str:
    w = _STRIP.sub("", word)
    for a in "ٱأإآ":
        w = w.replace(a, "ا")
    return w.strip()


# Eng ko'p uchraydigan so'zlar lug'ati (qoralama — ulamo tekshiruvidan o'tishi kerak).
# Kalit: normallashgan yozuv. Qiymat: (ma'no, animatsiya shabloni)
GLOSSARY = {
    "الله": ("Alloh", "burst"), "لله": ("Alloh uchun", "burst"), "بالله": ("Allohga", "burst"),
    "والله": ("va Alloh", "burst"), "اللهم": ("Allohim", "burst"),
    "من": ("-dan / kim", "rings"), "في": ("ichida, -da", "rings"), "على": ("ustida, -ga", "rings"),
    "الى": ("-ga, tomon", "path"), "عن": ("-dan, haqida", "rings"), "ما": ("narsa / emas", "rings"),
    "لا": ("yo'q, emas", "scatter"), "لم": ("-madi", "scatter"), "لن": ("hech qachon -mas", "scatter"),
    "ان": ("albatta / agar", "burst"), "انا": ("Biz / men", "burst"), "انه": ("albatta U", "burst"),
    "الذين": ("ular, kimlar", "orbits"), "الذي": ("u, shunday zot", "orbits"),
    "هو": ("U", "burst"), "هم": ("ular", "orbits"), "انتم": ("sizlar", "orbits"),
    "قال": ("dedi", "waves"), "قالوا": ("dedilar", "waves"), "قل": ("ayt", "waves"),
    "يقول": ("aytadi", "waves"), "يقولون": ("aytadilar", "waves"),
    "كان": ("edi", "orbits"), "كانوا": ("edilar", "orbits"), "يكون": ("bo'ladi", "orbits"),
    "رب": ("Robb", "rings"), "ربك": ("Robbing", "rings"), "ربكم": ("Robbingiz", "rings"),
    "ربهم": ("Robbilari", "rings"), "ربنا": ("Robbimiz", "rings"), "ربي": ("Robbim", "rings"),
    "يا": ("ey", "waves"), "يايها": ("ey", "waves"),
    "يوم": ("kun", "orbits"), "اليوم": ("bugun / o'sha kun", "orbits"), "يومئذ": ("o'sha kuni", "orbits"),
    "الارض": ("yer", "orbits"), "السموت": ("osmonlar", "orbits"), "السماء": ("osmon", "orbits"),
    "والارض": ("va yer", "orbits"),
    "الناس": ("odamlar", "orbits"), "شيء": ("narsa", "rings"), "كل": ("har bir, barcha", "rings"),
    "عليم": ("biluvchi", "burst"), "حكيم": ("hikmatli", "burst"), "غفور": ("mag'firatli", "waves"),
    "رحيم": ("rahmli", "waves"), "قدير": ("qodir", "burst"), "سميع": ("eshituvchi", "waves"),
    "بصير": ("ko'ruvchi", "burst"), "عزيز": ("qudratli", "burst"), "الرحمن": ("Rahmon", "waves"),
    "الرحيم": ("Rahim", "waves"), "الحمد": ("hamd, maqtov", "waves"),
    "عذاب": ("azob", "scatter"), "اليم": ("alamli", "scatter"), "عظيم": ("ulug'", "burst"),
    "النار": ("do'zax, olov", "scatter"), "الجنة": ("jannat", "waves"), "جنت": ("jannatlar", "waves"),
    "الكتب": ("Kitob", "rings"), "الكتاب": ("Kitob", "rings"), "ايت": ("oyatlar", "rings"),
    "ءايت": ("oyatlar", "rings"), "ءايتنا": ("oyatlarimiz", "rings"), "بايتنا": ("oyatlarimizni", "rings"),
    "ءامنوا": ("iymon keltirdilar", "path"), "امنوا": ("iymon keltirdilar", "path"),
    "كفروا": ("kufr keltirdilar", "scatter"), "المؤمنين": ("mo'minlar", "path"),
    "الكفرين": ("kofirlar", "scatter"), "الصلحت": ("solih amallar", "path"),
    "عملوا": ("qildilar", "path"), "الصلوة": ("namoz", "rings"), "الزكوة": ("zakot", "rings"),
    "الحق": ("haq", "path"), "بالحق": ("haq bilan", "path"), "الهدى": ("hidoyat", "path"),
    "هدى": ("hidoyat", "path"), "سبيل": ("yo'l", "path"), "الصرط": ("yo'l", "path"),
    "رسول": ("payg'ambar", "path"), "الرسول": ("Payg'ambar", "path"), "رسله": ("payg'ambarlari", "path"),
    "قوم": ("qavm", "orbits"), "قومه": ("qavmi", "orbits"), "موسى": ("Muso", "path"),
    "ابرهيم": ("Ibrohim", "path"), "عيسى": ("Iso", "path"), "نوح": ("Nuh", "path"),
    "اذا": ("qachonki", "orbits"), "اذ": ("o'shanda", "orbits"), "ثم": ("so'ngra", "path"),
    "او": ("yoki", "rings"), "و": ("va", "rings"), "ف": ("bas", "rings"),
    "بما": ("sababli, bilan", "rings"), "مما": ("narsadan", "rings"), "فيها": ("unda", "rings"),
    "فيه": ("unda", "rings"), "منهم": ("ulardan", "orbits"), "عليهم": ("ularga", "rings"),
    "لهم": ("ular uchun", "orbits"), "له": ("unga", "rings"), "لكم": ("sizlar uchun", "orbits"),
    "عليكم": ("sizlarga", "rings"), "منكم": ("sizlardan", "orbits"), "اليه": ("Unga", "path"),
    "به": ("u bilan", "rings"), "بعد": ("keyin", "path"), "قبل": ("oldin", "path"),
    "ذلك": ("ana o'sha", "orbits"), "هذا": ("bu", "orbits"), "تلك": ("ana o'sha", "orbits"),
    "الا": ("faqat, magar", "burst"), "اله": ("iloh", "burst"), "دون": ("o'zga", "scatter"),
    "حتى": ("toki", "path"), "لعلكم": ("shoyadki", "waves"), "يعلمون": ("biladilar", "burst"),
    "تعلمون": ("bilasizlar", "burst"), "يعلم": ("biladi", "burst"), "علم": ("ilm", "burst"),
    "الدنيا": ("dunyo", "orbits"), "الاخرة": ("oxirat", "orbits"), "بالاخرة": ("oxiratga", "orbits"),
    "اجر": ("ajr, mukofot", "waves"), "خير": ("yaxshi", "waves"), "نفس": ("jon, nafs", "rings"),
    "انفسهم": ("o'zlari", "rings"), "قلوبهم": ("qalblari", "waves"), "الليل": ("kecha", "orbits"),
    "النهار": ("kunduz", "orbits"), "الشيطن": ("shayton", "scatter"), "الظلمين": ("zolimlar", "scatter"),
    "المتقين": ("taqvodorlar", "path"), "اتقوا": ("taqvo qiling", "path"), "يؤمنون": ("iymon keltiradilar", "path"),
}

# Lug'atda yo'q so'zlar uchun faqat neytral shablonlar (ma'noga zid manzara chiqmasin).
NEUTRAL = ["waves", "rings", "orbits"]


def word_entry(pos: int, ar: str) -> dict:
    n = norm(ar)
    hit = GLOSSARY.get(n)
    if hit is None and len(n) > 2 and n[0] in "وف":
        base = GLOSSARY.get(n[1:])
        if base:
            hit = ("va " + base[0], base[1])
    e = {"position": pos, "ar": ar}
    if hit:
        e["meaning"], e["visual"] = hit
    else:
        e["visual"] = NEUTRAL[zlib.crc32(n.encode()) % len(NEUTRAL)]
    return e


def tokens(arabic: str) -> list[str]:
    out: list[str] = []
    for t in arabic.split():
        if norm(t) == "" and out:
            out[-1] += " " + t  # vaqf belgisi — oldingi so'zga qo'shiladi
        else:
            out.append(t)
    return out


_FOOTREF = re.compile(r"\s*\[\d+\]")


def get(url: str) -> bytes:
    for attempt in range(4):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "mano-build/1.0"})
            with urllib.request.urlopen(req, timeout=60) as r:
                return r.read()
        except Exception as e:  # noqa: BLE001
            if attempt == 3:
                raise
            print(f"  qayta urinish ({e})", file=sys.stderr)
            time.sleep(2 * (attempt + 1))
    raise RuntimeError("unreachable")


def main() -> None:
    SURAH_DIR.mkdir(parents=True, exist_ok=True)
    meta = json.loads(get(META))["data"]
    index = []
    total_words = matched = 0
    for m in meta:
        n = m["number"]
        rows = json.loads(get(QURANENC.format(key=TRANSLATION_KEY, n=n)))["result"]
        curated = {}
        cfile = CURATED / f"{n:03d}.json"
        if cfile.exists():
            curated = {a["n"]: a["words"] for a in json.loads(cfile.read_text("utf-8"))["ayahs"]}
        ayahs = []
        for r in rows:
            a = int(r["aya"])
            tr = cyr2lat(_FOOTREF.sub("", r["translation"]).strip())
            foot = r.get("footnotes") or ""
            foot = cyr2lat(re.sub(r"^\s*\[\d+\]\s*", "", foot).strip()) if foot.strip() else ""
            if a in curated:
                words = curated[a]
                matched += len(words)
            else:
                words = [word_entry(i + 1, t) for i, t in enumerate(tokens(r["arabic_text"]))]
                matched += sum(1 for w in words if "meaning" in w)
            total_words += len(words)
            item = {"n": a, "translation": tr, "reviewed": False, "words": words}
            if foot:
                item["footnote"] = foot
            ayahs.append(item)
        rev = "makkiy" if m["revelationType"].lower().startswith("mecca") else "madaniy"
        name_ar = re.sub(r"^سُورَةُ\s*", "", m["name"]).strip()
        surah = {
            "id": n, "nameUz": NAMES_UZ[n - 1], "nameAr": name_ar, "meaningUz": "",
            "revelation": rev, "translationSource": TRANSLATION_KEY, "ayahs": ayahs,
        }
        (SURAH_DIR / f"{n:03d}.json").write_text(
            json.dumps(surah, ensure_ascii=False, separators=(",", ":")), "utf-8")
        index.append({"id": n, "nameUz": NAMES_UZ[n - 1], "nameAr": name_ar, "meaningUz": "",
                      "ayahCount": len(ayahs), "revelation": rev, "available": True})
        print(f"{n:3d} {NAMES_UZ[n - 1]:<16} {len(ayahs):3d} oyat")
    (OUT / "index.json").write_text(
        json.dumps({"version": 2, "source": TRANSLATION_KEY, "surahs": index},
                   ensure_ascii=False, indent=1), "utf-8")
    print(f"So'zlar: {total_words}, ma'nosi bor: {matched} ({100 * matched / max(total_words, 1):.1f}%)")
    if not FONT.exists():
        try:
            FONT.write_bytes(get(FONT_URL))
            print("Shrift yuklandi:", FONT.name)
        except Exception as e:  # noqa: BLE001
            print("Shrift yuklanmadi (Amiri Google Fonts orqali ishlatiladi):", e, file=sys.stderr)


if __name__ == "__main__":
    main()
