from concurrent.futures import ThreadPoolExecutor
import json
import os
import re
import sqlite3
import time
import urllib.request

os.makedirs("assets/db", exist_ok=True)
os.makedirs("assets/fonts", exist_ok=True)

DB_PATH = "assets/db/ayat_library.db"
if os.path.exists(DB_PATH):
    os.remove(DB_PATH)

def fetch_bytes(url: str) -> bytes:
    last_err = None
    for attempt in range(3):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "AyatAppBuilder/3.0"})
            with urllib.request.urlopen(req, timeout=90) as resp:
                return resp.read()
        except Exception as e:
            last_err = e
            time.sleep(1.5 * (attempt + 1))
    raise last_err

def fetch_json(url: str):
    return json.loads(fetch_bytes(url).decode("utf-8"))

def normalize_ar(text: str) -> str:
    if not text:
        return ""
    text = re.sub(r"[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]", "", text)
    text = (
        text.replace("أ", "ا")
        .replace("إ", "ا")
        .replace("آ", "ا")
        .replace("ٱ", "ا")
        .replace("ى", "ي")
        .replace("ة", "ه")
    )
    return " ".join(text.split())

print("Downloading Official Uthmani Hafs Mushaf Font...")
try:
    font_bytes = fetch_bytes("https://cdn.jsdelivr.net/gh/mohammed-2-5/islamic-library-data@master/fonts/UthmanicHafs_v18.ttf")
    with open("assets/fonts/UthmanicHafs.ttf", "wb") as f:
        f.write(font_bytes)
except Exception as e:
    print("Font warning:", e)

conn = sqlite3.connect(DB_PATH)
cur = conn.cursor()

cur.executescript("""
CREATE TABLE surahs (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    revelation_type TEXT NOT NULL,
    ayah_count INTEGER NOT NULL,
    start_page INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE ayahs (
    id INTEGER PRIMARY KEY,
    surah_id INTEGER NOT NULL,
    ayah_number INTEGER NOT NULL,
    text_uthmani TEXT NOT NULL,
    text_clean TEXT NOT NULL,
    tafsir_muyassar TEXT NOT NULL,
    tafsir_jalalayn TEXT NOT NULL,
    tafsir_saadi TEXT NOT NULL DEFAULT '',
    tafsir_ibn_kathir TEXT NOT NULL DEFAULT '',
    juz INTEGER NOT NULL,
    page INTEGER NOT NULL,
    hizb_quarter INTEGER NOT NULL,
    sajda INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX idx_ayahs_surah ON ayahs(surah_id, ayah_number);
CREATE INDEX idx_ayahs_page ON ayahs(page);
CREATE INDEX idx_ayahs_clean ON ayahs(text_clean);

CREATE TABLE quran_topics (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    surah_id INTEGER NOT NULL,
    title TEXT NOT NULL,
    from_ayah INTEGER NOT NULL,
    to_ayah INTEGER NOT NULL
);

CREATE TABLE asbab_nuzul (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    category TEXT NOT NULL,
    text_ar TEXT NOT NULL,
    reference TEXT NOT NULL
);

CREATE TABLE hadiths (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    book_key TEXT NOT NULL,
    book_name TEXT NOT NULL,
    hadith_number TEXT NOT NULL,
    section_name TEXT NOT NULL,
    text_ar TEXT NOT NULL,
    text_clean TEXT NOT NULL,
    grade TEXT NOT NULL
);
CREATE INDEX idx_hadiths_book ON hadiths(book_key);
CREATE INDEX idx_hadiths_clean ON hadiths(text_clean);

CREATE TABLE adhkar (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    category TEXT NOT NULL,
    text_ar TEXT NOT NULL,
    repeat_count INTEGER NOT NULL DEFAULT 1,
    virtue TEXT NOT NULL DEFAULT ''
);
CREATE INDEX idx_adhkar_cat ON adhkar(category);

CREATE TABLE prayers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    category TEXT NOT NULL,
    text_ar TEXT NOT NULL,
    reference TEXT NOT NULL
);

CREATE TABLE names_of_allah (
    id INTEGER PRIMARY KEY,
    name_ar TEXT NOT NULL,
    meaning_ar TEXT NOT NULL
);

CREATE TABLE prophet_chapters (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    prophet_id TEXT NOT NULL,
    prophet_name TEXT NOT NULL,
    prophet_order INTEGER NOT NULL,
    chapter_num INTEGER NOT NULL,
    chapter_title TEXT NOT NULL,
    content_ar TEXT NOT NULL,
    lessons_ar TEXT NOT NULL DEFAULT ''
);
CREATE INDEX idx_prophets_id ON prophet_chapters(prophet_id, chapter_num);

CREATE TABLE gharib_words (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    surah_id INTEGER NOT NULL,
    ayah_number INTEGER NOT NULL,
    word TEXT NOT NULL,
    meaning TEXT NOT NULL
);

CREATE TABLE tadabbur_items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    ayah TEXT NOT NULL,
    reference TEXT NOT NULL,
    story TEXT NOT NULL,
    tafsir TEXT NOT NULL,
    scholar_quote TEXT NOT NULL,
    scholar_name TEXT NOT NULL
);

CREATE TABLE mood_items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    mood_title TEXT NOT NULL,
    emoji TEXT NOT NULL,
    keywords TEXT NOT NULL,
    featured_ayahs TEXT NOT NULL,
    dua TEXT NOT NULL,
    comforting_message TEXT NOT NULL
);

CREATE TABLE seerah_stations (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    phase TEXT NOT NULL,
    title TEXT NOT NULL,
    year_label TEXT NOT NULL,
    summary TEXT NOT NULL,
    daily_lesson TEXT NOT NULL
);

CREATE TABLE sahabah_stories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    category TEXT NOT NULL,
    name TEXT NOT NULL,
    title TEXT NOT NULL,
    story TEXT NOT NULL,
    takeaway TEXT NOT NULL
);
""")

print("1/8 Downloading Full Quran + Muyassar + Jalalayn...")
quran_data = fetch_json("https://api.alquran.cloud/v1/quran/quran-uthmani")["data"]["surahs"]
muyassar_data = fetch_json("https://api.alquran.cloud/v1/quran/ar.muyassar")["data"]["surahs"]
jalalayn_data = fetch_json("https://api.alquran.cloud/v1/quran/ar.jalalayn")["data"]["surahs"]

muyassar_map = {(s["number"], a["numberInSurah"]): a["text"] for s in muyassar_data for a in s["ayahs"]}
jalalayn_map = {(s["number"], a["numberInSurah"]): a["text"] for s in jalalayn_data for a in s["ayahs"]}

print("2/8 Downloading Full Saadi & Ibn Kathir Tafsirs (114 surahs each)...")
def fetch_surah_tafsir(args):
    edition, surah_num = args
    try:
        url = f"https://cdn.jsdelivr.net/gh/spa5k/tafsir_api@main/tafsir/{edition}/{surah_num}.json"
        data = fetch_json(url)
        items = data.get("ayahs", data) if isinstance(data, dict) else data
        res = {}
        if isinstance(items, list):
            for it in items:
                if isinstance(it, dict):
                    ay = int(it.get("ayah") or it.get("aya") or 0)
                    tx = re.sub(r"<[^>]+>", "", (it.get("text") or "")).strip()
                    if ay and tx:
                        res[(surah_num, ay)] = tx
        return res
    except Exception:
        return {}

saadi_map = {}
ibn_kathir_map = {}
with ThreadPoolExecutor(max_workers=16) as ex:
    for r in ex.map(fetch_surah_tafsir, [("ar-tafseer-al-saddi", i) for i in range(1, 115)]):
        saadi_map.update(r)
    for r in ex.map(fetch_surah_tafsir, [("ar-tafsir-ibn-kathir", i) for i in range(1, 115)]):
        ibn_kathir_map.update(r)

for s in quran_data:
    rev = "مكية" if s["revelationType"].lower() == "meccan" else "مدنية"
    start_page = s["ayahs"][0]["page"] if s["ayahs"] else 1
    cur.execute(
        "INSERT INTO surahs (id, name, revelation_type, ayah_count, start_page) VALUES (?, ?, ?, ?, ?)",
        (s["number"], s["name"], rev, len(s["ayahs"]), start_page)
    )
    for a in s["ayahs"]:
        k = (s["number"], a["numberInSurah"])
        cur.execute(
            """INSERT INTO ayahs
               (id, surah_id, ayah_number, text_uthmani, text_clean, tafsir_muyassar, tafsir_jalalayn, tafsir_saadi, tafsir_ibn_kathir, juz, page, hizb_quarter, sajda)
               VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)""",
            (
                a["number"], s["number"], a["numberInSurah"], a["text"], normalize_ar(a["text"]),
                muyassar_map.get(k, ""), jalalayn_map.get(k, ""),
                saadi_map.get(k, ""), ibn_kathir_map.get(k, ""),
                a["juz"], a["page"], a["hizbQuarter"], 1 if a.get("sajda") else 0
            )
        )

print("3/8 Downloading 745 Quran Topics & Asbab Al-Nuzul...")
try:
    segs = fetch_json("https://cdn.jsdelivr.net/gh/mohammed-2-5/islamic-library-data@master/quran/quran_segments.json")
    topic_rows = []
    if isinstance(segs, dict):
        for s_key, items in segs.items():
            if isinstance(items, list):
                for it in items:
                    if isinstance(it, dict):
                        title = str(it.get("titleAr") or it.get("title") or it.get("name") or it.get("topic") or "").strip()
                        f_a = int(it.get("from") or it.get("start") or it.get("startAyah") or 1)
                        t_a = int(it.get("to") or it.get("end") or it.get("endAyah") or f_a)
                        if title:
                            topic_rows.append((int(s_key), title, f_a, t_a))
    elif isinstance(segs, list):
        for it in segs:
            if isinstance(it, dict):
                s_id = int(it.get("surah") or it.get("surahId") or it.get("sura") or 1)
                title = str(it.get("titleAr") or it.get("title") or it.get("topic") or "").strip()
                f_a = int(it.get("from") or it.get("start") or 1)
                t_a = int(it.get("to") or it.get("end") or f_a)
                if title:
                    topic_rows.append((s_id, title, f_a, t_a))
    cur.executemany("INSERT INTO quran_topics (surah_id, title, from_ayah, to_ayah) VALUES (?, ?, ?, ?)", topic_rows)
except Exception as e:
    print("Topics warning:", e)

try:
    asbab = fetch_json("https://cdn.jsdelivr.net/gh/abdalrhmanreda/islamic-data-assets@main/asbab_nuzul.json")
    asbab_rows = []
    for cat in asbab.get("categories", []):
        cat_name = str(cat.get("name") or cat.get("title") or "أسباب النزول")
        for it in cat.get("items", []):
            txt = str(it.get("text") or it.get("content") or "").strip()
            ref = str(it.get("reference") or it.get("source") or "").strip()
            if txt:
                asbab_rows.append((cat_name, txt, ref))
    cur.executemany("INSERT INTO asbab_nuzul (category, text_ar, reference) VALUES (?, ?, ?)", asbab_rows)
except Exception as e:
    print("Asbab warning:", e)

print("4/8 Downloading 8 Full Hadith Collections (+36,000 Hadiths)...")
HADITH_BOOKS = [
    ("bukhari", "صحيح البخاري", "صحيح", "https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/ara-bukhari.min.json"),
    ("muslim", "صحيح مسلم", "صحيح", "https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/ara-muslim.min.json"),
    ("nawawi", "الأربعون النووية", "صحيح/حسن", "https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/ara-nawawi.min.json"),
    ("tirmidhi", "جامع الترمذي", "مخرّج", "https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/ara-tirmidhi.min.json"),
    ("abudawud", "سنن أبي داود", "مخرّج", "https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/ara-abudawud.min.json"),
    ("nasai", "سنن النسائي", "مخرّج", "https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/ara-nasai.min.json"),
    ("ibnmajah", "سنن ابن ماجه", "مخرّج", "https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/ara-ibnmajah.min.json"),
    ("malik", "موطأ مالك", "مخرّج", "https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/ara-malik.min.json"),
]

for key, name, default_grade, url in HADITH_BOOKS:
    try:
        data = fetch_json(url)
        sections = data.get("metadata", {}).get("sections", {})
        rows = []
        for h in data.get("hadiths", []):
            txt = (h.get("text") or "").strip()
            if not txt:
                continue
            sec_num = str(h.get("reference", {}).get("book", ""))
            sec_name = sections.get(sec_num, "") or name
            grades = h.get("grades", [])
            grade_str = default_grade
            if grades and isinstance(grades, list) and isinstance(grades[0], dict) and grades[0].get("grade"):
                grade_str = str(grades[0]["grade"])
            num_str = str(h.get("arabicnumber") or h.get("hadithnumber") or "")
            rows.append((key, name, num_str, sec_name, txt, normalize_ar(txt), grade_str))
        cur.executemany(
            "INSERT INTO hadiths (book_key, book_name, hadith_number, section_name, text_ar, text_clean, grade) VALUES (?, ?, ?, ?, ?, ?, ?)",
            rows
        )
        print(f"  -> {name}: {len(rows)} hadiths")
    except Exception as e:
        print(f"  -> Hadith error {name}:", e)

print("5/8 Downloading Full Hisn Al-Muslim + Duas + 99 Names...")
adhkar_json = fetch_json("https://raw.githubusercontent.com/rn0x/Adhkar-json/main/adhkar.json")
adhkar_rows = []
for entry in adhkar_json:
    cat = (entry.get("category") or "أذكار عامة").strip()
    for item in entry.get("array", []):
        txt = (item.get("text") or "").strip()
        if txt:
            adhkar_rows.append((cat, txt, int(item.get("count") or 1), ""))
cur.executemany("INSERT INTO adhkar (category, text_ar, repeat_count, virtue) VALUES (?, ?, ?, ?)", adhkar_rows)

try:
    prayers_json = fetch_json("https://cdn.jsdelivr.net/gh/abdalrhmanreda/islamic-data-assets@main/prayers.json")
    prayer_rows = []
    if isinstance(prayers_json, list):
        for p in prayers_json:
            if isinstance(p, dict):
                cat = str(p.get("category") or "أدعية مأثورة")
                txt = str(p.get("content") or p.get("text") or p.get("dua") or "").strip()
                ref = str(p.get("reference") or p.get("source") or "").strip()
                if txt:
                    prayer_rows.append((cat, txt, ref))
    elif isinstance(prayers_json, dict):
        for k, arr in prayers_json.items():
            if isinstance(arr, list):
                for p in arr:
                    if isinstance(p, dict):
                        txt = str(p.get("content") or p.get("text") or "").strip()
                        ref = str(p.get("reference") or "").strip()
                        if txt:
                            prayer_rows.append((str(k), txt, ref))
    cur.executemany("INSERT INTO prayers (category, text_ar, reference) VALUES (?, ?, ?)", prayer_rows)
except Exception as e:
    print("Prayers warning:", e)

try:
    names_json = fetch_json("https://cdn.jsdelivr.net/gh/mohammed-2-5/islamic-library-data@master/names_of_allah/names_of_allah.json")
    for n in names_json:
        cur.execute(
            "INSERT OR IGNORE INTO names_of_allah (id, name_ar, meaning_ar) VALUES (?, ?, ?)",
            (int(n["id"]), n.get("name") or n.get("nameAr") or "", n.get("meaning_ar") or n.get("meaningAr") or "")
        )
except Exception as e:
    print("Names warning:", e)

print("6/8 Downloading Full 25 Prophets Books (Multi-Chapter Full Stories)...")
PROPHET_IDS = [
    ("adam", "آدم عليه السلام", 1), ("idris", "إدريس عليه السلام", 2), ("nuh", "نوح عليه السلام", 3),
    ("hud", "هود عليه السلام", 4), ("salih", "صالح عليه السلام", 5), ("ibrahim", "إبراهيم عليه السلام", 6),
    ("lut", "لوط عليه السلام", 7), ("ismail", "إسماعيل عليه السلام", 8), ("ishaq", "إسحاق عليه السلام", 9),
    ("yaqub", "يعقوب عليه السلام", 10), ("yusuf", "يوسف عليه السلام", 11), ("ayyub", "أيوب عليه السلام", 12),
    ("shuaib", "شعيب عليه السلام", 13), ("musa", "موسى عليه السلام", 14), ("harun", "هارون عليه السلام", 15),
    ("dawud", "داود عليه السلام", 16), ("sulayman", "سليمان عليه السلام", 17), ("ilyas", "إلياس عليه السلام", 18),
    ("alyasa", "اليسع عليه السلام", 19), ("yunus", "يونس عليه السلام", 20), ("dhulkifl", "ذو الكفل عليه السلام", 21),
    ("zakariya", "زكريا عليه السلام", 22), ("yahya", "يحيى عليه السلام", 23), ("isa", "عيسى عليه السلام", 24),
    ("muhammad", "محمد ﷺ خاتم الأنبياء", 25),
]

def fetch_prophet(item):
    pid, pname, porder = item
    try:
        url = f"https://cdn.jsdelivr.net/gh/mohammed-2-5/islamic-library-data@master/prophet_stories/{pid}.json"
        data = fetch_json(url)
        rows = []
        pname_actual = data.get("nameAr") or data.get("name_ar") or pname
        chapters = data.get("chapters") or data.get("sections") or []
        lessons_global = data.get("lessonsAr") or data.get("lessons") or []
        lessons_str = " • ".join([str(x) for x in lessons_global if isinstance(x, str)]) if isinstance(lessons_global, list) else str(lessons_global or "")
        for idx, ch in enumerate(chapters, start=1):
            if not isinstance(ch, dict):
                continue
            title = str(ch.get("titleAr") or ch.get("title_ar") or ch.get("title") or f"الفصل {idx}").strip()
            content = str(ch.get("contentAr") or ch.get("content_ar") or ch.get("textAr") or ch.get("storyAr") or ch.get("content") or "").strip()
            if content:
                rows.append((pid, pname_actual, porder, idx, title, content, lessons_str if idx == len(chapters) else ""))
        return rows
    except Exception:
        return []

with ThreadPoolExecutor(max_workers=10) as ex:
    for prows in ex.map(fetch_prophet, PROPHET_IDS):
        cur.executemany(
            "INSERT INTO prophet_chapters (prophet_id, prophet_name, prophet_order, chapter_num, chapter_title, content_ar, lessons_ar) VALUES (?, ?, ?, ?, ?, ?, ?)",
            prows
        )

print("7/8 Seeding Expanded Moods (20 Emotional States with Multi-Keyword Quran Search), Gharib, Seerah, Sahabah...")
mood_seed = [
    ("ضيق وحزن", "🌧️", "حزن|صبر|يسر|كرب|فرج", "94:5,94:6,9:40,2:153,12:86", "اللهم إني عبدك ابن عبدك ابن أمتك أسألك أن تجعل القرآن ربيع قلبي ونور صدري وجلاء حزني.", "الحزن سحابة عابرة، ومعية الله تحيط بك؛ اقرأ هذه الآيات ببطء وتنفس السكينة."),
    ("قلق وخوف", "🌊", "خوف|تطمين|امن|سكين|توكل", "13:28,48:4,3:173,9:51,65:3", "حسبي الله لا إله إلا هو عليه توكلت وهو رب العرش العظيم.", "ألقِ بأثقالك على المدبر الحكيم؛ ما تقلق بشأنه يدبره الله بلطفه."),
    ("طلب الرزق والبركة", "🌱", "رزق|يغني|فضل|برك|ينفق", "51:22,65:2,65:3,11:6,71:10,71:11,71:12", "اللهم اكفني بحلالك عن حرامك وأغنني بفضلك عمن سواك.", "الرزق مقسوم والسعي مطلوب والتوكل هو المفتاح."),
    ("طلب التوبة والمغفرة", "🕊️", "توب|غفر|رحم|ذنب|اسرف", "39:53,2:222,4:110,25:70,66:8", "اللهم أنت ربي لا إله إلا أنت خلقتني وأنا عبدك أبوء بذنبي فاغفر لي.", "مهما عظمت ذنوبك فرحمة الله أوسع، وندمك بداية العودة."),
    ("تشتت وفتور عن العبادة", "🍂", "جاهد|هدي|ثبت|ذكر|صلا", "29:69,3:8,18:28,20:14", "يا مقلب القلوب ثبّت قلبي على دينك، اللهم أعني على ذكرك وشكرك.", "ابدأ بخطوة صغيرة صادقة الآن تعيد لقلبك نبضه."),
    ("فرح وشكر النعم", "☀️", "شكر|نعم|حمد|فضل|ازيد", "14:7,16:18,27:40,55:13", "اللهم ما أصبح بي من نعمة فمنك وحدك لا شريك لك فلك الحمد ولك الشكر.", "الشكر قيد النعمة ومضاعف البركة."),
    ("ظلم وقهر", "⚖️", "ظلم|نصر|حكم|حق|وكيل", "14:42,22:39,26:227,40:44", "حسبي الله ونعم الوكيل، وأفوض أمري إلى الله إن الله بصير بالعباد.", "دعوة المظلوم لا تُرد، والعدل الإلهي لا يغفل."),
    ("مرض وألم وبلاء", "🩹", "شفا|مرض|ضر|ايوب|عافي", "26:80,21:83,21:84,17:82,10:57", "اللهم رب الناس أذهب البأس اشفِ أنت الشافي لا شفاء إلا شفاؤك.", "الألم يمحو الخطايا ويرفع الدرجات، والشفاء بيد الشافي."),
    ("وحدة وغربة", "🌙", "قريب|معكم|سميع|بصير|ولي", "2:186,57:4,50:16,93:3", "اللهم آنس وحشتي بقربك واغنني بك عمن سواك.", "أنت مع القريب الذي هو أقرب إليك من حبل الوريد."),
    ("همّ المستقبل والقرارات", "🧭", "عسي|خير|عزم|توكل|امر", "2:216,3:159,28:24,18:10", "اللهم خر لي واختر لي ولا تكلني إلى نفسي طرفة عين.", "خيرة الله لك خير من اختيارك لنفسك دائماً."),
    ("الدعاء والاستجابة", "🤲", "دعا|ستجب|اجيب|سئل|تضرع", "2:186,40:60,7:55,21:87", "لا إله إلا أنت سبحانك إني كنت من الظالمين.", "الدعاء مخ العبادة وباب الفرج القريب."),
    ("بر الوالدين والأسرة", "🏡", "والد|احسان|رحم|ازواج|ذري", "17:23,17:24,25:74,46:15,30:21", "رب ارحمهما كما ربياني صغيراً، ربنا هب لنا من أزواجنا وذرياتنا قرة أعين.", "صلاح البيوت وبِرّ الوالدين مفتاح البركة في الدنيا والآخرة."),
    ("طلب العلم والحكمة", "📖", "علم|حكم|عقل|تفكر|بصر", "20:114,58:11,39:9,96:1", "رب زدني علماً، اللهم انفعني بما علمتني وعلمني ما ينفعني.", "العلم نور يرفع الله به درجات أهله."),
    ("حسد وعين ووسوسة", "🛡️", "حسد|عوذ|شيطان|نزغ|حفظ", "113:1,114:1,2:255,41:36,7:200", "أعوذ بكلمات الله التامات من شر ما خلق.", "التحصين بالقرآن والأذكار درع لا يُخترق بإذن الله."),
    ("تيسير الزواج والذرية", "💍", "زوج|ذري|وهب|مودة|سكن", "30:21,25:74,21:89,3:38,24:32", "رب لا تذرني فرداً وأنت خير الوارثين.", "ارفع حاجتك للوهاب الكريم مع العفة وحسن الظن."),
    ("الثبات أمام الفتن", "🏔️", "فتن|ثبت|صبر|مؤمن|صدق", "14:27,29:2,3:139,8:45,47:7", "ربنا أفرغ علينا صبراً وثبت أقدامنا.", "الفتن تمحص القلوب، والثبات بالقرآن والصحبة الصالحة."),
    ("محبة الله والخشوع", "❤️", "يحب|خشع|خشي|تقوي|اناب", "2:165,3:31,5:54,23:1,23:2", "اللهم إني أسألك حبك وحب من يحبك والعمل الذي يبلغني حبك.", "لذة القرب من الله لا تعادلها لذة في الدنيا."),
    ("حسن الخاتمة والآخرة", "🌅", "جنه|اخره|موت|توفي|لقا", "12:101,89:27,89:28,3:185,39:73", "توفني مسلماً وألحقني بالصالحين.", "العبرة بالخواتيم، فاستعد للقاء الله بقلب سليم."),
    ("العدل والأمانة والأخلاق", "🤝", "عدل|امان|صدق|احسن|كظم", "16:90,4:58,3:134,41:34,49:11", "اللهم اهدني لأحسن الأخلاق لا يهدي لأحسنها إلا أنت.", "الدين المعاملة وحسن الخلق أثقل ما في الميزان."),
    ("نصر الأمة وتفريج الكروب", "🕌", "نصر|جند|ارض|مؤمن|فتح", "48:1,3:126,22:40,61:13,110:1", "ربنا أفرغ علينا صبراً وثبت أقدامنا وانصرنا على القوم الكافرين.", "التمكين سنة إلهية تأتي مع الصدق والإعداد والوحدة."),
]
cur.executemany("INSERT INTO mood_items (mood_title, emoji, keywords, featured_ayahs, dua, comforting_message) VALUES (?, ?, ?, ?, ?, ?)", mood_seed)

gharib_seed = [
    (1, 2, "الْعَالَمِينَ", "كل ما سوى الله من المخلوقات."), (1, 4, "الدِّينِ", "يوم الحساب والجزاء."),
    (1, 6, "الصِّرَاطَ", "الطريق الواضح المستقيم وهو الإسلام."), (2, 2, "رَيْبَ", "شك وارتياب."),
    (2, 7, "غِشَاوَةٌ", "غطاء يحجب الإبصار والبصيرة."), (2, 19, "صَيِّبٍ", "مطر شديد."),
    (2, 255, "الْقَيُّومُ", "القائم بنفسه المقيم لغيره."), (2, 255, "سِنَةٌ", "النعاس الخفيف."),
    (2, 255, "يَئُودُهُ", "يثقله أو يشق عليه."), (18, 9, "الرَّقِيمِ", "اللوح المكتوب فيه أسماء أهل الكهف."),
    (18, 18, "الْوَصِيدِ", "فناء الكهف وبابه."), (24, 35, "مِشْكَاةٍ", "كوة في الحائط يُوضع فيها المصباح."),
    (36, 39, "الْعُرْجُونِ", "أصل عذق النخلة إذا يبس وتقوس."), (67, 3, "طِبَاقًا", "سماءً فوق سماء."),
    (67, 3, "فُطُورٍ", "شقوق وصدوع."), (67, 4, "حَسِيرٌ", "منقطع كليل من طول النظر."),
    (67, 15, "مَنَاكِبِهَا", "جوانبها وطرقها."), (78, 14, "ثَجَّاجًا", "منصباً بغزارة وتتابع."),
    (83, 14, "رَانَ", "غطى قلوبهم الصدأ من الذنوب."), (94, 2, "وِزْرَكَ", "الثقل والعبء."),
    (94, 3, "أَنقَضَ", "أثقل الظهر."), (94, 7, "فَانصَبْ", "اجتهد في العبادة والدعاء."),
    (112, 2, "الصَّمَدُ", "السيد الكامل المقصود في الحوائج."), (112, 4, "كُفُوًا", "مماثلاً ونظيراً."),
    (113, 3, "غَاسِقٍ", "الليل إذا اشتد ظلامه."), (114, 4, "الْخَنَّاسِ", "المتأخر المختفي عند ذكر الله."),
]
cur.executemany("INSERT INTO gharib_words (surah_id, ayah_number, word, meaning) VALUES (?, ?, ?, ?)", gharib_seed)

tadabbur_seed = [
    ("فَإِنَّ مَعَ الْعُسْرِ يُسْرًا ۝ إِنَّ مَعَ الْعُسْرِ يُسْرًا", "سورة الشرح: 5-6", "نفقٌ مظلم يظن السائر فيه ألا مخرج، لكن الفرج يسير في قلب الشدة نفسها.", "عسرٌ واحد ويسران منكّران، ولن يغلب عسر يسرين.", "لو دخل العسر في جحر لتبعه اليسر حتى يخرجه منه.", "أثر عن السلف"),
    ("أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ", "سورة الرعد: 28", "القلب كالسمك لا يسكن إلا في مائه وهو ذكر الله.", "الطمأنينة الحقيقية لا تكون إلا بذكر الله.", "الذكر للقلب مثل الماء للسمك.", "ابن تيمية"),
    ("وَمَن يَتَّقِ اللَّهَ يَجْعَل لَّهُ مَخْرَجًا ۝ وَيَرْزُقْهُ مِنْ حَيْثُ لَا يَحْتَسِبُ", "سورة الطلاق: 2-3", "من ترك الحرام خوفاً من الله فتح الله له من الرزق ما لم يخطر بباله.", "التقوى في الضيق مفتاح الفرج والرزق.", "لو أُطبقت السماوات والأرض على عبد فاتقى الله لجعل له مخرجاً.", "الحسن البصري"),
    ("قُلْ يَا عِبَادِيَ الَّذِينَ أَسْرَفُوا عَلَىٰ أَنفُسِهِمْ لَا تَقْنَطُوا مِن رَّحْمَةِ اللَّهِ", "سورة الزمر: 53", "نسب المذنبين إليه بلفظ (يا عبادي) ليبدّد اليأس.", "باب التوبة مفتوح لكل تائب صادق.", "هذه أرجى آية في كتاب الله.", "ابن كثير"),
    ("وَعَسَىٰ أَن تَكْرَهُوا شَيْئًا وَهُوَ خَيْرٌ لَّكُمْ", "سورة البقرة: 216", "كم من منع كان عين العطاء والحفظ.", "تدبير الله لعبده خير من تدبير العبد لنفسه.", "أقدار الله كلها رحمة.", "ابن القيم"),
    ("وَلَسَوْفَ يُعْطِيكَ رَبُّكَ فَتَرْضَىٰ", "سورة الضحى: 5", "عطاء يتجاوز الكفاية حتى يبلغ الرضا التام.", "بشارة بالنصر والسكينة في الدارين.", "ما ودعك ربك وما قلاك.", "المفسرون"),
    ("ادْعُونِي أَسْتَجِبْ لَكُمْ", "سورة غافر: 60", "باب ملك الملوك مفتوح بلا حاجب ولا موعد.", "وعد بإجابة دعاء المخلص.", "ما فتح الله لعبد باب الدعاء إلا وهو يريد أن يعطيه.", "عمر بن الخطاب"),
    ("وَاصْبِرْ لِحُكْمِ رَبِّكَ فَإِنَّكَ بِأَعْيُنِنَا", "سورة الطور: 48", "من يمشي تحت رعاية الله وحفظه المباشر لا يخاف.", "أنت بعين الله وحفظه.", "من استشعر أنه بعين الله هان عليه البلاء.", "السعدي"),
]
cur.executemany("INSERT INTO tadabbur_items (ayah, reference, story, tafsir, scholar_quote, scholar_name) VALUES (?, ?, ?, ?, ?, ?)", tadabbur_seed)

seerah_seed = [
    ("مكة قبل البعثة", "عام الفيل والمولد المبارك", "571 م", "وُلد النبي ﷺ في مكة عام الفيل يتيماً ونشأ في كفالة جده عبد المطلب ثم عمه أبي طالب، فحفظه الله من أدناس الجاهلية وهيأه للرسالة العظيمة.", "الله يهيئ عظماء الأمة بالشدائد منذ الصغر."),
    ("مكة قبل البعثة", "الصادق الأمين وحلف الفضول", "الشباب", "عُرف بين قريش بالصدق والأمانة فكانوا يودعون أموالهم عنده، وشارك في حلف الفضول لنصرة المظلوم.", "الأخلاق الصادقة هي جواز المرور إلى قلوب الناس."),
    ("البعثة والوحي", "غار حراء وبداية النور", "1 للبعثة", "نزل جبريل بقوله تعالى (اقرأ باسم ربك الذي خلق)، وثبتته السيدة خديجة رضي الله عنها بأعظم كلمات الوفاء.", "البيوت الصالحة أعظم سند في لحظات التغيير الكبرى."),
    ("البعثة والوحي", "دار الأرقم والصدع بالدعوة", "1-4 للبعثة", "تأسس الجيل الأول في دار الأرقم سراً، ثم صدع بالحق على جبل الصفا وتحمل الصحابة الأذى بثبات عجيب.", "البناء الهادئ المتين في الخفاء هو سر الصمود في العلن."),
    ("الابتلاءات", "الهجرة للحبشة وشِعب أبي طالب وعام الحزن", "5-10 للبعثة", "هاجر المستضعفون إلى النجاشي العادل، وحوصر بنو هاشم ثلاث سنوات، ثم توفي أبو طالب وخديجة واشتد أذى الطائف.", "بعد أشد الأزمات تأتي أعظم المنح الإلهية."),
    ("المعجزة والتمهيد", "الإسراء والمعراج وبيعتا العقبة", "11-13 للبعثة", "أُسري بالنبي ﷺ إلى الأقصى وعُرج به حيث فُرضت الصلوات الخمس، ثم بايعه الأنصار في العقبة.", "الصلاة معراج المؤمن اليومي ومصدر قوته."),
    ("الهجرة وبناء الدولة", "الهجرة إلى المدينة والمؤاخاة والدستور", "1 هـ", "اتخذ كل الأسباب مع كمال التوكل في الغار، وبنى المسجد النبوي وآخى بين المهاجرين والأنصار وكتب وثيقة المدينة.", "الأخذ الكامل بالأسباب مع كمال التوكل."),
    ("الغزوات الكبرى", "بدر وأحد والأحزاب", "2-5 هـ", "انتصر المؤمنون يوم الفرقان ببدر، وتعلموا درس الطاعة في أحد، وحفروا الخندق بمشورة سلمان فهزم الله الأحزاب.", "الشورى والطاعة والتعاون تذلّل أعظم الأخطار."),
    ("الحكمة والفتح", "صلح الحديبية وفتح مكة وحنین", "6-8 هـ", "قبل النبي ﷺ شروط الحديبية لبُعد نظره فكان فتحاً مبيناً، ثم دخل مكة فاتحاً متواضعاً قائلاً: اذهبوا فأنتم الطلقاء.", "العفو عند المقدرة يفتح القلوب بعد المدن."),
    ("ختام الرسالة", "تبوك وحجة الوداع والرفيق الأعلى", "9-11 هـ", "جاهدوا في ساعة العسرة بتبوك، وخطب خطبة الحقوق في حجة الوداع، ثم التحق بالرفيق الأعلى بعد أن تركنا على المحجة البيضاء.", "محبة النبي ﷺ الحقيقية باتباع سنته وهديه."),
]
cur.executemany("INSERT INTO seerah_stations (phase, title, year_label, summary, daily_lesson) VALUES (?, ?, ?, ?, ?)", seerah_seed)

sahabah_seed = [
    ("العشرة المبشرون", "أبو بكر الصديق رضي الله عنه", "أعظم الناس تصديقاً وإنفاقاً", "صدق النبي ﷺ بلا تردد في البعثة والإسراء، وأنفق ماله كله في سبيل الله، وثبّت الأمة في حروب الردة وجمع القرآن.", "اليقين الراسخ والثبات وقت الفتن علامة الصديقين."),
    ("العشرة المبشرون", "عمر بن الخطاب رضي الله عنه", "الفاروق في العدل والرحمة", "أعز الله بإسلامه الدعوة، وكان يتفقد الرعية ليلاً بنفسه ويحمل الدقيق للأيتام، وفُتحت في عهده الأمصار.", "العدل أساس الملك والرحمة بالضعفاء شرف القوة."),
    ("العشرة المبشرون", "عثمان بن عفان رضي الله عنه", "ذو النورين والحياء والإنفاق", "اشترى بئر رومة للمسلمين، وجهّز جيش العسرة، وجمع الأمة على مصحف واحد.", "الحياء زينة الإيمان والمال الصالح جسر للجنة."),
    ("العشرة المبشرون", "علي بن أبي طالب رضي الله عنه", "فدائي الهجرة وباب العلم", "نام في فراش النبي ﷺ ليلة الهجرة مفادياً بنفسه، وحمل الراية في خيبر، وكان إماماً في الفقه والقضاء والزهد.", "الشجاعة مع العلم والتواضع تصنع شخصية لا تُنسى."),
    ("العشرة المبشرون", "طلحة والزبير وعبد الرحمن وسعد وسعيد وأبو عبيدة رضي الله عنهم", "بقية العشرة المبشرين بالجنة", "وقى طلحة النبي بيده يوم أحد، والزبير حواري النبي، وعبد الرحمن بن عوف التاجر المنفق، وسعد فاتح القادسية، وسعيد بن زيد مستجاب الدعوة، وأبو عبيدة أمين الأمة.", "كل واحد منهم قدوة في ميدان: الشجاعة، الأمانة، البذل، والبر."),
    ("المهاجرون", "مصعب وبلال وصهيب وسلمان وخالد وجعفر وابن مسعود", "نخبة المهاجرين السابقين", "ترك مصعب ترف مكة ليُقرئ المدينة القرآن، وصبر بلال على العذاب قائلاً أحدٌ أحد، وباع صهيب ماله لله، وبحث سلمان عن الحق، ولم يُهزم خالد، وطار جعفر بجناحيه في الجنة، وجهر ابن مسعود بالقرآن.", "العقيدة الصادقة تصنع العجائب وترفع أصحابها."),
    ("الأنصار", "سعد بن معاذ وأنس وأبيّ بن كعب ومعاذ وأبو أيوب", "أنصار الله ورسوله", "اهتز لموت سعد عرش الرحمن، وخدم أنس النبي عشر سنين، وكان أبيّ سيد القراء، ومعاذ أعلم الأمة بالحلال والحرام، واستضاف أبو أيوب النبي عند قدومه المدينة.", "الوفاء ونصرة الحق يخلدان الذكر في الدنيا والآخرة."),
    ("الصحابيات", "خديجة وعائشة وفاطمة وأسماء وأم عمارة", "عظيمات الإسلام", "سند البدايات خديجة، وفقيهة الأمة عائشة، وسيدة نساء الجنة فاطمة، وذات النطاقين أسماء، والمدافعة يوم أحد أم عمارة رضي الله عنهن أجمعين.", "للمرأة المسلمة دور قيادي وعلمي وجهادي مشرق في بناء الأمة."),
    ("مواقف في التضحية والعدل", "أبو ذر وحذيفة وثابت بن قيس", "صدق اللسان وحفظ الأمانة", "جهر أبو ذر بالحق، وحفظ حذيفة سر النبي، وحفر ثابت بن قيس لقدميه يوم اليمامة حتى لا يفر.", "الصدق والأمانة والثبات عند الشدائد سمة الصالحين."),
]
cur.executemany("INSERT INTO sahabah_stories (category, name, title, story, takeaway) VALUES (?, ?, ?, ?, ?)", sahabah_seed)

conn.commit()
conn.close()
print(f"Database built successfully at {DB_PATH} ({os.path.getsize(DB_PATH) / (1024*1024):.2f} MB)")
