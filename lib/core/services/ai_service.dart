import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'supabase_service.dart';

class AiReply {
  const AiReply({required this.text, required this.online});

  final String text;
  final bool online;
}

class AiService {
  AiService({required SupabaseService supabase, http.Client? client})
      : _supabase = supabase,
        _client = client ?? http.Client();

  final SupabaseService _supabase;
  final http.Client _client;

  bool get canUseOnline => AppConfig.hasSupabase && _supabase.isSignedIn;

  Future<AiReply> ask({
    required String message,
    required String level,
    List<Map<String, String>> history = const [],
    String focus = 'tutor',
  }) async {
    if (!AppConfig.hasSupabase) {
      return AiReply(text: _offlineAnswer(message, focus), online: false);
    }
    if (!_supabase.isSignedIn) {
      return AiReply(
        text: 'Onlayn AI uchun profilingizga kiring. Hozircha offline yordamchi: '
            '${_offlineAnswer(message, focus)}',
        online: false,
      );
    }

    try {
      await _supabase.refreshSessionIfNeeded();
      if (!_supabase.isSignedIn) {
        return AiReply(
          text: 'Sessiya muddati tugagan. Qayta kiring. Offline yordamchi: '
              '${_offlineAnswer(message, focus)}',
          online: false,
        );
      }
      final response = await _client
          .post(
            AppConfig.aiFunctionUri,
            headers: {
              'apikey': AppConfig.supabaseAnonKey,
              'Authorization': 'Bearer ${_supabase.accessToken}',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'message': message,
              'level': level,
              'focus': focus,
              'history': history,
            }),
          )
          .timeout(const Duration(seconds: 45));

      dynamic result;
      try {
        result = jsonDecode(response.body);
      } on FormatException {
        result = null;
      }
      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          result is Map<String, dynamic> &&
          result['answer'] is String) {
        return AiReply(text: result['answer'] as String, online: true);
      }
      final detail = result is Map<String, dynamic>
          ? (result['error'] ?? result['message'] ?? 'AI xizmati javob bermadi.')
          : 'AI xizmati javob bermadi.';
      return AiReply(
        text: 'Onlayn AI bilan aloqa vaqtincha ishlamadi ($detail). '
            'Qisqa offline yordam: ${_offlineAnswer(message, focus)}',
        online: false,
      );
    } catch (_) {
      return AiReply(
        text: 'Tarmoq bilan aloqa yo‘q. Hozircha offline yordamchi: '
            '${_offlineAnswer(message, focus)}',
        online: false,
      );
    }
  }

  String _offlineAnswer(String prompt, [String focus = 'tutor']) {
    final query = prompt.toLowerCase();
    if (focus.startsWith('ielts_writing')) {
      final response = prompt.split('Learner response:').last.trim();
      final words = response.isEmpty ? 0 : response.split(RegExp(r'\s+')).length;
      return 'Offline Writing tekshiruvi ($words so‘z): task savolining barcha qismlariga javob berganingizni tekshiring. '
          'Har bir asosiy paragrafda bitta aniq fikr, izoh va misol bo‘lsin; bog‘lovchilarni ma’nosiga qarab tanlang. '
          'So‘ng artikl, fe’l zamoni, birlik-ko‘plik va takrorlangan so‘zlarni tahrir qiling. '
          'Offline rejimda IELTS bandi taxmin qilinmaydi; shaxsiy AI rubrikasi uchun Supabase AI funksiyasini ulang.';
    }
    if (focus == 'ielts_speaking') {
      return 'Offline Speaking mashqi: javobingizga bevosita javob bering, fikringizga sabab va bitta misol qo‘shing. '
          'Part 2 da voqeani vaqt tartibida hikoya qiling; Part 3 da umumiy fikrni sabab va oqibat bilan kengaytiring. '
          'Bu rejim audio talaffuzni baholamaydi va band bermaydi.';
    }
    if (query.contains('present perfect') || query.contains('have you ever')) {
      return 'Present Perfect: have/has + fe’lning uchinchi shakli (past participle). '
          'Tajriba uchun “Have you ever visited Bukhara?” deyish mumkin. '
          'Aniq o‘tgan vaqt (yesterday, in 2023) bo‘lsa Past Simple ishlating.';
    }
    if (query.contains('past simple') || query.contains('o‘tgan zamon')) {
      return 'Past Simple tugagan o‘tgan ish uchun ishlatiladi: “I visited Samarkand last year.” '
          'Savol: Did + ega + fe’lning asosiy shakli? Masalan, “Did you go?”';
    }
    if (query.contains('essay') || query.contains('writing') || query.contains('yozuv')) {
      return 'Yozuvingizni tekshirishda avval savolning barcha qismlariga javob bering. '
          'Har paragrafda bitta asosiy fikr, dalil yoki misol bo‘lsin. '
          'So‘ng fe’l zamoni, artikl va bog‘lovchilarni tekshiring.';
    }
    if (query.contains('ielts') || query.contains('band')) {
      return 'IELTS mashqida javobni savolga to‘g‘ridan-to‘g‘ri bog‘lang. '
          'Speaking uchun fikr + sabab + misol usulini sinang; Writing uchun '
          'reja tuzib, har paragrafning vazifasini oldindan belgilang. '
          'Bu offline izoh rasmiy band bahosi emas.';
    }
    return 'Yaxshi savol. Avval bitta qisqa inglizcha misol yozing, so‘ng undagi ega, '
        'fe’l va vaqt ifodasini tekshiring. Masalan, hozirgi odat uchun Present '
        'Simple, tugagan o‘tgan voqea uchun Past Simple ishlatiladi. '
        'Onlayn shaxsiylashtirilgan izoh uchun Supabase AI funksiyasini sozlang.';
  }
}
