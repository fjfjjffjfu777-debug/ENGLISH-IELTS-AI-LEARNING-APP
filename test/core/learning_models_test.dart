import 'package:flutter_test/flutter_test.dart';
import 'package:ielts_master_ai/core/data/course_catalog.dart';
import 'package:ielts_master_ai/core/models/learning_models.dart';

void main() {
  group('Course catalog', () {
    test('contains all seven CEFR stages in order', () {
      expect(CourseCatalog.levels.map((level) => level.code).toList(), [
        'Pre-A1',
        'A1',
        'A2',
        'B1',
        'B2',
        'C1',
        'C2',
      ]);
    });

    test('every stage has original lessons and a final exam', () {
      for (final level in CourseCatalog.levels) {
        expect(level.lessons, isNotEmpty, reason: '${level.code} has no lessons');
        expect(level.finalExam, isNotEmpty, reason: '${level.code} has no final exam');
        for (final lesson in level.lessons) {
          expect(lesson.question.options, isNotEmpty);
          expect(lesson.question.correctIndex, inInclusiveRange(0, lesson.question.options.length - 1));
        }
      }
    });

    test('all published exercise options have an in-range answer', () {
      for (final question in [
        ...CourseCatalog.readingQuestions,
        ...CourseCatalog.generalReadingQuestions,
        ...CourseCatalog.listeningQuestions,
      ]) {
        expect(question.options, isNotEmpty);
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
      }
    });
  });

  group('Spaced repetition', () {
    final today = DateTime(2026, 12, 11);

    test('a missed word returns tomorrow', () {
      final progress = const ReviewProgress().reviewed(remembered: false, now: today);
      expect(progress.repetitions, 0);
      expect(progress.intervalDays, 1);
      expect(progress.nextReview, today.add(const Duration(days: 1)));
      expect(progress.mastered, isFalse);
    });

    test('remembered words receive increasing intervals and mastery', () {
      var progress = const ReviewProgress();
      progress = progress.reviewed(remembered: true, now: today);
      expect(progress.intervalDays, 1);
      progress = progress.reviewed(remembered: true, now: today);
      expect(progress.intervalDays, 3);
      progress = progress.reviewed(remembered: true, now: today);
      expect(progress.intervalDays, 7);
      progress = progress.reviewed(remembered: true, now: today);
      expect(progress.intervalDays, 14);
      expect(progress.mastered, isTrue);
    });

    test('review progress can be serialized without losing its schedule', () {
      final progress = const ReviewProgress().reviewed(remembered: true, now: today);
      final restored = ReviewProgress.fromJson(progress.toJson());
      expect(restored.repetitions, progress.repetitions);
      expect(restored.intervalDays, progress.intervalDays);
      expect(restored.nextReview, progress.nextReview);
    });
  });
}
