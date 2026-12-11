class LessonQuestion {
  const LessonQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.levelCode,
    required this.title,
    required this.subtitle,
    required this.minutes,
    required this.focus,
    required this.body,
    required this.examples,
    required this.words,
    required this.question,
  });

  final String id;
  final String levelCode;
  final String title;
  final String subtitle;
  final int minutes;
  final String focus;
  final String body;
  final List<String> examples;
  final List<String> words;
  final LessonQuestion question;
}

class CourseLevel {
  const CourseLevel({
    required this.code,
    required this.title,
    required this.tagline,
    required this.description,
    required this.estimatedHours,
    required this.lessons,
    required this.finalExam,
  });

  final String code;
  final String title;
  final String tagline;
  final String description;
  final int estimatedHours;
  final List<Lesson> lessons;
  final List<LessonQuestion> finalExam;
}

class VocabularyWord {
  const VocabularyWord({
    required this.id,
    required this.english,
    required this.uzbek,
    required this.pronunciation,
    required this.example,
    required this.levelCode,
    this.synonyms = const [],
    this.antonyms = const [],
  });

  final String id;
  final String english;
  final String uzbek;
  final String pronunciation;
  final String example;
  final String levelCode;
  final List<String> synonyms;
  final List<String> antonyms;
}

class PracticeQuestion {
  const PracticeQuestion({
    required this.kind,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String kind;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class LearningHistoryEntry {
  const LearningHistoryEntry({
    required this.title,
    required this.detail,
    required this.occurredAt,
  });

  final String title;
  final String detail;
  final DateTime occurredAt;

  Map<String, String> toJson() => {
        'title': title,
        'detail': detail,
        'occurredAt': occurredAt.toIso8601String(),
      };

  factory LearningHistoryEntry.fromJson(Map<String, dynamic> json) =>
      LearningHistoryEntry(
        title: json['title'] as String? ?? 'O‘quv faoliyati',
        detail: json['detail'] as String? ?? '',
        occurredAt: DateTime.tryParse(json['occurredAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

class ReviewProgress {
  const ReviewProgress({
    this.repetitions = 0,
    this.intervalDays = 0,
    this.nextReview,
    this.mastered = false,
  });

  final int repetitions;
  final int intervalDays;
  final DateTime? nextReview;
  final bool mastered;

  ReviewProgress reviewed({required bool remembered, DateTime? now}) {
    final today = now ?? DateTime.now();
    if (!remembered) {
      return ReviewProgress(
        repetitions: 0,
        intervalDays: 1,
        nextReview: today.add(const Duration(days: 1)),
        mastered: false,
      );
    }

    final nextRepetitions = repetitions + 1;
    final nextInterval = switch (nextRepetitions) {
      1 => 1,
      2 => 3,
      3 => 7,
      4 => 14,
      _ => 30,
    };
    return ReviewProgress(
      repetitions: nextRepetitions,
      intervalDays: nextInterval,
      nextReview: today.add(Duration(days: nextInterval)),
      mastered: nextRepetitions >= 4,
    );
  }

  Map<String, Object?> toJson() => {
        'repetitions': repetitions,
        'intervalDays': intervalDays,
        'nextReview': nextReview?.toIso8601String(),
        'mastered': mastered,
      };

  factory ReviewProgress.fromJson(Map<String, Object?> json) {
    return ReviewProgress(
      repetitions: (json['repetitions'] as num?)?.toInt() ?? 0,
      intervalDays: (json['intervalDays'] as num?)?.toInt() ?? 0,
      nextReview: json['nextReview'] is String
          ? DateTime.tryParse(json['nextReview']! as String)
          : null,
      mastered: json['mastered'] as bool? ?? false,
    );
  }
}
