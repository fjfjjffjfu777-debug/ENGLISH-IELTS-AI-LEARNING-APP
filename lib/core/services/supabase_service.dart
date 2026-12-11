import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';

class AuthOutcome {
  const AuthOutcome({
    required this.message,
    required this.signedIn,
    this.email,
  });

  final String message;
  final bool signedIn;
  final String? email;
}

class SupabaseService {
  SupabaseService({http.Client? client}) : _client = client ?? http.Client();

  static const _sessionKey = 'ielts_master_session_v1';
  static const _oauthVerifierKey = 'ielts_master_oauth_verifier_v1';
  static const _secureStorage = FlutterSecureStorage();

  final http.Client _client;
  _AuthSession? _session;

  bool get isConfigured => AppConfig.hasSupabase;
  bool get isSignedIn => _session != null;
  String? get userId => _session?.userId;
  String? get email => _session?.email;
  String? get accessToken => _session?.accessToken;

  Future<void> restoreSession() async {
    if (!isConfigured) return;
    try {
      final saved = await _secureStorage.read(key: _sessionKey);
      if (saved == null) return;
      _session = _AuthSession.fromJson(
        jsonDecode(saved) as Map<String, dynamic>,
      );
      if (_session!.expiresAt.isBefore(
        DateTime.now().add(const Duration(minutes: 2)),
      )) {
        await _refreshSession();
      }
    } catch (_) {
      _session = null;
      await _secureStorage.delete(key: _sessionKey);
    }
  }

  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  }) async {
    _requireConfiguration();
    final response = await _client.post(
      Uri.parse('${AppConfig.supabaseBaseUrl}/auth/v1/token?grant_type=password'),
      headers: _baseHeaders(),
      body: jsonEncode({'email': email.trim(), 'password': password}),
    );
    final data = _decodeResponse(response);
    await _storeSession(data);
    return AuthOutcome(
      message: 'Xush kelibsiz! Hisobingizga muvaffaqiyatli kirdingiz.',
      signedIn: true,
      email: _session?.email ?? email.trim(),
    );
  }

  Future<AuthOutcome> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    _requireConfiguration();
    final response = await _client.post(
      Uri.parse('${AppConfig.supabaseBaseUrl}/auth/v1/signup'),
      headers: _baseHeaders(),
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
        'data': {'display_name': name.trim()},
      }),
    );
    final data = _decodeResponse(response);
    final token = data['access_token'];
    if (token is String && token.isNotEmpty) {
      await _storeSession(data);
      return AuthOutcome(
        message: 'Hisob yaratildi. IELTS MASTER AI ga xush kelibsiz!',
        signedIn: true,
        email: _session?.email ?? email.trim(),
      );
    }
    return AuthOutcome(
      message:
          'Hisob yaratildi. Kirishni yakunlash uchun elektron pochtangizni tasdiqlang.',
      signedIn: false,
      email: email.trim(),
    );
  }

  Future<Uri> googleOAuthUri() async {
    _requireConfiguration();
    final random = math.Random.secure();
    final verifier = base64UrlEncode(
      List<int>.generate(64, (_) => random.nextInt(256)),
    ).replaceAll('=', '');
    final challenge = base64Url
        .encode(sha256.convert(utf8.encode(verifier)).bytes)
        .replaceAll('=', '');
    await _secureStorage.write(key: _oauthVerifierKey, value: verifier);
    return Uri.parse('${AppConfig.supabaseBaseUrl}/auth/v1/authorize').replace(
      queryParameters: {
        'provider': 'google',
        'redirect_to': AppConfig.redirectUri,
        'code_challenge': challenge,
        'code_challenge_method': 's256',
      },
    );
  }

  Future<bool> handleOAuthCallback(Uri callback) async {
    final code = callback.queryParameters['code'];
    if (code == null || code.isEmpty) return false;
    final verifier = await _secureStorage.read(key: _oauthVerifierKey);
    if (verifier == null || verifier.isEmpty) return false;
    try {
      final response = await _client.post(
        Uri.parse('${AppConfig.supabaseBaseUrl}/auth/v1/token?grant_type=pkce'),
        headers: _baseHeaders(),
        body: jsonEncode({'auth_code': code, 'code_verifier': verifier}),
      );
      final data = _decodeResponse(response);
      await _storeSession(data);
      return true;
    } catch (_) {
      return false;
    } finally {
      try {
        await _secureStorage.delete(key: _oauthVerifierKey);
      } catch (_) {
        // A completed auth session must remain usable if cleanup fails.
      }
    }
  }

  Future<void> refreshSessionIfNeeded() async {
    final session = _session;
    if (session != null &&
        session.expiresAt.isBefore(DateTime.now().add(const Duration(minutes: 2))) &&
        isConfigured) {
      await _refreshSession();
    }
  }

  Future<List<Map<String, dynamic>>> fetchLeaderboard() async {
    if (!isConfigured) return const [];
    await refreshSessionIfNeeded();
    final uri = Uri.parse('${AppConfig.supabaseBaseUrl}/rest/v1/leaderboard').replace(
      queryParameters: {
        'select': 'display_name,xp,level_code,updated_at',
        'order': 'xp.desc',
        'limit': '50',
      },
    );
    final response = await _client.get(uri, headers: _authHeaders());
    if (response.statusCode < 200 || response.statusCode >= 300) {
      return const [];
    }
    final rows = jsonDecode(response.body) as List<dynamic>;
    return rows.whereType<Map<String, dynamic>>().toList();
  }

  Future<void> syncLeaderboard({
    required String displayName,
    required String levelCode,
    required int xp,
    required bool optedIn,
  }) async {
    if (!isSignedIn || !isConfigured) return;
    await _upsert('leaderboard_entries', {
      'user_id': userId,
      'display_name': displayName,
      'level_code': levelCode,
      'xp': xp,
      'opted_in': optedIn,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, 'user_id');
  }

  Future<Map<String, dynamic>?> fetchProgress() async {
    if (!isSignedIn || !isConfigured) return null;
    await refreshSessionIfNeeded();
    if (!isSignedIn) return null;
    final uri = Uri.parse('${AppConfig.supabaseBaseUrl}/rest/v1/user_progress')
        .replace(queryParameters: {
      'select': '*',
      'user_id': 'eq.${userId!}',
      'limit': '1',
    });
    final response = await _client.get(uri, headers: _authHeaders());
    if (response.statusCode < 200 || response.statusCode >= 300) return null;
    final rows = jsonDecode(response.body) as List<dynamic>;
    return rows.isEmpty ? null : rows.first as Map<String, dynamic>;
  }

  Future<void> syncProgress({
    required String currentLevel,
    required int unlockedLevel,
    required int xp,
    required int streak,
    required int dailyGoalMinutes,
    required List<String> completedLessons,
  }) async {
    if (!isSignedIn || !isConfigured) return;
    await _upsert('user_progress', {
      'user_id': userId,
      'current_level': currentLevel,
      'unlocked_level': unlockedLevel,
      'xp': xp,
      'streak_days': streak,
      'daily_goal_minutes': dailyGoalMinutes,
      'completed_lessons': completedLessons,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, 'user_id');
  }

  Future<void> syncDailyActivity({
    required String activityDate,
    required int minutesStudied,
    required int xpEarned,
  }) async {
    if (!isSignedIn || !isConfigured) return;
    await _upsert('daily_streaks', {
      'user_id': userId,
      'activity_date': activityDate,
      'minutes_studied': minutesStudied,
      'xp_earned': xpEarned,
    }, 'user_id,activity_date');
  }

  Future<void> syncVocabulary({
    required String wordId,
    required int repetitions,
    required int intervalDays,
    required DateTime? nextReview,
    required bool favorite,
    required bool mastered,
  }) async {
    if (!isSignedIn || !isConfigured) return;
    await _upsert('user_vocabulary', {
      'user_id': userId,
      'word_id': wordId,
      'repetitions': repetitions,
      'interval_days': intervalDays,
      'next_review': nextReview?.toUtc().toIso8601String(),
      'is_favorite': favorite,
      'mastered': mastered,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, 'user_id,word_id');
  }

  Future<void> saveWriting({
    required String taskType,
    required String prompt,
    required String responseText,
    required String feedback,
    double? estimatedBand,
  }) async {
    if (!isSignedIn || !isConfigured) return;
    await _insert('writing_submissions', {
      'user_id': userId,
      'task_type': taskType,
      'prompt': prompt,
      'response_text': responseText,
      'feedback': {'text': feedback},
      'estimated_band': estimatedBand,
    });
  }

  Future<void> saveSpeaking({
    required String prompt,
    required String transcript,
    required String feedback,
    double? estimatedBand,
  }) async {
    if (!isSignedIn || !isConfigured) return;
    await _insert('speaking_sessions', {
      'user_id': userId,
      'prompt': prompt,
      'transcript': transcript,
      'feedback': {'text': feedback},
      'estimated_band': estimatedBand,
    });
  }

  Future<void> saveTestResult({
    required String testType,
    required int score,
    required int total,
    required Map<String, Object?> details,
  }) async {
    if (!isSignedIn || !isConfigured) return;
    await _insert('test_results', {
      'user_id': userId,
      'test_type': testType,
      'score': score,
      'total': total,
      'details': details,
    });
  }

  Future<void> signOut() async {
    if (_session != null && isConfigured) {
      try {
        await _client.post(
          Uri.parse('${AppConfig.supabaseBaseUrl}/auth/v1/logout'),
          headers: _authHeaders(),
        );
      } catch (_) {
        // Clear the local session even when the network is unavailable.
      }
    }
    _session = null;
    await _secureStorage.delete(key: _sessionKey);
  }

  Future<void> _upsert(String table, Map<String, Object?> row, String conflict) async {
    await refreshSessionIfNeeded();
    if (!isSignedIn) {
      throw const AuthException('Sessiya tugagan. Qayta kiring.');
    }
    final uri = Uri.parse('${AppConfig.supabaseBaseUrl}/rest/v1/$table').replace(
      queryParameters: {'on_conflict': conflict},
    );
    final response = await _client.post(
      uri,
      headers: {
        ..._authHeaders(),
        'Prefer': 'resolution=merge-duplicates,return=minimal',
      },
      body: jsonEncode(row),
    );
    _throwForResponse(response);
  }

  Future<void> _insert(String table, Map<String, Object?> row) async {
    await refreshSessionIfNeeded();
    if (!isSignedIn) {
      throw const AuthException('Sessiya tugagan. Qayta kiring.');
    }
    final response = await _client.post(
      Uri.parse('${AppConfig.supabaseBaseUrl}/rest/v1/$table'),
      headers: {
        ..._authHeaders(),
        'Prefer': 'return=minimal',
      },
      body: jsonEncode(row),
    );
    _throwForResponse(response);
  }

  Future<void> _refreshSession() async {
    final refreshToken = _session?.refreshToken ?? '';
    if (refreshToken.isEmpty) {
      _session = null;
      await _secureStorage.delete(key: _sessionKey);
      return;
    }
    final response = await _client.post(
      Uri.parse('${AppConfig.supabaseBaseUrl}/auth/v1/token?grant_type=refresh_token'),
      headers: _baseHeaders(),
      body: jsonEncode({'refresh_token': refreshToken}),
    );
    final data = _decodeResponse(response);
    await _storeSession(data);
  }

  Future<void> _storeSession(Map<String, dynamic> data) async {
    final user = data['user'] as Map<String, dynamic>? ?? const {};
    final expiresIn = (data['expires_in'] as num?)?.toInt() ?? 3600;
    final accessToken = data['access_token'] as String?;
    if (accessToken == null || accessToken.isEmpty) {
      throw const AuthException(
        'Kirish seansi olinmadi. Emailni tasdiqlash talab qilinishi mumkin.',
      );
    }
    _session = _AuthSession(
      accessToken: accessToken,
      refreshToken: data['refresh_token'] as String? ?? '',
      userId: user['id'] as String? ?? data['user_id'] as String? ?? '',
      email: user['email'] as String? ?? data['email'] as String? ?? '',
      expiresAt: DateTime.now().add(Duration(seconds: expiresIn)),
    );
    await _persistSession();
  }

  Future<void> _persistSession() async {
    if (_session == null) return;
    await _secureStorage.write(
      key: _sessionKey,
      value: jsonEncode(_session!.toJson()),
    );
  }

  Map<String, String> _baseHeaders() => {
        'apikey': AppConfig.supabaseAnonKey,
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Map<String, String> _authHeaders() => {
        ..._baseHeaders(),
        'Authorization': 'Bearer ${_session?.accessToken ?? AppConfig.supabaseAnonKey}',
      };

  Map<String, dynamic> _decodeResponse(http.Response response) {
    dynamic decoded;
    try {
      decoded = response.body.isEmpty ? <String, dynamic>{} : jsonDecode(response.body);
    } on FormatException {
      decoded = <String, dynamic>{};
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final data = decoded is Map<String, dynamic> ? decoded : const <String, dynamic>{};
      final message = data['msg'] ??
          data['message'] ??
          data['error_description'] ??
          data['error'] ??
          'So‘rov bajarilmadi (${response.statusCode}).';
      throw AuthException(message.toString());
    }
    return decoded is Map<String, dynamic>
        ? decoded
        : <String, dynamic>{};
  }

  void _throwForResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    final data = _safeMap(response.body);
    throw AuthException(
      (data['message'] ?? data['hint'] ?? 'Ma’lumotni sinxronlashda xatolik yuz berdi.')
          .toString(),
    );
  }

  Map<String, dynamic> _safeMap(String body) {
    try {
      final value = jsonDecode(body);
      return value is Map<String, dynamic> ? value : const {};
    } catch (_) {
      return const {};
    }
  }

  void _requireConfiguration() {
    if (!isConfigured) {
      throw const AuthException(
        'Supabase sozlanmagan. README dagi SUPABASE_URL va SUPABASE_ANON_KEY qadamlarini bajaring.',
      );
    }
  }
}

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

class _AuthSession {
  const _AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.email,
    required this.expiresAt,
  });

  final String accessToken;
  final String refreshToken;
  final String userId;
  final String email;
  final DateTime expiresAt;

  Map<String, Object?> toJson() => {
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'userId': userId,
        'email': email,
        'expiresAt': expiresAt.toIso8601String(),
      };

  factory _AuthSession.fromJson(Map<String, dynamic> json) => _AuthSession(
        accessToken: json['accessToken'] as String,
        refreshToken: json['refreshToken'] as String? ?? '',
        userId: json['userId'] as String? ?? '',
        email: json['email'] as String? ?? '',
        expiresAt: DateTime.tryParse(json['expiresAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
