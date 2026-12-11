# IELTS MASTER AI

Flutter/Android ilovasi: o‘zbek tilida tushuntirishlar, original ingliz tili darslari (Pre-A1–C2), kundalik lug‘at, IELTS Reading/Listening/Writing/Speaking mashqlari va server orqali AI English Teacher.

> Ilova to‘liq offline rejimda ham ishga tushadi: darslar, flashcards, testlar, streak va progress qurilmada saqlanadi. Supabase va AI xususiyatlari uchun quyidagi tashqi sozlamalar talab qilinadi. Hech qanday API siri mobil source code ichiga yozilmagan.

## Nimalar ishlaydi

- **7 ta CEFR bosqichi:** Pre-A1, A1, A2, B1, B2, C1, C2; har bosqichda original mini-darslar, misollar, mashq va yakuniy imtihon. Keyingi daraja joriy bosqichdagi darslar tugab, sinovdan kamida 80% olinganda ochiladi.
- **Lug‘at:** 20 ta original so‘z, tarjima, talaffuz belgisi, misol, sinonim/antonim, sevimlilar va SM-2 uslubidagi interval takrorlash. Talaffuz qurilmaning Android Text-to-Speech ovozida eshittiriladi.
- **IELTS:** Academic / General Training tanlovi; Reading matni va taymer (Multiple Choice, True/False/Not Given, matching headings, sentence completion); TTS audio asosidagi Listening (form/map/note completion, dictation); Writing Task 1/2; Speaking Part 1–3 va mikrofon orqali Speech-to-Text.
- **AI Teacher:** Supabase Edge Function orqali OpenAI-compatible chat-completions endpointiga so‘rov yuboradi. Writing/Speaking uchun mezonli tahlil promptlari bor. Backend sozlanmagan paytda ilova offline o‘quv tavsiyalari bilan ishlaydi.
- **Profil va gamification:** XP, streak, kunlik maqsad, haftalik progress, o‘quv tarixi, yutuqlar, IELTS target band, dark/light mode, Supabase login/ro‘yxatdan o‘tish va rozilik asosidagi ommaviy reyting.
- **Ma’lumotlar xavfsizligi:** shaxsiy jadvallarda RLS; session Android secure storage’da. AI provayder kaliti faqat Edge Function secret sifatida saqlanadi.

IELTS mashqlar va bandga oid fikr-mulohazalar **o‘quv uchun taxminiy**; rasmiy IELTS imtihoni natijasi yoki sertifikati emas. Speaking’dagi mikrofon matn transkripsiyasi qiladi, akustik fonetik tahlilni taqdim etmaydi. TTS/STT qurilmaning til paketi va ruxsatlariga bog‘liq. Kontent ilova uchun original tuzilgan; rasmiy IELTS testlari ko‘chirilmagan.

## Texnologiyalar

- Flutter / Dart (Material 3)
- Supabase Auth + PostgreSQL + Row Level Security + Edge Functions
- Android Text-to-Speech va Speech-to-Text platform xizmatlari
- GitHub Actions orqali `app-release.apk` build

## Mahalliy ishga tushirish

Talablar: Flutter 3.47.9 stable (Dart SDK paket bilan birga keladi), Android SDK, JDK 17.

```bash
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter run
```

Backend sozlanmagan bo‘lsa, ilova guest/offline rejimida ochiladi. `android/gradlew` Gradle 8.14.3 distributivini SHA-256 tekshiruvi bilan birinchi buildda yuklaydigan yengil bootstrap skriptidir; `flutter build` uni avtomatik chaqiradi.

Backend bilan lokal APK:

```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_OR_PUBLISHABLE_KEY
```

Hosil bo‘ladigan fayl: `build/app/outputs/flutter-apk/app-release.apk`.

## Supabase sozlash

1. Supabase loyihasini yarating va CLI o‘rnating. Repository’ni project bilan bog‘lang:
   ```bash
   supabase login
   supabase link --project-ref YOUR_PROJECT_REF
   supabase db push
   ```
   Bu `supabase/migrations/20261211000001_initial_schema.sql` migration’ini qo‘llaydi va original kurs, dars, lug‘at hamda mashqlarni seed qiladi.
2. Supabase **Project URL** va **anon/public (yangi loyihada publishable) key** qiymatlarini ilovaga build parametrlarida bering. Faqat public client key Flutter’da bo‘lishi mumkin; `service_role` yoki AI keyni hech qachon appga qo‘ymang.
3. AI uchun server secret va Edge Function:
   ```bash
   supabase secrets set AI_API_KEY=YOUR_PROVIDER_SECRET
   # Ixtiyoriy: OpenAI-compatible provider/model o‘zgartirish
   supabase secrets set AI_MODEL=gpt-4o-mini
   # Ixtiyoriy endpoint: supabase secrets set AI_API_URL=https://provider.example/v1/chat/completions
   supabase functions deploy ai-tutor
   ```
   Function JWT tekshiruvini yoqilgan holda ishlaydi (`verify_jwt = true`); onlayn AI uchun foydalanuvchi hisobga kirgan bo‘lishi kerak. AI key qurilmaga yuborilmaydi. `AI_API_URL` Chat Completions formatini qo‘llaydigan endpoint bo‘lishi kerak.
4. Auth → URL Configuration’da `ieltsmasterai://login-callback` ni redirect URL ro‘yxatiga qo‘shing. Google login kerak bo‘lsa, Supabase Auth → Providers → Google’da OAuth Client ID/Secret’ni kiriting; Google Cloud’dagi redirect URI Supabase ko‘rsatgan `https://<project-ref>.supabase.co/auth/v1/callback` bo‘ladi.
5. Supabase RLS policies shaxsiy jadvallarda har bir foydalanuvchiga faqat o‘z `user_id` yozuvlarini ko‘rsatadi. Kurs kontenti `anon` va `authenticated` uchun faqat o‘qishga ruxsat etilgan.

## GitHub Actions: APK olish

`.github/workflows/build-apk.yml` `push` (main va `arena/**`), pull request va `workflow_dispatch` da quyidagilarni bajaradi:

1. JDK 17 va qayta ishlab bo‘ladigan build uchun Flutter 3.47.9 stable o‘rnatadi;
2. dependency’larni olib, Dart source’ni formatlaydi;
3. `flutter analyze` va `flutter test` bajaradi;
4. release APK build qiladi va **Actions → Artifacts → `ielts-master-ai-android-apk`** nomi bilan 14 kun saqlaydi.

CI’da real backend build qilish uchun GitHub repository **Settings → Secrets and variables → Actions** ichida `SUPABASE_URL` va `SUPABASE_ANON_KEY` secrets yarating. Ular bo‘lmasa ham CI APK build qiladi, ammo o‘sha APK offline rejimda bo‘ladi. `AI_API_KEY` ni GitHub secret sifatida Flutter buildga bermang; uni Supabase Function secret sifatida saqlang.

Release keystore CI’ga qo‘shilmagan: artefakt test/sideload uchun debug signing bilan build qilinadi. Google Play production tarqatishidan oldin o‘zingizning private release keystore va signing secrets’ni alohida sozlang.

## Tuzilma

```text
lib/
  app/                         ilova va pastki navigatsiya
  core/config/                 build-time sozlamalar
  core/data/                   original kurs va mashq katalogi
  core/models/                 dars, lug‘at, interval takrorlash modellari
  core/services/               Supabase Auth/REST, AI, TTS
  core/state/                  local-first app state
  core/theme/                  light/dark Material 3
  core/widgets/                qayta ishlatiladigan UI elementlari
  features/
    onboarding/ authentication/ dashboard/ learning/
    vocabulary/ ielts/ ai_teacher/ profile/
android/                       Android manifest, Kotlin, Gradle
supabase/migrations/           PostgreSQL jadvallar, seed va RLS
supabase/functions/ai-tutor/   server-side AI proxy
.github/workflows/             Android APK CI
 test/                         kurs va spaced-repetition unit testlari
```

## Hozirgi build muhiti haqida

Repository’da Flutter/Android SDK bo‘lmasa, local APK’ni shu sandbox ichida yaratib bo‘lmaydi. Yuqoridagi GitHub Actions workflow Android runner’da APK’ni build qiladi; artifact’ni yuklab olish uchun workflow run muvaffaqiyatli tugashi kerak. Ilova manba kodi, backend migration va workflow repository’da saqlanadi.
