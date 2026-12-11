import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/course_catalog.dart';
import '../models/learning_models.dart';
import '../services/ai_service.dart';
import '../services/supabase_service.dart';

class AppState extends ChangeNotifier {
  AppState({SupabaseService? backend}) : supabase = backend ?? SupabaseService() {
    ai = AiService(supabase: supabase);
  }

  final SupabaseService supabase;
  late final AiService ai;
  SharedPreferences? _preferences;

  bool isReady = false;
  bool onboardingComplete = false;
  bool isBusy = false;
  String? statusMessage;
  String displayName = 'Do‘st';
  String targetBand = '7.0';
  ThemeMode themeMode = ThemeMode.light;
  int unlockedLevel = 0;
  int xp = 0;
  int streakDays = 0;
  int dailyGoalMinutes = 20;
  int studyMinutesToday = 0;
  int xpEarnedToday = 0;
  String _activityDate = '';
  String _activityWeek = '';
  List<int> weeklyStudyMinutes = List<int>.filled(7, 0);
  Set<String> completedLessons = {};
  Set<String> favoriteWords = {};
  Map<String, ReviewProgress> reviewProgress = {};
  List<LearningHistoryEntry> studyHistory = [];
  bool leaderboardOptIn = false;
  List<Map<String, dynamic>> leaderboardEntries = [];

  bool get isSignedIn => supabase.isSignedIn;
  String? get accountEmail => supabase.email;
  CourseLevel get currentLevel => CourseCatalog.levels[
      unlockedLevel.clamp(0, CourseCatalog.levels.length - 1).toInt()];
  int get currentLevelLessonCount => currentLevel.lessons.length;
  int get currentLevelCompletedLessons =>
      currentLevel.lessons.where((lesson) => completedLessons.contains(lesson.id)).length;
  double get currentLevelProgress => currentLevelLessonCount == 0
      ? 0
      : currentLevelCompletedLessons / currentLevelLessonCount;
  int get totalCompletedLessons => completedLessons.length;
  int get masteredWordCount => reviewProgress.values.where((item) => item.mastered).length;
  int get favoriteWordCount => favoriteWords.length;
  double get dailyGoalProgress =>
      (studyMinutesToday / dailyGoalMinutes).clamp(0.0, 1.0).toDouble();
  bool get canUseOnlineAi => ai.canUseOnline;

  List<VocabularyWord> get todayWords {
    const words = CourseCatalog.words;
    if (words.isEmpty) return const [];
    final offset = (DateTime.now().dayOfYear * 3) % words.length;
    return List<VocabularyWord>.generate(
      5,
      (index) => words[(offset + index) % words.length],
    );
  }

  List<VocabularyWord> get dueWords {
    final now = DateTime.now();
    return CourseCatalog.words.where((word) {
      final progress = reviewProgress[word.id];
      return progress == null ||
          progress.nextReview == null ||
          !progress.nextReview!.isAfter(now);
    }).toList();
  }

  Future<void> initialize() async {
    try {
      _preferences = await SharedPreferences.getInstance();
      final prefs = _preferences!;
      displayName = prefs.getString('display_name') ?? 'Do‘st';
      targetBand = prefs.getString('target_band') ?? '7.0';
      onboardingComplete = prefs.getBool('onboarding_complete') ?? false;
      unlockedLevel = (prefs.getInt('unlocked_level') ?? 0)
          .clamp(0, CourseCatalog.levels.length - 1)
          .toInt();
      xp = prefs.getInt('xp') ?? 0;
      streakDays = prefs.getInt('streak_days') ?? 0;
      dailyGoalMinutes = prefs.getInt('daily_goal_minutes') ?? 20;
      themeMode = prefs.getString('theme_mode') == 'dark'
          ? ThemeMode.dark
          : ThemeMode.light;
      completedLessons = (prefs.getStringList('completed_lessons') ?? []).toSet();
      favoriteWords = (prefs.getStringList('favorite_words') ?? []).toSet();
      leaderboardOptIn = prefs.getBool('leaderboard_opt_in') ?? false;
      final savedDate = prefs.getString('activity_date') ?? '';
      _activityDate = savedDate;
      _activityWeek = prefs.getString('activity_week') ??
          _weekKey(_dateKey(DateTime.now()));
      studyMinutesToday = savedDate == _dateKey(DateTime.now())
          ? prefs.getInt('study_minutes_today') ?? 0
          : 0;
      xpEarnedToday = savedDate == _dateKey(DateTime.now())
          ? prefs.getInt('xp_earned_today') ?? 0
          : 0;
      weeklyStudyMinutes = _readWeek(prefs.getString('weekly_minutes'));
      _readReviewProgress(prefs.getString('review_progress'));
      _readStudyHistory(prefs.getString('learning_history'));
      await supabase.restoreSession();
      if (supabase.isSignedIn) {
        await _loadRemoteProgress();
      }
      await _loadLeaderboard();
    } catch (_) {
      // The core lessons remain available offline if local storage is unavailable.
    } finally {
      isReady = true;
      notifyListeners();
    }
  }

  bool isLevelUnlocked(int index) => index <= unlockedLevel;

  bool isLevelReadyForExam(CourseLevel level) =>
      level.lessons.every((lesson) => completedLessons.contains(lesson.id));

  Future<void> finishOnboarding({String? name, String? goal}) async {
    if (name != null && name.trim().isNotEmpty) displayName = name.trim();
    if (goal != null && goal.isNotEmpty) targetBand = goal;
    onboardingComplete = true;
    await _persist();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    await _persist();
    notifyListeners();
  }

  Future<void> setTargetBand(String band) async {
    targetBand = band;
    await _persist();
    notifyListeners();
  }

  Future<void> setDailyGoal(int minutes) async {
    dailyGoalMinutes = minutes.clamp(10, 90).toInt();
    await _persist();
    if (isSignedIn) unawaited(_syncRemoteProgress());
    notifyListeners();
  }

  Future<bool> setLeaderboardOptIn(bool value) async {
    if (!isSignedIn) return false;
    leaderboardOptIn = value;
    await _persist();
    try {
      await supabase.syncLeaderboard(
        displayName: displayName,
        levelCode: currentLevel.code,
        xp: xp,
        optedIn: value,
      );
      await _loadLeaderboard();
    } catch (_) {
      // Keep the preference locally; the next progress sync retries it.
    }
    notifyListeners();
    return true;
  }

  Future<void> refreshLeaderboard() => _loadLeaderboard();

  Future<AuthOutcome> signIn(String email, String password) async {
    isBusy = true;
    statusMessage = null;
    notifyListeners();
    try {
      final result = await supabase.signIn(email: email, password: password);
      final name = result.email?.split('@').first;
      if (name != null && name.isNotEmpty && displayName == 'Do‘st') {
        displayName = name;
      }
      await _loadRemoteProgress();
      await _syncRemoteProgress();
      await _loadLeaderboard();
      await _persist();
      statusMessage = result.message;
      return result;
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<AuthOutcome> signUp(String name, String email, String password) async {
    isBusy = true;
    statusMessage = null;
    notifyListeners();
    try {
      final result = await supabase.signUp(
        name: name,
        email: email,
        password: password,
      );
      displayName = name.trim().isEmpty ? 'Do‘st' : name.trim();
      statusMessage = result.message;
      if (result.signedIn) await _syncRemoteProgress();
      await _persist();
      return result;
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<Uri> googleSignInUri() => supabase.googleOAuthUri();

  Future<void> handleAuthCallback(Uri uri) async {
    final signedIn = await supabase.handleOAuthCallback(uri);
    if (signedIn) {
      final name = supabase.email?.split('@').first;
      if (name != null && name.isNotEmpty && displayName == 'Do‘st') {
        displayName = name;
      }
      await _loadRemoteProgress();
      await _syncRemoteProgress();
      await _loadLeaderboard();
      statusMessage = 'Google orqali muvaffaqiyatli kirdingiz.';
      await _persist();
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await supabase.signOut();
    statusMessage = 'Hisobdan chiqdingiz. O‘quv ma’lumotlari qurilmada saqlanadi.';
    notifyListeners();
  }

  Future<void> completeLesson(Lesson lesson) async {
    if (completedLessons.contains(lesson.id)) return;
    completedLessons.add(lesson.id);
    _markStudyActivity(lesson.minutes);
    xp += 25;
    xpEarnedToday += 25;
    _addStudyHistory('Dars yakunlandi', '${lesson.levelCode} · ${lesson.title}');
    await _persist();
    if (isSignedIn) unawaited(_syncRemoteProgress());
    notifyListeners();
  }

  Future<bool> completeLevelExam(CourseLevel level, int score, int total) async {
    final percentage = total == 0 ? 0 : (score * 100 / total).round();
    if (!isLevelReadyForExam(level) || percentage < 80) {
      _markStudyActivity(8);
      _addStudyHistory('Yakuniy imtihon', '${level.code} · $score/$total · 80% kerak');
      await _persist();
      if (isSignedIn) {
        unawaited(supabase.saveTestResult(
          testType: '${level.code} final exam',
          score: score,
          total: total,
          details: {'percentage': percentage, 'passed': false},
        ));
        unawaited(_syncRemoteProgress());
      }
      notifyListeners();
      return false;
    }
    final levelIndex = CourseCatalog.levels.indexOf(level);
    if (levelIndex >= 0 && levelIndex < CourseCatalog.levels.length - 1) {
      unlockedLevel = (levelIndex + 1).clamp(0, CourseCatalog.levels.length - 1).toInt();
    }
    _markStudyActivity(15);
    xp += 100;
    xpEarnedToday += 100;
    _addStudyHistory('Yakuniy imtihon muvaffaqiyatli', '${level.code} · $score/$total · $percentage%');
    await _persist();
    if (isSignedIn) {
      unawaited(_syncRemoteProgress());
      unawaited(supabase.saveTestResult(
        testType: '${level.code} final exam',
        score: score,
        total: total,
        details: {'percentage': percentage, 'passed': true},
      ));
    }
    notifyListeners();
    return true;
  }

  Future<void> toggleFavorite(VocabularyWord word) async {
    final isFavorite = favoriteWords.contains(word.id);
    if (isFavorite) {
      favoriteWords.remove(word.id);
    } else {
      favoriteWords.add(word.id);
    }
    await _persist();
    final progress = reviewProgress[word.id] ?? const ReviewProgress();
    if (isSignedIn) {
      unawaited(supabase.syncVocabulary(
        wordId: word.id,
        repetitions: progress.repetitions,
        intervalDays: progress.intervalDays,
        nextReview: progress.nextReview,
        favorite: !isFavorite,
        mastered: progress.mastered,
      ));
    }
    notifyListeners();
  }

  Future<void> reviewWord(VocabularyWord word, {required bool remembered}) async {
    final current = reviewProgress[word.id] ?? const ReviewProgress();
    final updated = current.reviewed(remembered: remembered);
    reviewProgress[word.id] = updated;
    _markStudyActivity(1);
    final earned = remembered ? 5 : 2;
    xp += earned;
    xpEarnedToday += earned;
    await _persist();
    if (isSignedIn) {
      unawaited(supabase.syncVocabulary(
        wordId: word.id,
        repetitions: updated.repetitions,
        intervalDays: updated.intervalDays,
        nextReview: updated.nextReview,
        favorite: favoriteWords.contains(word.id),
        mastered: updated.mastered,
      ));
      unawaited(_syncRemoteProgress());
    }
    notifyListeners();
  }

  Future<AiReply> askAi({
    required String message,
    List<Map<String, String>> history = const [],
    String focus = 'tutor',
  }) => ai.ask(
        message: message,
        level: currentLevel.code,
        history: history,
        focus: focus,
      );

  Future<AiReply> evaluateWriting({
    required String prompt,
    required String responseText,
    required String taskType,
  }) async {
    final reply = await ai.ask(
      message: 'Task: $prompt\n\nLearner response:\n$responseText',
      level: currentLevel.code,
      focus: 'ielts_writing_$taskType',
    );
    if (isSignedIn) {
      unawaited(supabase.saveWriting(
        taskType: taskType,
        prompt: prompt,
        responseText: responseText,
        feedback: reply.text,
      ));
    }
    return reply;
  }

  Future<AiReply> evaluateSpeaking({
    required String prompt,
    required String transcript,
  }) async {
    final reply = await ai.ask(
      message: 'IELTS Speaking savoli: $prompt\n\nO‘quvchi javobi: $transcript',
      level: currentLevel.code,
      focus: 'ielts_speaking',
    );
    if (isSignedIn) {
      unawaited(supabase.saveSpeaking(
        prompt: prompt,
        transcript: transcript,
        feedback: reply.text,
      ));
    }
    return reply;
  }

  Future<void> recordPracticeResult({
    required String testType,
    required int score,
    required int total,
    required int minutes,
  }) async {
    _markStudyActivity(minutes);
    final earned = score * 5;
    xp += earned;
    xpEarnedToday += earned;
    _addStudyHistory(testType, '$score/$total to‘g‘ri');
    await _persist();
    if (isSignedIn) {
      unawaited(supabase.saveTestResult(
        testType: testType,
        score: score,
        total: total,
        details: {'percentage': total == 0 ? 0 : (score * 100 / total).round()},
      ));
      unawaited(_syncRemoteProgress());
    }
    notifyListeners();
  }

  Future<void> _loadLeaderboard() async {
    try {
      leaderboardEntries = await supabase.fetchLeaderboard();
    } catch (_) {
      leaderboardEntries = [];
    }
  }

  Future<void> _loadRemoteProgress() async {
    try {
      final remote = await supabase.fetchProgress();
      if (remote == null) return;
      final remoteLevel = (remote['unlocked_level'] as num?)
          ?.toInt()
          .clamp(0, CourseCatalog.levels.length - 1)
          .toInt();
      if (remoteLevel != null && remoteLevel > unlockedLevel) {
        unlockedLevel = remoteLevel;
      }
      final remoteXp = (remote['xp'] as num?)?.toInt();
      if (remoteXp != null && remoteXp > xp) xp = remoteXp;
      final remoteStreak = (remote['streak_days'] as num?)?.toInt();
      if (remoteStreak != null && remoteStreak > streakDays) {
        streakDays = remoteStreak;
      }
      dailyGoalMinutes =
          (remote['daily_goal_minutes'] as num?)?.toInt() ?? dailyGoalMinutes;
      final remoteLessons = remote['completed_lessons'];
      if (remoteLessons is List) {
        completedLessons.addAll(remoteLessons.whereType<String>());
      }
      await _persist();
    } catch (_) {
      // Keep the local copy when a remote read cannot be completed.
    }
  }

  Future<void> _syncRemoteProgress() async {
    try {
      await supabase.syncProgress(
        currentLevel: currentLevel.code,
        unlockedLevel: unlockedLevel,
        xp: xp,
        streak: streakDays,
        dailyGoalMinutes: dailyGoalMinutes,
        completedLessons: completedLessons.toList(),
      );
      await supabase.syncLeaderboard(
        displayName: displayName,
        levelCode: currentLevel.code,
        xp: xp,
        optedIn: leaderboardOptIn,
      );
      if (_activityDate.isNotEmpty) {
        await supabase.syncDailyActivity(
          activityDate: _activityDate,
          minutesStudied: studyMinutesToday,
          xpEarned: xpEarnedToday,
        );
      }
      await _loadLeaderboard();
    } catch (_) {
      // Local-first learning stays usable when the API is offline.
    }
  }

  void _markStudyActivity(int minutes) {
    final now = DateTime.now();
    final today = _dateKey(now);
    final yesterday = _dateKey(now.subtract(const Duration(days: 1)));
    final currentWeek = _weekKey(today);
    if (_activityDate != today) {
      streakDays = _activityDate == yesterday ? streakDays + 1 : 1;
      studyMinutesToday = 0;
      xpEarnedToday = 0;
      _activityDate = today;
    }
    if (_activityWeek != currentWeek) {
      weeklyStudyMinutes = List<int>.filled(7, 0);
      _activityWeek = currentWeek;
    }
    studyMinutesToday += minutes;
    weeklyStudyMinutes[now.weekday - 1] += minutes;
  }

  Future<void> _persist() async {
    final prefs = _preferences;
    if (prefs == null) return;
    await prefs.setString('display_name', displayName);
    await prefs.setString('target_band', targetBand);
    await prefs.setBool('onboarding_complete', onboardingComplete);
    await prefs.setInt('unlocked_level', unlockedLevel);
    await prefs.setInt('xp', xp);
    await prefs.setInt('streak_days', streakDays);
    await prefs.setInt('daily_goal_minutes', dailyGoalMinutes);
    await prefs.setString('theme_mode', themeMode == ThemeMode.dark ? 'dark' : 'light');
    await prefs.setStringList('completed_lessons', completedLessons.toList());
    await prefs.setStringList('favorite_words', favoriteWords.toList());
    await prefs.setBool('leaderboard_opt_in', leaderboardOptIn);
    await prefs.setInt('study_minutes_today', studyMinutesToday);
    await prefs.setInt('xp_earned_today', xpEarnedToday);
    await prefs.setString('activity_date', _activityDate);
    await prefs.setString('activity_week', _activityWeek);
    await prefs.setString('weekly_minutes', jsonEncode(weeklyStudyMinutes));
    await prefs.setString(
      'review_progress',
      jsonEncode(reviewProgress.map((key, value) => MapEntry(key, value.toJson()))),
    );
    await prefs.setString(
      'learning_history',
      jsonEncode(studyHistory.map((entry) => entry.toJson()).toList()),
    );
  }

  void _addStudyHistory(String title, String detail) {
    studyHistory.insert(
      0,
      LearningHistoryEntry(
        title: title,
        detail: detail,
        occurredAt: DateTime.now(),
      ),
    );
    if (studyHistory.length > 40) {
      studyHistory = studyHistory.take(40).toList();
    }
  }

  void _readStudyHistory(String? raw) {
    if (raw == null) return;
    try {
      final rows = jsonDecode(raw) as List<dynamic>;
      studyHistory = rows
          .whereType<Map<String, dynamic>>()
          .map(LearningHistoryEntry.fromJson)
          .take(40)
          .toList();
    } catch (_) {
      studyHistory = [];
    }
  }

  void _readReviewProgress(String? raw) {
    if (raw == null) return;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      reviewProgress = data.map((key, value) => MapEntry(
            key,
            ReviewProgress.fromJson(Map<String, Object?>.from(value as Map)),
          ));
    } catch (_) {
      reviewProgress = {};
    }
  }

  List<int> _readWeek(String? raw) {
    if (raw == null) return List<int>.filled(7, 0);
    try {
      final values = (jsonDecode(raw) as List<dynamic>)
          .map((value) => (value as num).toInt())
          .toList();
      return values.length == 7 ? values : List<int>.filled(7, 0);
    } catch (_) {
      return List<int>.filled(7, 0);
    }
  }

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  String _weekKey(String date) {
    final parsed = DateTime.tryParse(date);
    if (parsed == null) return '';
    final monday = parsed.subtract(Duration(days: parsed.weekday - 1));
    return _dateKey(monday);
  }
}

extension on DateTime {
  int get dayOfYear => difference(DateTime(year, 1, 1)).inDays;
}
