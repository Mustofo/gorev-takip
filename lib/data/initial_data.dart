import '../models/task_category.dart';
import '../models/task_item.dart';

const kCurrentSeedVersion = 5;
const kTurkishCategoryId = 'category-kpss-turkish';
const kMathCategoryId = 'category-kpss-math';
const kHistoryCategoryId = 'category-kpss-history';
const kGeographyCategoryId = 'category-kpss-geography';
const kCitizenshipCategoryId = 'category-kpss-citizenship';
const kCurrentCategoryId = 'category-kpss-current';
const kMockCategoryId = 'category-kpss-mock';
const kDgsQuantitativeCategoryId = 'category-dgs-quantitative';
const kDgsVerbalCategoryId = 'category-dgs-verbal';

List<TaskCategory> initialCategories(DateTime createdAt) {
  return [
    _category(
      id: kTurkishCategoryId,
      name: 'KPSS Türkçe',
      subtitle: '≈30 soru • En kritik',
      color: 0xFF264653,
      order: 1,
      createdAt: createdAt,
    ),
    _category(
      id: kMathCategoryId,
      name: 'KPSS Matematik',
      subtitle: '≈30 soru • En kritik',
      color: 0xFF2A6F97,
      order: 2,
      createdAt: createdAt,
    ),
    _category(
      id: kHistoryCategoryId,
      name: 'KPSS Tarih',
      subtitle: '≈27 soru • Çok önemli',
      color: 0xFF52796F,
      order: 3,
      createdAt: createdAt,
    ),
    _category(
      id: kGeographyCategoryId,
      name: 'KPSS Coğrafya',
      subtitle: '≈18 soru',
      color: 0xFF5F8D7A,
      order: 4,
      createdAt: createdAt,
    ),
    _category(
      id: kCitizenshipCategoryId,
      name: 'KPSS Vatandaşlık',
      subtitle: '≈9 soru',
      color: 0xFF6B7C93,
      order: 5,
      createdAt: createdAt,
    ),
    _category(
      id: kCurrentCategoryId,
      name: 'KPSS Güncel',
      subtitle: '≈6 soru',
      color: 0xFF7B8B6F,
      order: 6,
      createdAt: createdAt,
    ),
    _category(
      id: kMockCategoryId,
      name: 'KPSS Deneme',
      subtitle: '120 soru • Tam denemeler',
      color: 0xFF4A5568,
      order: 7,
      createdAt: createdAt,
    ),
    _category(
      id: kDgsQuantitativeCategoryId,
      name: 'DGS Sayısal',
      subtitle: 'Matematik • Sayısal mantık',
      color: 0xFF315B7D,
      order: 101,
      createdAt: createdAt,
    ),
    _category(
      id: kDgsVerbalCategoryId,
      name: 'DGS Sözel',
      subtitle: 'Türkçe • Sözel mantık',
      color: 0xFF4F7A68,
      order: 102,
      createdAt: createdAt,
    ),
  ];
}

TaskCategory _category({
  required String id,
  required String name,
  required String subtitle,
  required int color,
  required int order,
  required DateTime createdAt,
}) {
  return TaskCategory(
    id: id,
    name: name,
    subtitle: subtitle,
    colorValue: color,
    sortOrder: order,
    createdAt: createdAt.add(Duration(milliseconds: order)),
  );
}

class _Topic {
  const _Topic({
    required this.categoryId,
    required this.lesson,
    required this.name,
    required this.content,
    required this.target,
    required this.order,
  });

  final String categoryId;
  final String lesson;
  final String name;
  final String content;
  final int target;
  final int order;
}

const _topics = <String, _Topic>{
  'tr-paragraph': _Topic(
    categoryId: kTurkishCategoryId,
    lesson: 'KPSS Türkçe',
    name: 'Paragrafta Anlam',
    content:
        'Ana fikir, yardımcı fikir, paragrafın konusu, akış ve başlık bulma.',
    target: 40,
    order: 1,
  ),
  'tr-word': _Topic(
    categoryId: kTurkishCategoryId,
    lesson: 'KPSS Türkçe',
    name: 'Sözcükte Anlam',
    content: 'Eş ve zıt anlam, deyimler, atasözleri ve söz öbekleri.',
    target: 35,
    order: 2,
  ),
  'tr-sentence': _Topic(
    categoryId: kTurkishCategoryId,
    lesson: 'KPSS Türkçe',
    name: 'Cümlede Anlam',
    content: 'Cümle türleri, anlam ilişkileri, çıkarım ve yorum.',
    target: 35,
    order: 3,
  ),
  'tr-grammar': _Topic(
    categoryId: kTurkishCategoryId,
    lesson: 'KPSS Türkçe',
    name: 'Dil Bilgisi',
    content: 'Ses bilgisi, yapı bilgisi, yazım kuralları ve noktalama.',
    target: 35,
    order: 4,
  ),
  'tr-expression': _Topic(
    categoryId: kTurkishCategoryId,
    lesson: 'KPSS Türkçe',
    name: 'Anlatım Bozuklukları',
    content: 'Anlatım bozukluğu türleri ve cümlede anlatım doğruluğu.',
    target: 30,
    order: 5,
  ),
  'tr-logic': _Topic(
    categoryId: kTurkishCategoryId,
    lesson: 'KPSS Türkçe',
    name: 'Sözel Mantık',
    content: 'Sıralama, gruplama, eşleştirme ve tablo oluşturma soruları.',
    target: 30,
    order: 6,
  ),
  'math-percent': _Topic(
    categoryId: kMathCategoryId,
    lesson: 'KPSS Matematik',
    name: 'Yüzde Problemleri',
    content: 'Kâr-zarar, indirim, artış-azalış ve yüzde değişim problemleri.',
    target: 40,
    order: 1,
  ),
  'math-basics': _Topic(
    categoryId: kMathCategoryId,
    lesson: 'KPSS Matematik',
    name: 'Temel Kavramlar ve Sayılar',
    content: 'Sayılar, bölünebilme, EBOB-EKOK ve işlem önceliği.',
    target: 40,
    order: 2,
  ),
  'math-problems': _Topic(
    categoryId: kMathCategoryId,
    lesson: 'KPSS Matematik',
    name: 'Problemler',
    content: 'Yaş, hareket, işçi-işveren ve günlük hayat problemleri.',
    target: 40,
    order: 3,
  ),
  'math-ratio': _Topic(
    categoryId: kMathCategoryId,
    lesson: 'KPSS Matematik',
    name: 'Oran-Orantı ve Denklem',
    content: 'Oran, doğru-ters orantı ve birinci dereceden denklemler.',
    target: 40,
    order: 4,
  ),
  'math-geometry': _Topic(
    categoryId: kMathCategoryId,
    lesson: 'KPSS Matematik',
    name: 'Temel Geometri',
    content: 'Üçgen, dörtgen, çember, daire ve temel alan hesapları.',
    target: 35,
    order: 5,
  ),
  'math-logic': _Topic(
    categoryId: kMathCategoryId,
    lesson: 'KPSS Matematik',
    name: 'Sayısal Mantık ve Grafik',
    content: 'Sayısal mantık, tablo yorumlama ve grafik soruları.',
    target: 35,
    order: 6,
  ),
  'hist-ataturk': _Topic(
    categoryId: kHistoryCategoryId,
    lesson: 'KPSS Tarih',
    name: 'Atatürk İlkeleri ve İnkılapları',
    content:
        'Altı ilke, siyasi, hukuk, eğitim, kültür ve toplumsal inkılaplar.',
    target: 40,
    order: 1,
  ),
  'hist-independence': _Topic(
    categoryId: kHistoryCategoryId,
    lesson: 'KPSS Tarih',
    name: 'Kurtuluş Savaşı',
    content: 'Mondros, Sevr, TBMM, cepheler, antlaşmalar ve Lozan.',
    target: 40,
    order: 2,
  ),
  'hist-ottoman': _Topic(
    categoryId: kHistoryCategoryId,
    lesson: 'KPSS Tarih',
    name: 'Osmanlı Devleti',
    content: 'Kuruluş, yükselme, duraklama, gerileme ve ıslahatlar.',
    target: 35,
    order: 3,
  ),
  'hist-turkish': _Topic(
    categoryId: kHistoryCategoryId,
    lesson: 'KPSS Tarih',
    name: 'İslamiyet Öncesi ve Türk-İslam Devletleri',
    content: 'İlk Türk devletleri, kültür-medeniyet ve Türk-İslam devletleri.',
    target: 30,
    order: 4,
  ),
  'hist-republic': _Topic(
    categoryId: kHistoryCategoryId,
    lesson: 'KPSS Tarih',
    name: 'Cumhuriyet Dönemi',
    content: 'Cumhuriyet dönemi iç ve dış politika gelişmeleri.',
    target: 30,
    order: 5,
  ),
  'geo-physical': _Topic(
    categoryId: kGeographyCategoryId,
    lesson: 'KPSS Coğrafya',
    name: 'Türkiye’nin Fiziki Özellikleri',
    content: 'Yer şekilleri, iklim, bitki örtüsü, akarsular ve toprak.',
    target: 35,
    order: 1,
  ),
  'geo-human': _Topic(
    categoryId: kGeographyCategoryId,
    lesson: 'KPSS Coğrafya',
    name: 'Beşeri Coğrafya',
    content: 'Nüfus, yerleşme, göç ve nüfus politikaları.',
    target: 30,
    order: 2,
  ),
  'geo-economic': _Topic(
    categoryId: kGeographyCategoryId,
    lesson: 'KPSS Coğrafya',
    name: 'Ekonomik Coğrafya',
    content: 'Tarım, hayvancılık, sanayi, enerji, maden ve ulaşım.',
    target: 30,
    order: 3,
  ),
  'civic-constitution': _Topic(
    categoryId: kCitizenshipCategoryId,
    lesson: 'KPSS Vatandaşlık',
    name: '1982 Anayasası',
    content:
        'Anayasanın temel ilkeleri, başlangıç hükümleri ve temel maddeler.',
    target: 30,
    order: 1,
  ),
  'civic-rights': _Topic(
    categoryId: kCitizenshipCategoryId,
    lesson: 'KPSS Vatandaşlık',
    name: 'Temel Hak ve Hürriyetler',
    content: 'Kişi hakları, sosyal-ekonomik haklar ve siyasi haklar.',
    target: 25,
    order: 2,
  ),
  'civic-organs': _Topic(
    categoryId: kCitizenshipCategoryId,
    lesson: 'KPSS Vatandaşlık',
    name: 'Devlet Organları',
    content: 'TBMM, yürütme, Cumhurbaşkanlığı ve yargı organları.',
    target: 25,
    order: 3,
  ),
  'current-events': _Topic(
    categoryId: kCurrentCategoryId,
    lesson: 'KPSS Güncel',
    name: 'Siyasi ve Ekonomik Gelişmeler',
    content: 'Son 1-2 yılın Türkiye ve dünya gündemindeki önemli gelişmeleri.',
    target: 20,
    order: 1,
  ),
  'current-science': _Topic(
    categoryId: kCurrentCategoryId,
    lesson: 'KPSS Güncel',
    name: 'Bilim, Teknoloji, Spor ve Çevre',
    content: 'Önemli bilim-teknoloji, spor, kültür ve çevre gelişmeleri.',
    target: 20,
    order: 2,
  ),
  'mock-full': _Topic(
    categoryId: kMockCategoryId,
    lesson: 'KPSS Deneme',
    name: 'Tam Deneme',
    content: '120 soruluk tam denemeyi süre tutarak çöz.',
    target: 120,
    order: 1,
  ),
  'mock-branch': _Topic(
    categoryId: kMockCategoryId,
    lesson: 'KPSS Deneme',
    name: 'Branş Denemeleri',
    content: 'Öncelikli derslerden süreli branş denemeleri çöz.',
    target: 60,
    order: 2,
  ),
  'mock-analysis': _Topic(
    categoryId: kMockCategoryId,
    lesson: 'KPSS Deneme',
    name: 'Yanlış Analizi',
    content: 'Yanlış ve boş soruları konu bazında ayırıp eksiklerini belirle.',
    target: 30,
    order: 3,
  ),
};

List<TaskItem> initialTasks() {
  final schedule = <int, List<String>>{
    1: ['tr-paragraph', 'math-percent'],
    2: ['tr-grammar', 'hist-ataturk'],
    3: ['math-ratio', 'geo-physical'],
    4: ['tr-sentence', 'math-ratio'],
    5: ['hist-independence', 'current-events'],
    6: ['math-problems', 'geo-physical'],
    7: ['mock-full', 'mock-analysis'],
    8: ['tr-paragraph', 'tr-expression'],
    9: ['math-percent', 'hist-independence'],
    10: ['geo-human', 'civic-constitution'],
    11: ['tr-paragraph', 'math-geometry'],
    12: ['hist-ottoman', 'hist-ataturk'],
    13: ['math-logic', 'current-events', 'mock-analysis'],
    14: ['mock-full', 'mock-analysis'],
  };

  _appendDays(
    schedule,
    startDay: 15,
    topicKeys: const [
      'tr-word',
      'math-basics',
      'hist-turkish',
      'geo-economic',
      'tr-logic',
      'civic-rights',
      'math-problems',
      'hist-republic',
      'current-science',
      'tr-sentence',
      'math-ratio',
      'hist-ottoman',
      'geo-human',
      'civic-organs',
      'tr-grammar',
      'math-geometry',
    ],
  );
  _appendDays(
    schedule,
    startDay: 31,
    topicKeys: const [
      'tr-paragraph',
      'math-percent',
      'hist-ataturk',
      'hist-independence',
      'tr-word',
      'math-basics',
      'geo-physical',
      'tr-sentence',
      'math-problems',
      'hist-ottoman',
      'tr-grammar',
      'math-ratio',
      'geo-human',
      'civic-constitution',
      'tr-paragraph',
      'math-percent',
      'hist-ataturk',
      'tr-expression',
      'math-geometry',
      'hist-independence',
      'geo-economic',
      'civic-rights',
      'tr-logic',
      'math-logic',
      'current-events',
    ],
  );
  _appendDays(
    schedule,
    startDay: 56,
    topicKeys: const [
      'mock-full',
      'mock-analysis',
      'tr-paragraph',
      'math-percent',
      'mock-branch',
      'hist-ataturk',
      'hist-independence',
      'mock-full',
      'mock-analysis',
      'geo-physical',
      'civic-constitution',
      'mock-branch',
      'tr-grammar',
      'math-problems',
      'mock-full',
    ],
  );
  _appendDays(
    schedule,
    startDay: 71,
    topicKeys: const [
      'mock-analysis',
      'tr-paragraph',
      'math-percent',
      'hist-ataturk',
      'hist-independence',
      'geo-physical',
      'civic-constitution',
      'current-events',
      'mock-full',
      'mock-analysis',
    ],
  );

  final tasks = <TaskItem>[];
  var sequence = 0;
  for (var day = 1; day <= 80; day++) {
    final topicKeys = schedule[day]!;
    for (var session = 0; session < topicKeys.length; session++) {
      final topic = _topics[topicKeys[session]]!;
      tasks.add(
        TaskItem(
          id: 'seed-study-day-$day-session-${session + 1}',
          title: '${topic.lesson} - ${topic.name}',
          description: _description(topic),
          categoryId: topic.categoryId,
          priority: _priorityFor(topic.categoryId),
          topicOrder: topic.order,
          completionGroup: topicKeys[session],
          planDay: day,
          studyPhase: _phaseFor(day),
          createdAt: DateTime(
            2026,
            7,
            16,
            8,
          ).add(Duration(minutes: sequence++)),
          dueDate: DateTime(2026, 7, 15, 18).add(Duration(days: day)),
          isCompleted: false,
        ),
      );
    }
  }
  return tasks;
}

List<TaskItem> initialDgsTasks() {
  const quantitativeTopics = <({String name, String content})>[
    (name: 'Temel Kavramlar', content: 'Sayı kümeleri ve temel işlem bilgisi.'),
    (name: 'Sayı Basamakları', content: 'Basamak değeri ve sayı çözümleme.'),
    (name: 'Bölme ve Bölünebilme', content: 'Bölünebilme kuralları ve kalan.'),
    (name: 'EBOB ve EKOK', content: 'Ortak bölen ve ortak kat problemleri.'),
    (name: 'Rasyonel Sayılar', content: 'Kesirlerde işlemler ve sıralama.'),
    (name: 'Ondalıklı Sayılar', content: 'Ondalık gösterim ve işlemler.'),
    (
      name: 'Basit Eşitsizlikler',
      content: 'Eşitsizlik çözümü ve sayı doğrusu.',
    ),
    (
      name: 'Mutlak Değer',
      content: 'Mutlak değer denklemleri ve eşitsizlikleri.',
    ),
    (name: 'Üslü Sayılar', content: 'Üslü ifadeler ve işlem kuralları.'),
    (
      name: 'Köklü Sayılar',
      content: 'Köklü ifadelerde sadeleştirme ve işlemler.',
    ),
    (name: 'Çarpanlara Ayırma', content: 'Özdeşlikler ve çarpanlara ayırma.'),
    (name: 'Denklemler', content: 'Birinci dereceden denklem çözümü.'),
    (name: 'Oran ve Orantı', content: 'Doğru-ters orantı ve oran problemleri.'),
    (
      name: 'Sayı Problemleri',
      content: 'Sayılar ve basamaklarla ilgili problemler.',
    ),
    (name: 'Kesir Problemleri', content: 'Kesir ve parça-bütün problemleri.'),
    (name: 'Yaş Problemleri', content: 'Geçmiş ve gelecek yaş ilişkileri.'),
    (name: 'Yüzde Problemleri', content: 'Yüzde, kâr-zarar ve indirim.'),
    (name: 'Karışım Problemleri', content: 'Karışım oranı ve madde miktarı.'),
    (name: 'Hareket Problemleri', content: 'Hız, yol ve zaman ilişkileri.'),
    (
      name: 'İşçi ve Havuz Problemleri',
      content: 'İş yapma hızları ve ortak çalışma.',
    ),
    (name: 'Kümeler', content: 'Küme işlemleri ve Venn şemaları.'),
    (name: 'Fonksiyonlar', content: 'Fonksiyon tanımı, değer ve bileşke.'),
    (name: 'Permütasyon', content: 'Sıralama ve diziliş problemleri.'),
    (name: 'Kombinasyon', content: 'Seçim ve grup oluşturma problemleri.'),
    (name: 'Olasılık', content: 'Basit olasılık ve durum sayma.'),
    (name: 'Sayısal Mantık', content: 'Tablo kurma, sıralama ve çıkarım.'),
    (
      name: 'Tablo ve Grafik Yorumlama',
      content: 'Veri, tablo ve grafik analizi.',
    ),
    (name: 'Doğruda Açılar', content: 'Açı ilişkileri ve paralel doğrular.'),
    (name: 'Üçgenler', content: 'Üçgende açı, kenar, alan ve benzerlik.'),
    (
      name: 'Dörtgenler ve Çokgenler',
      content: 'Dörtgen ve çokgen özellikleri.',
    ),
    (name: 'Çember ve Daire', content: 'Çemberde açı, uzunluk ve daire alanı.'),
    (name: 'Analitik Geometri', content: 'Nokta, doğru ve koordinat düzlemi.'),
  ];
  const verbalTopics = <({String name, String content})>[
    (name: 'Sözcükte Anlam', content: 'Sözcük ve söz öbeklerinde anlam.'),
    (name: 'Cümlede Anlam', content: 'Cümle yorumu ve anlam ilişkileri.'),
    (
      name: 'Cümle Tamamlama',
      content: 'Anlam bütünlüğüne uygun cümle tamamlama.',
    ),
    (name: 'Kesin Yargı', content: 'Verilen cümleden kesin çıkarım yapma.'),
    (
      name: 'Paragrafta Ana Düşünce',
      content: 'Paragrafın ana düşüncesini bulma.',
    ),
    (
      name: 'Paragrafta Yardımcı Düşünce',
      content: 'Destekleyici düşünceleri belirleme.',
    ),
    (
      name: 'Paragrafın Konusu ve Başlığı',
      content: 'Konu ve uygun başlık seçimi.',
    ),
    (name: 'Paragraf Yapısı', content: 'Giriş, gelişme ve sonuç düzeni.'),
    (
      name: 'Paragraf Tamamlama',
      content: 'Paragrafın eksik bölümünü tamamlama.',
    ),
    (
      name: 'Paragraf Sıralama',
      content: 'Cümleleri anlam akışına göre sıralama.',
    ),
    (
      name: 'Anlatım Teknikleri',
      content: 'Açıklama, tartışma, betimleme ve öyküleme.',
    ),
    (
      name: 'Düşünceyi Geliştirme Yolları',
      content: 'Örnekleme, tanımlama ve karşılaştırma.',
    ),
    (
      name: 'Anlatım Bozuklukları',
      content: 'Anlam ve yapı kaynaklı anlatım bozuklukları.',
    ),
    (
      name: 'Sözel Mantık - Sıralama',
      content: 'Kişi ve nesneleri koşullara göre sıralama.',
    ),
    (
      name: 'Sözel Mantık - Gruplama',
      content: 'Verileri gruplara ayırma ve eşleştirme.',
    ),
    (
      name: 'Sözel Mantık - Yerleştirme',
      content: 'Tablo üzerinde konum ve yerleştirme.',
    ),
  ];

  final tasks = <TaskItem>[];
  var sequence = 0;
  for (final entry in [
    (
      categoryId: kDgsQuantitativeCategoryId,
      lesson: 'DGS Sayısal',
      topics: quantitativeTopics,
    ),
    (
      categoryId: kDgsVerbalCategoryId,
      lesson: 'DGS Sözel',
      topics: verbalTopics,
    ),
  ]) {
    for (var index = 0; index < entry.topics.length; index++) {
      final topic = entry.topics[index];
      tasks.add(
        TaskItem(
          id: 'seed-dgs-${entry.categoryId}-$index',
          title: '${entry.lesson} - ${topic.name}',
          description:
              '• Ne çalışılacak: ${topic.content}\n'
              '• Nereden çalışılacak: YouTube + ÖSYM çıkmış sorular\n'
              '• Nasıl çalışılacak: Konuyu izle → konu testi çöz → yanlışları not al\n'
              '• Hedef: 30 soru',
          categoryId: entry.categoryId,
          priority: TaskPriority.medium,
          topicOrder: index + 1,
          completionGroup: _dgsCompletionGroup(
            entry.categoryId,
            index,
            topic.name,
          ),
          studyPhase: StudyPhase.foundation,
          createdAt: DateTime(
            2026,
            7,
            16,
            9,
          ).add(Duration(minutes: sequence++)),
          isCompleted: false,
        ),
      );
    }
  }
  return tasks;
}

String _dgsCompletionGroup(String categoryId, int index, String name) {
  if (categoryId == kDgsQuantitativeCategoryId) {
    if (name == 'Temel Kavramlar' ||
        name == 'Bölme ve Bölünebilme' ||
        name == 'EBOB ve EKOK') {
      return 'math-basics';
    }
    if (name == 'Oran ve Orantı' || name == 'Denklemler') {
      return 'math-ratio';
    }
    if (name == 'Yüzde Problemleri') return 'math-percent';
    if (name.contains('Problemleri')) return 'math-problems';
    if (name == 'Sayısal Mantık' || name == 'Tablo ve Grafik Yorumlama') {
      return 'math-logic';
    }
    if (name == 'Doğruda Açılar' ||
        name == 'Üçgenler' ||
        name == 'Dörtgenler ve Çokgenler' ||
        name == 'Çember ve Daire' ||
        name == 'Analitik Geometri') {
      return 'math-geometry';
    }
    return 'dgs-quantitative-$index';
  }

  if (name == 'Sözcükte Anlam') return 'tr-word';
  if (name == 'Cümlede Anlam' ||
      name == 'Cümle Tamamlama' ||
      name == 'Kesin Yargı') {
    return 'tr-sentence';
  }
  if (name.startsWith('Paragraf')) return 'tr-paragraph';
  if (name == 'Anlatım Bozuklukları') return 'tr-expression';
  if (name.startsWith('Sözel Mantık')) return 'tr-logic';
  return 'dgs-verbal-$index';
}

void _appendDays(
  Map<int, List<String>> schedule, {
  required int startDay,
  required List<String> topicKeys,
}) {
  for (var index = 0; index < topicKeys.length; index++) {
    schedule[startDay + index] = [topicKeys[index]];
  }
}

String _description(_Topic topic) {
  return '• Ne çalışılacak: ${topic.content}\n'
      '• Nereden çalışılacak: YouTube + ÖSYM eski sorular\n'
      '• Nasıl çalışılacak: Video izle → 30-40 soru çöz → yanlışları not al\n'
      '• Hedef: ${topic.target} soru';
}

TaskPriority _priorityFor(String categoryId) {
  if (categoryId == kTurkishCategoryId ||
      categoryId == kMathCategoryId ||
      categoryId == kHistoryCategoryId ||
      categoryId == kMockCategoryId) {
    return TaskPriority.high;
  }
  return TaskPriority.medium;
}

StudyPhase _phaseFor(int day) {
  if (day <= 30) return StudyPhase.foundation;
  if (day <= 55) return StudyPhase.intensive;
  if (day <= 70) return StudyPhase.mockExam;
  return StudyPhase.finalReview;
}
