import '../models/study_resource.dart';
import '../models/task_item.dart';
import 'initial_data.dart';

StudyResource studyResourceFor(TaskItem task) {
  final topic = task.title.split(' - ').last;
  final lesson = task.title.split(' - ').first;
  final videoTeacher = switch (task.categoryId) {
    kHistoryCategoryId => 'Ramazan Yetgin',
    kGeographyCategoryId => 'Bayram Meral',
    _ => 'Benim Hocam',
  };
  final videoQuery = Uri.https('www.youtube.com', '/results', {
    'search_query': '2026 $lesson $topic konu anlatımı $videoTeacher',
  }).toString();

  final testUrl = switch (task.categoryId) {
    kTurkishCategoryId when task.completionGroup == 'tr-paragraph' =>
      'https://sinavcoz.com.tr/ags-kpss/genel-yetenek-kultur/turkce/'
          'kpss-turkce-paragraf-sorulari-4',
    kTurkishCategoryId => 'https://sinavtime.com/turkce',
    kMathCategoryId => 'https://sinavtime.com/matematik',
    kHistoryCategoryId => 'https://sinavtime.com/kpss-tarih-testleri',
    kGeographyCategoryId => 'https://sinavtime.com/kpss-cografya-testleri',
    kCitizenshipCategoryId => 'https://sinavtime.com/vatandaslik',
    kCurrentCategoryId =>
      'https://sinavtime.com/2025-kpss-guncel-bilgiler-pdf/',
    kMockCategoryId => 'https://sinavtime.com/kpss-deneme-coz',
    kDgsQuantitativeCategoryId => 'https://sinavtime.com/matematik',
    kDgsVerbalCategoryId => 'https://sinavtime.com/turkce',
    _ => 'https://sinavtime.com/',
  };

  return StudyResource(
    videoTitle: '$topic video anlatımı',
    videoUrl: videoQuery,
    testTitle: '$topic konu testi',
    testUrl: testUrl,
  );
}
