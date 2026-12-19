class QuranAyah {
  final int number;
  final String text;
  final String tafsir;
  final Map<String, String> gharibWords;

  const QuranAyah({
    required this.number,
    required this.text,
    required this.tafsir,
    this.gharibWords = const {},
  });
}

class QuranSurah {
  final int id;
  final String name;
  final String revelationType;
  final int juz;
  final int startPage;
  final List<QuranAyah> ayahs;

  const QuranSurah({
    required this.id,
    required this.name,
    required this.revelationType,
    required this.juz,
    required this.startPage,
    required this.ayahs,
  });
}

class AyatNotificationItem {
  final String id;
  final String ayah;
  final String reference;
  final String story;
  final String tafsir;
  final String scholarQuote;
  final String scholarName;

  const AyatNotificationItem({
    required this.id,
    required this.ayah,
    required this.reference,
    required this.story,
    required this.tafsir,
    required this.scholarQuote,
    required this.scholarName,
  });
}

class MoodQuranItem {
  final String id;
  final String moodTitle;
  final String emoji;
  final String ayah;
  final String reference;
  final String dua;
  final String comfortingMessage;

  const MoodQuranItem({
    required this.id,
    required this.moodTitle,
    required this.emoji,
    required this.ayah,
    required this.reference,
    required this.dua,
    required this.comfortingMessage,
  });
}

class SeerahStation {
  final String id;
  final String phase;
  final String title;
  final String yearLabel;
  final String summary;
  final String dailyLesson;

  const SeerahStation({
    required this.id,
    required this.phase,
    required this.title,
    required this.yearLabel,
    required this.summary,
    required this.dailyLesson,
  });
}

class SahabahStory {
  final String id;
  final String category;
  final String name;
  final String title;
  final String story;
  final String takeaway;

  const SahabahStory({
    required this.id,
    required this.category,
    required this.name,
    required this.title,
    required this.story,
    required this.takeaway,
  });
}

class HadithItem {
  final String id;
  final String collection;
  final String text;
  final String narrator;
  final String grade;
  final String explanation;

  const HadithItem({
    required this.id,
    required this.collection,
    required this.text,
    required this.narrator,
    required this.grade,
    required this.explanation,
  });
}

class DhikrItem {
  final String id;
  final String period; // صباح / مساء
  final String text;
  final int targetCount;
  final String virtue;

  const DhikrItem({
    required this.id,
    required this.period,
    required this.text,
    required this.targetCount,
    required this.virtue,
  });
}

class IslamicData {
  static const List<QuranSurah> surahs = [
    QuranSurah(
      id: 1,
      name: 'الفاتحة',
      revelationType: 'مكية',
      juz: 1,
      startPage: 1,
      ayahs: [
        QuranAyah(
          number: 1,
          text: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
          tafsir: 'أبتدئ قراءتي متبركاً باسم الله ذي الرحمة الواسعة والرحمة الخاصة بعباده المؤمنين.',
        ),
        QuranAyah(
          number: 2,
          text: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
          tafsir: 'الثناء الكامل والمحبة والتعظيم لله وحده، مالك كل المخلوقات ومربيها بنعمه.',
          gharibWords: {'الْعَالَمِينَ': 'كل ما سوى الله من المخلوقات من إنس وجن وملائكة.'},
        ),
        QuranAyah(
          number: 3,
          text: 'الرَّحْمَٰنِ الرَّحِيمِ',
          tafsir: 'ذو الرحمة العامة لجميع خلقه في الدنيا، والرحمة الخاصة للمؤمنين في الدنيا والآخرة.',
        ),
        QuranAyah(
          number: 4,
          text: 'مَالِكِ يَوْمِ الدِّينِ',
          tafsir: 'المتفرد بالملك والحكم في يوم الحساب والجزاء.',
          gharibWords: {'الدِّينِ': 'الحساب والجزاء يوم القيامة.'},
        ),
        QuranAyah(
          number: 5,
          text: 'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
          tafsir: 'نخصك وحدك بالعبادة والطاعة، ونطلب العون منك وحدك في كل أمورنا.',
          gharibWords: {'نَسْتَعِينُ': 'نطلب العون والتوفيق منك وحدك.'},
        ),
        QuranAyah(
          number: 6,
          text: 'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ',
          tafsir: 'دلّنا وثبّتنا على الطريق الواضح الموصل إلى رضاك وجنتك.',
          gharibWords: {'الصِّرَاطَ': 'الطريق الواضح المستقيم وهو دين الإسلام.'},
        ),
        QuranAyah(
          number: 7,
          text: 'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ',
          tafsir: 'طريق الأنبياء والصديقين والشهداء والصالحين، بعيداً عن طريق من علم الحق وتركه أو من تاه عن الحق بجهل.',
        ),
      ],
    ),
    QuranSurah(
      id: 2,
      name: 'البقرة (آية الكرسي ومختارات)',
      revelationType: 'مدنية',
      juz: 3,
      startPage: 42,
      ayahs: [
        QuranAyah(
          number: 255,
          text: 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَّهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَن ذَا الَّذِي يَشْفَعُ عِندَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِّنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ',
          tafsir: 'أعظم آية في كتاب الله، تجمع صفات الكمال والجلال لله الحي الباقي القائم على شؤون خلقه دون تعب أو غفلة.',
          gharibWords: {
            'الْقَيُّومُ': 'القائم بنفسه المقيم لغيره، لا يغفل عن تدبير الكون.',
            'سِنَةٌ': 'النعاس الخفيف الذي يسبق النوم.',
            'يَئُودُهُ': 'يثقله أو يشق عليه سبحانه.',
          },
        ),
      ],
    ),
    QuranSurah(
      id: 94,
      name: 'الشرح',
      revelationType: 'مكية',
      juz: 30,
      startPage: 596,
      ayahs: [
        QuranAyah(
          number: 1,
          text: 'أَلَمْ نَشْرَحْ لَكَ صَدْرَكَ',
          tafsir: 'لقد وسّعنا لك يا محمد قلبك بالإيمان والنور والسكينة.',
        ),
        QuranAyah(
          number: 2,
          text: 'وَوَضَعْنَا عَنكَ وِزْرَكَ',
          tafsir: 'وحططنا عنك ما كان يثقل قلبك من هموم الدعوة.',
          gharibWords: {'وِزْرَكَ': 'الثقل والعبء الذي يشق على النفس.'},
        ),
        QuranAyah(
          number: 3,
          text: 'الَّذِي أَنقَضَ ظَهْرَكَ',
          tafsir: 'الذي أثقل كاهلك بشدته.',
          gharibWords: {'أَنقَضَ': 'أثقل حتى كاد أن يُسمع له صوت من ثقله.'},
        ),
        QuranAyah(
          number: 4,
          text: 'وَرَفَعْنَا لَكَ ذِكْرَكَ',
          tafsir: 'وأعلينا مكانتك في الدنيا والآخرة فلا يُذكر الله إلا ذُكرت معه.',
        ),
        QuranAyah(
          number: 5,
          text: 'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا',
          tafsir: 'إن مع كل شدة وضيق فرجاً قريباً مصاحباً لها لا ينفك عنها.',
        ),
        QuranAyah(
          number: 6,
          text: 'إِنَّ مَعَ الْعُسْرِ يُسْرًا',
          tafsir: 'تأكيد وبشارة أن عسراً واحداً لا يغلب يسرين اثنين.',
        ),
        QuranAyah(
          number: 7,
          text: 'فَإِذَا فَرَغْتَ فَانصَبْ',
          tafsir: 'فإذا انتهيت من عملك ومشاغلك فاجتهد في العبادة والدعاء.',
          gharibWords: {'فَانصَبْ': 'اجتهد وأتعب نفسك في الطاعة والدعاء.'},
        ),
        QuranAyah(
          number: 8,
          text: 'وَإِلَىٰ رَبِّكَ فَارْغَب',
          tafsir: 'واجعل رجاءك وتوكلك على ربك وحده.',
        ),
      ],
    ),
    QuranSurah(
      id: 112,
      name: 'الإخلاص',
      revelationType: 'مكية',
      juz: 30,
      startPage: 604,
      ayahs: [
        QuranAyah(
          number: 1,
          text: 'قُلْ هُوَ اللَّهُ أَحَدٌ',
          tafsir: 'قل يا محمد: الله هو الواحد المتفرد بالكمال الذي لا شريك له.',
        ),
        QuranAyah(
          number: 2,
          text: 'اللَّهُ الصَّمَدُ',
          tafsir: 'السيد الكامل الذي تقصده الخلائق في كل حاجاتها.',
          gharibWords: {'الصَّمَدُ': 'السيد المقصود في الحوائج الذي لا جوف له ولا يحتاج لأحد.'},
        ),
        QuranAyah(
          number: 3,
          text: 'لَمْ يَلِدْ وَلَمْ يُولَدْ',
          tafsir: 'منزّه سبحانه عن الولد والوالد والنظير.',
        ),
        QuranAyah(
          number: 4,
          text: 'وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ',
          tafsir: 'وليس له مثيل ولا مكافئ في أسمائه وصفاته وأفعاله.',
          gharibWords: {'كُفُوًا': 'مماثلاً ونظيراً ومساوياً.'},
        ),
      ],
    ),
  ];

  static const List<AyatNotificationItem> notifications = [
    AyatNotificationItem(
      id: 'n1',
      ayah: 'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا ۝ إِنَّ مَعَ الْعُسْرِ يُسْرًا',
      reference: 'سورة الشرح: 5-6',
      story:
          'تخيل نفقاً جبلياً مظلماً، ظنّ السائر فيه أنه مسدود، لكنه كلما اقترب خطوة لمح خيط نور يدخل من الجهة الأخرى. لم يقل الله "بعد العسر" بل قال "مع العسر"؛ أي أن الفرج يسير جنباً إلى جنب مع الابتلاء نفسه.',
      tafsir:
          'جاء العسر معرّفاً بالألف واللام (عسر واحد)، وجاء اليسر منكّراً مرتين (يسران)، ولن يغلب عسرٌ يسرين.',
      scholarQuote:
          'لو دخل العسر في جحرٍ لتبعه اليسر حتى يخرجه منه.',
      scholarName: 'أثر مشهور عن السلف في تفسير الآية',
    ),
    AyatNotificationItem(
      id: 'n2',
      ayah: 'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
      reference: 'سورة الرعد: 28',
      story:
          'كالسمكة التي تُنتشل من البحر فتضطرب مهما وضعتها في قصر من ذهب، ولا تسكن إلا إذا عادت للماء. كذلك القلب خُلق ليحيا بالقرب من الله، وكل قلقٍ سببه بُعد المسافة عن مصدر السكينة.',
      tafsir:
          'الطمأنينة الحقيقية التي تزيل القلق والاضطراب لا تُشترى ولا تُستجلب إلا بذكر الله واستحضار عظمته.',
      scholarQuote:
          'الذكر للقلب مثل الماء للسمك، فكيف يكون حال السمك إذا فارق الماء؟',
      scholarName: 'الإمام ابن تيمية رحمه الله',
    ),
    AyatNotificationItem(
      id: 'n3',
      ayah: 'وَمَن يَتَّقِ اللَّهَ يَجْعَل لَّهُ مَخْرَجًا ۝ وَيَرْزُقْهُ مِنْ حَيْثُ لَا يَحْتَسِبُ',
      reference: 'سورة الطلاق: 2-3',
      story:
          'أُغلقت أبواب العمل أمام شاب إلا باباً فيه شبهة حرام، فتركه خوفاً من الله، وبعد أيام فُتح له باب رزق لم يكن في حساباته قط. من ترك شيئاً لله فتح الله له مخرجاً من حيث لا يخطر بباله.',
      tafsir:
          'من يلتزم أوامر الله ويجتنب نواهيه في ضيقه، يهيّئ الله له مخرجاً من كربه، ويسوق إليه الرزق من طرق غير متوقعة.',
      scholarQuote:
          'والله لو أُغلقت السماوات والأرض على عبدٍ فاتقى الله، لجعل له من بينهما مخرجاً.',
      scholarName: 'الحسن البصري رحمه الله',
    ),
    AyatNotificationItem(
      id: 'n4',
      ayah: 'قُلْ يَا عِبَادِيَ الَّذِينَ أَسْرَفُوا عَلَىٰ أَنفُسِهِمْ لَا تَقْنَطُوا مِن رَّحْمَةِ اللَّهِ',
      reference: 'سورة الزمر: 53',
      story:
          'أبٌ ينادي ابنه الضائع بصوت مملوء بالحنان: "ارجع، الباب ما زال مفتوحاً". هكذا ينسب الله المذنبين إليه بلفظ "عبادي" ليبدّد اليأس من قلوبهم قبل أن يذكرهم بالمغفرة.',
      tafsir:
          'نداء إلهي لكل من أكثر من الذنوب: لا تيأسوا من رحمة الله مهما عظمت ذنوبكم، فباب التوبة مفتوح.',
      scholarQuote:
          'هذه أرجى آية في كتاب الله، لأن الله نسبهم إليه بقوله "يا عبادي".',
      scholarName: 'الإمام ابن كثير رحمه الله',
    ),
  ];

  static const List<MoodQuranItem> moods = [
    MoodQuranItem(
      id: 'sad',
      moodTitle: 'ضيق وحزن',
      emoji: '🌧️',
      ayah: 'لَا تَحْزَنْ إِنَّ اللَّهَ مَعَنَا',
      reference: 'التوبة: 40',
      dua: 'اللهم إني عبدك ابن عبدك ابن أمتك، ماضٍ فيّ حكمك، عدلٌ فيّ قضاؤك، أسألك أن تجعل القرآن ربيع قلبي ونور صدري وجلاء حزني.',
      comfortingMessage:
          'الحزن ضيف ثقيل لكنه لا يدوم لمن استشعر معية الله؛ ربك يرى دمعتك ويعلم ثقل صدرك، ولن يتركك وحدك.',
    ),
    MoodQuranItem(
      id: 'anxious',
      moodTitle: 'قلق وتوتر',
      emoji: '🌊',
      ayah: 'هُوَ الَّذِي أَنزَلَ السَّكِينَةَ فِي قُلُوبِ الْمُؤْمِنِينَ',
      reference: 'الفتح: 4',
      dua: 'حسبي الله لا إله إلا هو، عليه توكلت وهو رب العرش العظيم.',
      comfortingMessage:
          'ألقِ بأحمالك على المدبّر الحكيم؛ ما تقلق بشأنه الآن قد رتّبه الله بلطفه قبل أن تفكر فيه.',
    ),
    MoodQuranItem(
      id: 'distracted',
      moodTitle: 'تشتت وفتور',
      emoji: '🍂',
      ayah: 'وَالَّذِينَ جَاهَدُوا فِينَا لَنَهْدِيَنَّهُمْ سُبُلَنَا',
      reference: 'العنكبوت: 69',
      dua: 'يا مقلب القلوب ثبّت قلبي على دينك، اللهم أعني على ذكرك وشكرك وحسن عبادتك.',
      comfortingMessage:
          'الفتور طبيعة بشرية، والمطلوب خطوة صغيرة صادقة الآن: آيتان من وردك أو دقيقتا استغفار تعيدان لقلبك اتزانه.',
    ),
    MoodQuranItem(
      id: 'grateful',
      moodTitle: 'فرح وشكر',
      emoji: '☀️',
      ayah: 'لَئِن شَكَرْتُمْ لَأَزِيدَنَّكُمْ',
      reference: 'إبراهيم: 7',
      dua: 'الحمد لله الذي بنعمته تتم الصالحات، اللهم لك الحمد حتى ترضى ولك الحمد إذا رضيت.',
      comfortingMessage:
          'قيد النعمة بالشكر وحسن استخدامها؛ فالشكر بالقلب واللسان والعمل يضاعف البركة ويحفظ الفرح.',
    ),
    MoodQuranItem(
      id: 'rizq',
      moodTitle: 'بحث عن الرزق',
      emoji: '🌱',
      ayah: 'وَفِي السَّمَاءِ رِزْقُكُمْ وَمَا تُوعَدُونَ',
      reference: 'الذاريات: 22',
      dua: 'اللهم اكفني بحلالك عن حرامك، وأغنني بفضلك عمن سواك.',
      comfortingMessage:
          'رزقك مكتوب باسمك ولن يأخذه غيرك؛ اسعَ بالأسباب واترك القلق على الرزاق الكريم.',
    ),
    MoodQuranItem(
      id: 'repentance',
      moodTitle: 'طلب التوبة',
      emoji: '🕊️',
      ayah: 'إِنَّ اللَّهَ يُحِبُّ التَّوَّابِينَ وَيُحِبُّ الْمُتَطَهِّرِينَ',
      reference: 'البقرة: 222',
      dua: 'اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، أبوء لك بنعمتك عليّ وأبوء بذنبي فاغفر لي.',
      comfortingMessage:
          'مجرد شعورك بالندم والرغبة في العودة دليل أن قلبك حي وأن الله يريدك أن تعود إليه.',
    ),
    MoodQuranItem(
      id: 'future',
      moodTitle: 'خوف من المستقبل',
      emoji: '🧭',
      ayah: 'قُل لَّن يُصِيبَنَا إِلَّا مَا كَتَبَ اللَّهُ لَنَا هُوَ مَوْلَانَا',
      reference: 'التوبة: 51',
      dua: 'يا حي يا قيوم برحمتك أستغيث، أصلح لي شأني كله ولا تكلني إلى نفسي طرفة عين.',
      comfortingMessage:
          'المستقبل بيد الذي كان معك في الماضي وحفظك في كل محطة؛ فأحسن الظن بالله وامضِ مطمئناً.',
    ),
  ];

  static const List<SeerahStation> seerahStations = [
    SeerahStation(
      id: 's1',
      phase: 'مكة قبل البعثة',
      title: 'الصادق الأمين وحلف الفضول',
      yearLabel: 'قبل البعثة',
      summary:
          'نشأ النبي ﷺ معروفاً بالصدق والأمانة حتى لُقّب بالصادق الأمين، وشارك في حلف الفضول لنصرة المظلوم في مكة قبل نزول الوحي.',
      dailyLesson: 'الأخلاق الرفيعة ونصرة المظلوم تسبق الكلمات وتفتح القلوب للحق.',
    ),
    SeerahStation(
      id: 's2',
      phase: 'البعثة والوحي',
      title: 'غار حراء: اقرأ باسم ربك',
      yearLabel: 'السنة 1 للبعثة',
      summary:
          'نزل جبريل عليه السلام بأول آيات القرآن «اقْرَأْ بِاسْمِ رَبِّكَ»، فكانت خديجة رضي الله عنها أول من ثبته وطمأنه بخصاله الكريمة.',
      dailyLesson: 'البيوت المطمئنة والشريك الداعم أعظم سند في لحظات التغيير الكبرى.',
    ),
    SeerahStation(
      id: 's3',
      phase: 'الهجرة وبناء المجتمع',
      title: 'الهجرة إلى المدينة والمؤاخاة',
      yearLabel: '1 هـ',
      summary:
          'خطط النبي ﷺ للهجرة بأعلى درجات الأخذ بالأسباب والتوكل، وبمجرد وصوله بنى المسجد وآخى بين المهاجرين والأنصار.',
      dailyLesson: 'النجاح يجمع بين التخطيط الدقيق والتوكل التام وبناء مجتمع متراحم.',
    ),
    SeerahStation(
      id: 's4',
      phase: 'غزوات ومواقف',
      title: 'صلح الحديبية وبصيرة القيادة',
      yearLabel: '6 هـ',
      summary:
          'أبرم النبي ﷺ صلحاً بدت شروطه صعبة ظاهرياً، لكنه كان فتحاً مبيناً سمح بانتشار الإسلام سلمياً وتضاعف أعداد المسلمين.',
      dailyLesson: 'الحكمة وضبط النفس قد يحققان من الفتوحات ما لا تحققه المواجهة العاجلة.',
    ),
    SeerahStation(
      id: 's5',
      phase: 'فتح مكة وحجة الوداع',
      title: 'اذهبوا فأنتم الطلقاء',
      yearLabel: '8 - 10 هـ',
      summary:
          'دخل النبي ﷺ مكة منتصراً مطأطئاً رأسه تواضعاً لله، وعفا عن خصومه، ثم أرسى حقوق الإنسان والأخوة في خطبة حجة الوداع.',
      dailyLesson: 'أعظم انتصار هو العفو عند المقدرة وحفظ التواضع عند بلوغ القمة.',
    ),
  ];

  static const List<SahabahStory> sahabahStories = [
    SahabahStory(
      id: 'sh1',
      category: 'العشرة المبشرون',
      name: 'أبو بكر الصديق رضي الله عنه',
      title: 'سبق الناس بتصديقه وإنفاقه',
      story:
          'حين كذّب الناس حادثة الإسراء والمعراج، قال أبو بكر بثبات: "إن كان قال فقد صدق". وفي غزوة تبوك جاء بماله كله وقال: تركت لأهلي الله ورسوله.',
      takeaway: 'الصديقية تبدأ بصدق اليقين وسرعة الاستجابة للحق.',
    ),
    SahabahStory(
      id: 'sh2',
      category: 'العدل والتضحية',
      name: 'عمر بن الخطاب رضي الله عنه',
      title: 'الفاروق الذي يخشى عثرة دابة',
      story:
          'كان يتفقد أحوال الرعية ليلاً بنفسه، وحمل الدقيق على ظهره لامرأة وأيتامها، وهو القائل: لو عثرت بغلة في العراق لخشيت أن يسألني الله لمَ لمْ تسوِّ لها الطريق.',
      takeaway: 'المسؤولية أمانة ثقيلة تُقاس بالعدل والرحمة بالضعفاء.',
    ),
    SahabahStory(
      id: 'sh3',
      category: 'المهاجرون',
      name: 'صهيب الرومي رضي الله عنه',
      title: 'ربح البيع أبا يحيى',
      story:
          'عندما أراد الهجرة منعته قريش من أخذ ماله، فدلّهم على مكانه كله مقابل تركه يهاجر إلى النبي ﷺ، فنزل فيه الثناء وبشّره النبي: ربح البيع أبا يحيى.',
      takeaway: 'ما تركته في سبيل الله يُعوضك الله عنه خيراً مما ظننته خسارة.',
    ),
    SahabahStory(
      id: 'sh4',
      category: 'الأنصار',
      name: 'سعد بن معاذ رضي الله عنه',
      title: 'سيد الأوس الذي اهتز لموته العرش',
      story:
          'أسلم على يد مصعب بن عمير فأسلمت بنو عبد الأشهل في يوم واحد، وثبت في بدر والخندق، وحين استُشهد اهتز عرش الرحمن فرحاً بقدوم روحه.',
      takeaway: 'إخلاص القائد وصدقه في نصرة الدين يبارك الله به أمة كاملة.',
    ),
    SahabahStory(
      id: 'sh5',
      category: 'الصحابيات',
      name: 'أسماء بنت أبي بكر رضي الله عنهما',
      title: 'ذات النطاقين وثبات الموقف',
      story:
          'شقّت نطاقها نصفين لتربط به زاد النبي ﷺ وأبيها في الغار، وتحملت أذى قريش دون أن تفشي سر الهجرة رغم صغر سنها.',
      takeaway: 'شجاعة المرأة المسلمة وذكاؤها يصنعان فارقاً حاسماً في المواقف الكبرى.',
    ),
  ];

  static const List<HadithItem> hadiths = [
    HadithItem(
      id: 'h1',
      collection: 'الأربعون النووية',
      text: 'إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ، وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى...',
      narrator: 'عمر بن الخطاب رضي الله عنه',
      grade: 'متفق عليه (صحيح البخاري ومسلم)',
      explanation:
          'النية هي روح العمل؛ بها تتحول العادات اليومية (كالأكل والعمل وطلب الرزق) إلى عبادات يثاب عليها الإنسان إذا أخلص فيها لله.',
    ),
    HadithItem(
      id: 'h2',
      collection: 'صحيح البخاري',
      text: 'المُسْلِمُ مَنْ سَلِمَ المُسْلِمُونَ مِنْ لِسَانِهِ وَيَدِهِ، وَالمُهَاجِرُ مَنْ هَجَرَ مَا نَهَى اللَّهُ عَنْهُ.',
      narrator: 'عبد الله بن عمرو رضي الله عنهما',
      grade: 'متفق عليه (صحيح البخاري ومسلم)',
      explanation:
          'الإيمان الحقيقي يظهر في أمان الناس من أذى اللسان (كالغيبة والسخرية) وأذى اليد، وفي هجر المعاصي.',
    ),
    HadithItem(
      id: 'h3',
      collection: 'صحيح مسلم',
      text: 'عَجَبًا لأَمْرِ المُؤْمِنِ، إِنَّ أَمْرَهُ كُلَّهُ خَيْرٌ، وَلَيْسَ ذَاكَ لأَحَدٍ إِلَّا لِلْمُؤْمِنِ؛ إِنْ أَصَابَتْهُ سَرَّاءُ شَكَرَ فَكَانَ خَيْرًا لَهُ، وَإِنْ أَصَابَتْهُ ضَرَّاءُ صَبَرَ فَكَانَ خَيْرًا لَهُ.',
      narrator: 'صهيب بن سنان الرومي رضي الله عنه',
      grade: 'صحيح مسلم',
      explanation:
          'المؤمن رابح في كل أحواله: يفوز بأجر الشاكرين عند النعمة، وبأجر الصابرين عند البلاء.',
    ),
    HadithItem(
      id: 'h4',
      collection: 'رياض الصالحين',
      text: 'اتَّقِ اللَّهَ حَيْثُمَا كُنْتَ، وَأَتْبِعِ السَّيِّئَةَ الحَسَنَةَ تَمْحُهَا، وَخَالِقِ النَّاسَ بِخُلُقٍ حَسَنٍ.',
      narrator: 'أبو ذر الغفاري ومعاذ بن جبل رضي الله عنهما',
      grade: 'رواه الترمذي وقال حديث حسن صحيح',
      explanation:
          'ثلاث وصايا جامعة: مراقبة الله في السر والعلن، المبادرة بالطاعات لمحو الذنوب، ومعاملة الناس بأحسن الأخلاق.',
    ),
  ];

  static const List<DhikrItem> adhkar = [
    DhikrItem(
      id: 'd1',
      period: 'الصباح والمساء',
      text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      targetCount: 100,
      virtue: 'حُطّت خطاياه وإن كانت مثل زبد البحر.',
    ),
    DhikrItem(
      id: 'd2',
      period: 'الصباح والمساء',
      text: 'حَسْبِيَ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
      targetCount: 7,
      virtue: 'كفاه الله ما أهمّه من أمر الدنيا والآخرة.',
    ),
    DhikrItem(
      id: 'd3',
      period: 'الصباح والمساء',
      text: 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
      targetCount: 3,
      virtue: 'حفظ من كل ضرر ومكروه بإذن الله.',
    ),
    DhikrItem(
      id: 'd4',
      period: 'الصباح والمساء',
      text: 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا',
      targetCount: 3,
      virtue: 'كان حقاً على الله أن يرضيه يوم القيامة.',
    ),
  ];
}
