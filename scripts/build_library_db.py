import json
import os
import re
import sqlite3
import time
import urllib.request

os.makedirs("assets/db", exist_ok=True)
DB_PATH = "assets/db/ayat_library.db"
if os.path.exists(DB_PATH):
    os.remove(DB_PATH)

def fetch_json(url: str):
    last_err = None
    for attempt in range(3):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "AyatAppBuilder/1.0"})
            with urllib.request.urlopen(req, timeout=90) as resp:
                return json.loads(resp.read().decode("utf-8"))
        except Exception as e:
            last_err = e
            time.sleep(2 * (attempt + 1))
    raise last_err

def normalize_ar(text: str) -> str:
    if not text:
        return ""
    text = re.sub(r"[\u064B-\u065F\u0670\u06D6-\u06ED\u0640]", "", text)
    text = (
        text.replace("أ", "ا")
        .replace("إ", "ا")
        .replace("آ", "ا")
        .replace("ٱ", "ا")
        .replace("ى", "ي")
        .replace("ة", "ه")
    )
    return " ".join(text.split())

conn = sqlite3.connect(DB_PATH)
cur = conn.cursor()

cur.executescript("""
CREATE TABLE surahs (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    revelation_type TEXT NOT NULL,
    ayah_count INTEGER NOT NULL
);

CREATE TABLE ayahs (
    id INTEGER PRIMARY KEY,
    surah_id INTEGER NOT NULL,
    ayah_number INTEGER NOT NULL,
    text_uthmani TEXT NOT NULL,
    text_clean TEXT NOT NULL,
    tafsir_muyassar TEXT NOT NULL,
    juz INTEGER NOT NULL,
    page INTEGER NOT NULL,
    hizb_quarter INTEGER NOT NULL,
    sajda INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX idx_ayahs_surah ON ayahs(surah_id, ayah_number);
CREATE INDEX idx_ayahs_page ON ayahs(page);
CREATE INDEX idx_ayahs_clean ON ayahs(text_clean);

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
    ayah TEXT NOT NULL,
    reference TEXT NOT NULL,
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

print("Downloading Full Uthmani Quran (6,236 Ayahs)...")
quran_data = fetch_json("https://api.alquran.cloud/v1/quran/quran-uthmani")["data"]["surahs"]
print("Downloading Full Tafsir Muyassar (6,236 Ayahs)...")
tafsir_data = fetch_json("https://api.alquran.cloud/v1/quran/ar.muyassar")["data"]["surahs"]

tafsir_map = {}
for s in tafsir_data:
    for a in s["ayahs"]:
        tafsir_map[(s["number"], a["numberInSurah"])] = a["text"]

for s in quran_data:
    rev = "مكية" if s["revelationType"].lower() == "meccan" else "مدنية"
    cur.execute(
        "INSERT INTO surahs (id, name, revelation_type, ayah_count) VALUES (?, ?, ?, ?)",
        (s["number"], s["name"], rev, len(s["ayahs"]))
    )
    for a in s["ayahs"]:
        t_text = tafsir_map.get((s["number"], a["numberInSurah"]), "")
        sajda_flag = 1 if a.get("sajda") else 0
        cur.execute(
            """INSERT INTO ayahs
               (id, surah_id, ayah_number, text_uthmani, text_clean, tafsir_muyassar, juz, page, hizb_quarter, sajda)
               VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)""",
            (
                a["number"],
                s["number"],
                a["numberInSurah"],
                a["text"],
                normalize_ar(a["text"]),
                t_text,
                a["juz"],
                a["page"],
                a["hizbQuarter"],
                sajda_flag,
            )
        )

HADITH_BOOKS = [
    ("bukhari", "صحيح البخاري", "صحيح", "https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/ara-bukhari.min.json"),
    ("muslim", "صحيح مسلم", "صحيح", "https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/ara-muslim.min.json"),
    ("nawawi", "الأربعون النووية", "صحيح/حسن", "https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/ara-nawawi.min.json"),
    ("abudawud", "سنن أبي داود", "مخرّج", "https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/ara-abudawud.min.json"),
    ("tirmidhi", "جامع الترمذي", "مخرّج", "https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/ara-tirmidhi.min.json"),
]

for key, name, default_grade, url in HADITH_BOOKS:
    print(f"Downloading Hadith Book: {name}...")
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
        if grades and isinstance(grades, list):
            g = grades[0].get("grade") if isinstance(grades[0], dict) else ""
            if g:
                grade_str = str(g)
        num_str = str(h.get("arabicnumber") or h.get("hadithnumber") or "")
        rows.append((key, name, num_str, sec_name, txt, normalize_ar(txt), grade_str))
    cur.executemany(
        "INSERT INTO hadiths (book_key, book_name, hadith_number, section_name, text_ar, text_clean, grade) VALUES (?, ?, ?, ?, ?, ?, ?)",
        rows
    )
    print(f"  -> Inserted {len(rows)} hadiths from {name}")

print("Downloading Full Hisn Al-Muslim Adhkar...")
adhkar_json = fetch_json("https://raw.githubusercontent.com/rn0x/Adhkar-json/main/adhkar.json")
adhkar_rows = []
for entry in adhkar_json:
    cat = (entry.get("category") or "أذكار عامة").strip()
    for item in entry.get("array", []):
        txt = (item.get("text") or "").strip()
        if not txt:
            continue
        cnt = int(item.get("count") or 1)
        adhkar_rows.append((cat, txt, cnt, ""))
cur.executemany("INSERT INTO adhkar (category, text_ar, repeat_count, virtue) VALUES (?, ?, ?, ?)", adhkar_rows)

gharib_seed = [
    (1, 2, "الْعَالَمِينَ", "كل ما سوى الله من المخلوقات من إنس وجن وملائكة."),
    (1, 4, "الدِّينِ", "يوم الحساب والجزاء يوم القيامة."),
    (1, 6, "الصِّرَاطَ", "الطريق الواضح المستقيم وهو دين الإسلام."),
    (2, 255, "الْقَيُّومُ", "القائم بنفسه المقيم لغيره، لا يغفل عن تدبير الكون."),
    (2, 255, "سِنَةٌ", "النعاس الخفيف الذي يسبق النوم."),
    (2, 255, "يَئُودُهُ", "يثقله أو يشق عليه سبحانه."),
    (94, 2, "وِزْرَكَ", "الثقل والعبء الذي يشق على النفس."),
    (94, 3, "أَنقَضَ", "أثقل حتى كاد أن يُسمع له صوت من ثقله."),
    (94, 7, "فَانصَبْ", "اجتهد وأتعب نفسك في الطاعة والدعاء."),
    (112, 2, "الصَّمَدُ", "السيد الكامل الذي تقصده الخلائق في كل حاجاتها."),
    (112, 4, "كُفُوًا", "مماثلاً ونظيراً ومساوياً."),
]
cur.executemany("INSERT INTO gharib_words (surah_id, ayah_number, word, meaning) VALUES (?, ?, ?, ?)", gharib_seed)

tadabbur_seed = [
    ("فَإِنَّ مَعَ الْعُسْرِ يُسْرًا ۝ إِنَّ مَعَ الْعُسْرِ يُسْرًا", "سورة الشرح: 5-6",
     "تخيل نفقاً جبلياً مظلماً ظن السائر فيه أنه مسدود، لكنه كلما اقترب لمح خيط نور يدخل من الجهة الأخرى. لم يقل الله (بعد العسر) بل قال (مع العسر)؛ أي أن الفرج يسير جنباً إلى جنب مع الابتلاء.",
     "جاء العسر معرفاً (عسر واحد) واليسر منكراً مرتين (يسران)، ولن يغلب عسر يسرين.",
     "لو دخل العسر في جحر لتبعه اليسر حتى يخرجه منه.", "أثر مشهور عن السلف"),
    ("أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ", "سورة الرعد: 28",
     "كالسمكة التي تُنتشل من البحر فتضطرب مهما وضعتها في إناء من ذهب، ولا تسكن إلا إذا عادت للماء. القلب خُلق ليحيا بذكر الله.",
     "الطمأنينة الحقيقية التي تزيل القلق لا تُستجلب إلا بذكر الله واستحضار عظمته.",
     "الذكر للقلب مثل الماء للسمك، فكيف يكون حال السمك إذا فارق الماء؟", "الإمام ابن تيمية رحمه الله"),
    ("وَمَن يَتَّقِ اللَّهَ يَجْعَل لَّهُ مَخْرَجًا ۝ وَيَرْزُقْهُ مِنْ حَيْثُ لَا يَحْتَسِبُ", "سورة الطلاق: 2-3",
     "أُغلقت أبواب عمل أمام شاب إلا باباً فيه شبهة حرام فتركه لله، ففتح الله له بعد أيام رزقاً لم يخطر بباله.",
     "من يتق الله في ضيقه يهيئ الله له مخرجاً من كربه ويسوق له الرزق من طرق غير متوقعة.",
     "والله لو أغلقت السماوات والأرض على عبد فاتقى الله لجعل له من بينهما مخرجاً.", "الحسن البصري رحمه الله"),
    ("قُلْ يَا عِبَادِيَ الَّذِينَ أَسْرَفُوا عَلَىٰ أَنفُسِهِمْ لَا تَقْنَطُوا مِن رَّحْمَةِ اللَّهِ", "سورة الزمر: 53",
     "أب ينادي ابنه الضائع بصوت مملوء بالحنان: ارجع فالباب ما زال مفتوحاً. نسب الله المذنبين إليه بلفظ (عبادي) ليبدد اليأس.",
     "نداء إلهي لكل من أكثر من الذنوب: لا تيأسوا من رحمة الله فباب التوبة مفتوح.",
     "هذه أرجى آية في كتاب الله لأن الله نسبهم إليه بقوله يا عبادي.", "الإمام ابن كثير رحمه الله"),
    ("وَعَسَىٰ أَن تَكْرَهُوا شَيْئًا وَهُوَ خَيْرٌ لَّكُمْ", "سورة البقرة: 216",
     "كم من قطارٍ فات مسافراً فحزن، ثم علم أن القطار تعرض لحادث فحمد الله. تدبير الله لك خير من تدبيرك لنفسك.",
     "قد يكره الإنسان أمراً لما يظهر له من مشقة، وفي طياته خير عظيم لا يعلمه إلا الله.",
     "أقدار الله كلها رحمة، وإنما يؤتى العبد من قصر نظره.", "الإمام ابن القيم رحمه الله"),
]
cur.executemany("INSERT INTO tadabbur_items (ayah, reference, story, tafsir, scholar_quote, scholar_name) VALUES (?, ?, ?, ?, ?, ?)", tadabbur_seed)

mood_seed = [
    ("ضيق وحزن", "🌧️", "لَا تَحْزَنْ إِنَّ اللَّهَ مَعَنَا", "التوبة: 40", "اللهم إني أسألك أن تجعل القرآن ربيع قلبي ونور صدري وجلاء حزني وذهاب همي.", "الحزن ضيف ثقيل لكنه لا يدوم لمن استشعر معية الله؛ ربك يرى دمعتك ولن يتركك وحدك."),
    ("قلق وتوتر", "🌊", "هُوَ الَّذِي أَنزَلَ السَّكِينَةَ فِي قُلُوبِ الْمُؤْمِنِينَ", "الفتح: 4", "حسبي الله لا إله إلا هو عليه توكلت وهو رب العرش العظيم.", "ألقِ بأحمالك على المدبّر الحكيم؛ ما تقلق بشأنه الآن قد رتّبه الله بلطفه."),
    ("تشتت وفتور", "🍂", "وَالَّذِينَ جَاهَدُوا فِينَا لَنَهْدِيَنَّهُمْ سُبُلَنَا", "العنكبوت: 69", "يا مقلب القلوب ثبّت قلبي على دينك، اللهم أعني على ذكرك وشكرك وحسن عبادتك.", "الفتور طبيعة بشرية؛ والمطلوب الآن خطوة صادقة صغيرة تعيد لقلبك اتزانه."),
    ("فرح وشكر", "☀️", "لَئِن شَكَرْتُمْ لَأَزِيدَنَّكُمْ", "إبراهيم: 7", "الحمد لله الذي بنعمته تتم الصالحات، اللهم لك الحمد حتى ترضى.", "قيّد النعمة بالشكر؛ فالشكر يضاعف البركة ويحفظ الفرح."),
    ("بحث عن الرزق", "🌱", "وَفِي السَّمَاءِ رِزْقُكُمْ وَمَا تُوعَدُونَ", "الذاريات: 22", "اللهم اكفني بحلالك عن حرامك وأغنني بفضلك عمن سواك.", "رزقك مكتوب باسمك ولن يأخذه غيرك؛ اسعَ بالأسباب واترك القلق على الرزاق."),
    ("طلب التوبة", "🕊️", "إِنَّ اللَّهَ يُحِبُّ التَّوَّابِينَ وَيُحِبُّ الْمُتَطَهِّرِينَ", "البقرة: 222", "اللهم أنت ربي لا إله إلا أنت خلقتني وأنا عبدك أبوء بذنبي فاغفر لي.", "مجرد شعورك بالندم والرغبة في العودة دليل أن قلبك حي وأن الله يريدك."),
    ("خوف من المستقبل", "🧭", "قُل لَّن يُصِيبَنَا إِلَّا مَا كَتَبَ اللَّهُ لَنَا هُوَ مَوْلَانَا", "التوبة: 51", "يا حي يا قيوم برحمتك أستغيث أصلح لي شأني كله ولا تكلني إلى نفسي طرفة عين.", "المستقبل بيد الذي حفظك في الماضي؛ فأحسن الظن بالله وامضِ مطمئناً."),
]
cur.executemany("INSERT INTO mood_items (mood_title, emoji, ayah, reference, dua, comforting_message) VALUES (?, ?, ?, ?, ?, ?)", mood_seed)

seerah_seed = [
    ("مكة قبل البعثة", "النشأة والصادق الأمين", "قبل البعثة", "وُلد النبي ﷺ في مكة عام الفيل يتيماً، وعُرف منذ شبابه بالصدق والأمانة وحسن الخلق، وشارك في حلف الفضول لنصرة المظلوم.", "الأخلاق الرفيعة ونصرة المظلوم تسبق الكلمات وتفتح القلوب للحق."),
    ("البعثة والوحي", "غار حراء وبداية النور", "1 للبعثة", "نزل جبريل عليه السلام بقوله تعالى (اقرأ باسم ربك الذي خلق)، وكانت خديجة رضي الله عنها أول من ثبته وطمأنه.", "البيوت المطمئنة والشريك الصالح أعظم سند في لحظات التغيير الكبرى."),
    ("الدعوة السرية والجهرية", "دار الأرقم والصبر على الأذى", "1-10 للبعثة", "ربّى النبي ﷺ الجيل الأول في دار الأرقم على القرآن واليقين، وصبر مع أصحابه على أذى قريش وحصار الشعب.", "البناء المتين للنفوس في الخفاء هو سر الثبات عند الشدائد."),
    ("الهجرة النبوية", "الهجرة إلى المدينة وبناء الدولة", "1 هـ", "خطط النبي ﷺ للهجرة بأعلى درجات الأخذ بالأسباب والتوكل، وبنى المسجد النبوي وآخى بين المهاجرين والأنصار.", "النجاح يجمع بين التخطيط المتقن والتوكل الصادق وبناء مجتمع متراحم."),
    ("غزوات ومواقف", "بدر وأحد والخندق وصلح الحديبية", "2 - 6 هـ", "تجلّت في هذه المحطات قيادة النبي ﷺ وشجاعته واستشارته لأصحابه وحكمته البعيدة في صلح الحديبية الذي سماه الله فتحاً مبيناً.", "الحكمة وضبط النفس قد يحققان من الفتوحات ما لا تحققه المواجهة العاجلة."),
    ("الفتح وحجة الوداع", "فتح مكة وخطبة حجة الوداع", "8 - 10 هـ", "دخل النبي ﷺ مكة فاتحاً متواضعاً وعفا عن أهلها بقوله (اذهبوا فأنتم الطلقاء)، ثم أرسى مبادئ الأخوة وحقوق الإنسان في حجة الوداع.", "أعظم انتصار هو العفو عند المقدرة وحفظ التواضع عند بلوغ القمة."),
]
cur.executemany("INSERT INTO seerah_stations (phase, title, year_label, summary, daily_lesson) VALUES (?, ?, ?, ?, ?)", seerah_seed)

sahabah_seed = [
    ("العشرة المبشرون", "أبو بكر الصديق رضي الله عنه", "أعظم الناس تصديقاً وإنفاقاً", "حين كذّب الناس الإسراء والمعراج قال بثبات: إن كان قال فقد صدق. وفي تبوك أنفق ماله كله وقال: تركت لأهلي الله ورسوله.", "الصديقية تبدأ بصدق اليقين وسرعة الاستجابة للحق."),
    ("العشرة المبشرون", "عمر بن الخطاب رضي الله عنه", "الفاروق في العدل والرحمة", "كان يتفقد أحوال الرعية ليلاً بنفسه وحمل الدقيق على ظهره لامرأة وأيتامها، وخشي أن يُسأل عن عثرة دابة في أرض بعيدة.", "المسؤولية أمانة ثقيلة تُقاس بالعدل والرحمة بالضعفاء."),
    ("العشرة المبشرون", "عثمان بن عفان رضي الله عنه", "ذو النورين وتجهيز جيش العسرة", "اشترى بئر رومة وجعلها للمسلمين، وجهّز جيش العسرة في تبوك، وجمع الناس على مصحف واحد.", "المال في يد الصالحين بركة تجري آثارها إلى يوم القيامة."),
    ("العشرة المبشرون", "علي بن أبي طالب رضي الله عنه", "فدائي الهجرة وباب العلم", "نام في فراش النبي ﷺ ليلة الهجرة مفادياً بنفسه، وكان من أعلم الصحابة بالقضاء والقرآن وأشجعهم في الميدان.", "الشجاعة الحقيقية تجتمع مع العلم الغزير والوفاء."),
    ("المهاجرون", "صهيب الرومي رضي الله عنه", "ربح البيع أبا يحيى", "ترك ماله كله لقريش مقابل أن يهاجر إلى النبي ﷺ، فبشّره النبي بقوله: ربح البيع أبا يحيى.", "ما تركته لله يعوضك الله عنه خيراً مما ظننته خسارة."),
    ("المهاجرون", "بلال بن رباح رضي الله عنه", "مؤذن الإسلام وصبر أحدٌ أحد", "عُذّب في رمضاء مكة فما زاد على قوله: أحدٌ أحد، حتى أعتقه الصديق وصار مؤذن رسول الله ﷺ.", "العقيدة الراسخة تهزم كل ألم وتصنع العزة."),
    ("الأنصار", "سعد بن معاذ رضي الله عنه", "سيد الأوس الذي اهتز لموته العرش", "أسلم فأسلمت قبيلته في يوم واحد، وثبت في بدر والخندق، وحين استشهد اهتز عرش الرحمن لقدوم روحه.", "إخلاص القائد وصدقه في نصرة الدين يبارك الله به أمة كاملة."),
    ("الصحابيات", "خديجة بنت خويلد رضي الله عنها", "أم المؤمنين الأولى وسند البدايات", "آمنت بالنبي ﷺ حين كفر الناس، وواسته بمالها ونفسها، وبشّرها جبريل ببيت في الجنة من قصب لا صخب فيه ولا نصب.", "الوفاء والثبات في أوقات الشدة أعظم ما يُذكر به الإنسان."),
    ("الصحابيات", "أسماء بنت أبي بكر رضي الله عنهما", "ذات النطاقين وثبات الموقف", "شقّت نطاقها نصفين لتربط به زاد الهجرة وتحملت أذى قريش دون أن تفشي السر.", "شجاعة المرأة المسلمة وذكاؤها يصنعان فارقاً في المواقف الكبرى."),
    ("مواقف في التضحية والعدل", "مصعب بن عمير رضي الله عنه", "أول سفير في الإسلام", "ترك ترف مكة ونعيمها ليحمل القرآن إلى المدينة ويهدي به القلوب حتى استشهد في أحد ولم يجدوا له كفناً يغطي جسده كله.", "الرسالة العظيمة تستحق التضحية بالرفاهية الزائلة."),
]
cur.executemany("INSERT INTO sahabah_stories (category, name, title, story, takeaway) VALUES (?, ?, ?, ?, ?)", sahabah_seed)

conn.commit()
conn.close()
print(f"Database built successfully at {DB_PATH} ({os.path.getsize(DB_PATH) / (1024*1024):.2f} MB)")
