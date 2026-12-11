import '../models/learning_models.dart';

/// Original, short-form lessons written for this learning app.
class CourseCatalog {
  CourseCatalog._();

  static const List<CourseLevel> levels = [
    CourseLevel(
      code: 'Pre-A1',
      title: 'Mutlaqo boshlang‘ich',
      tagline: 'Ingliz tiliga ilk qadam',
      description: 'Alifbo, salomlashish va kundalik eng sodda iboralar.',
      estimatedHours: 24,
      lessons: [
        Lesson(
          id: 'pre-a1-greetings',
          levelCode: 'Pre-A1',
          title: 'Salomlashish va tanishish',
          subtitle: 'Hello, my name is…',
          minutes: 8,
          focus: 'Salom aytish va ismingizni tanishtirish',
          body: 'Ingliz tilida suhbatni odatda salomlashishdan boshlaymiz. '
              'Rasmiyroq vaziyatda “Good morning” yoki “Good afternoon” '
              'deyiladi. Yangi tanishgan insoningizga “Nice to meet you” '
              'deb javob berishingiz mumkin.',
          examples: [
            'Hello! — Salom!',
            'My name is Aziza. — Mening ismim Aziza.',
            'Nice to meet you. — Tanishganimdan xursandman.',
          ],
          words: ['hello', 'name', 'meet'],
          question: LessonQuestion(
            prompt: '“Mening ismim Ali” gapining to‘g‘ri tarjimasini tanlang.',
            options: [
              'I am name Ali.',
              'My name is Ali.',
              'Name my Ali is.',
            ],
            correctIndex: 1,
            explanation: 'Ismni aytish uchun “My name is …” qolipidan foydalanamiz.',
          ),
        ),
        Lesson(
          id: 'pre-a1-classroom',
          levelCode: 'Pre-A1',
          title: 'Sinfdagi oddiy iboralar',
          subtitle: 'Please, thank you, sorry',
          minutes: 7,
          focus: 'Muloyim so‘zlarni ishlatish',
          body: '“Please” iltimosni muloyim qiladi. Yordam yoki biror narsa '
              'olganda “Thank you” deyiladi. Xatoni tan olganda “Sorry” '
              'yoki “I am sorry” deb aytish mumkin.',
          examples: [
            'Please repeat. — Iltimos, takrorlang.',
            'Thank you for your help. — Yordamingiz uchun rahmat.',
            'I am sorry. — Kechirasiz.',
          ],
          words: ['please', 'thank you', 'sorry'],
          question: LessonQuestion(
            prompt: 'Yordam olganingizdan keyin nima deysiz?',
            options: ['Good night', 'Thank you', 'Goodbye'],
            correctIndex: 1,
            explanation: '“Thank you” — “Rahmat” degani.',
          ),
        ),
      ],
      finalExam: [
        LessonQuestion(prompt: 'To‘g‘ri iborani tanlang: “Tanishganimdan xursandman.”', options: ['Nice to meet you.', 'See you yesterday.', 'I name Ali.'], correctIndex: 0, explanation: 'Yangi tanishuvda “Nice to meet you” ishlatiladi.'),
        LessonQuestion(prompt: '“Iltimos” ingliz tilida qanday bo‘ladi?', options: ['Sorry', 'Please', 'Thanks'], correctIndex: 1, explanation: 'Please — iltimos.'),
        LessonQuestion(prompt: 'Gapni to‘ldiring: My ___ is Malika.', options: ['name', 'meet', 'morning'], correctIndex: 0, explanation: 'My name is … — Mening ismim …'),
      ],
    ),
    CourseLevel(
      code: 'A1',
      title: 'Beginner',
      tagline: 'Oddiy kundalik ingliz tili',
      description: 'O‘zingiz, oilangiz va kundalik hayot haqida gapiring.',
      estimatedHours: 55,
      lessons: [
        Lesson(
          id: 'a1-be',
          levelCode: 'A1',
          title: 'To be: am, is, are',
          subtitle: 'Men kimman? U qayerda?',
          minutes: 10,
          focus: 'Hozirgi zamonda “to be” fe’li',
          body: '“To be” fe’lining hozirgi shakllari: I am, you/we/they are, '
              'he/she/it is. Inkor gapda fe’ldan keyin not keladi. Savolda '
              'am/is/are egadan oldinga chiqadi.',
          examples: [
            'I am a student. — Men talabaman.',
            'She is not at home. — U uyda emas.',
            'Are they ready? — Ular tayyormi?',
          ],
          words: ['student', 'ready', 'home'],
          question: LessonQuestion(
            prompt: 'To‘g‘ri variant: My friends ___ at school.',
            options: ['is', 'am', 'are'],
            correctIndex: 2,
            explanation: '“My friends” ko‘plik, shuning uchun “are” ishlatiladi.',
          ),
        ),
        Lesson(
          id: 'a1-present-simple',
          levelCode: 'A1',
          title: 'Present Simple: odatlar',
          subtitle: 'I study every day',
          minutes: 11,
          focus: 'Odatlar va takrorlanadigan ishlar',
          body: 'Present Simple odatlar, jadval va umumiy haqiqatlar uchun '
              'ishlatiladi. He, she, it bilan fe’lga odatda -s qo‘shiladi. '
              'Savol uchun do/does, inkor uchun do not/does not ishlating.',
          examples: [
            'I read every evening. — Men har oqshom o‘qiyman.',
            'He works in a bank. — U bankda ishlaydi.',
            'Do you speak English? — Inglizcha gapirasizmi?',
          ],
          words: ['usually', 'every day', 'practice'],
          question: LessonQuestion(
            prompt: 'My sister ___ English after work.',
            options: ['study', 'studies', 'studying'],
            correctIndex: 1,
            explanation: 'He/she/it bilan Present Simple fe’liga -s yoki -es qo‘shiladi.',
          ),
        ),
      ],
      finalExam: [
        LessonQuestion(prompt: 'They ___ from Tashkent.', options: ['is', 'are', 'am'], correctIndex: 1, explanation: 'They bilan are ishlatiladi.'),
        LessonQuestion(prompt: 'He ___ coffee every morning.', options: ['drink', 'drinks', 'drinking'], correctIndex: 1, explanation: 'He bilan fe’lga -s qo‘shiladi.'),
        LessonQuestion(prompt: 'Present Simple savolini tanlang.', options: ['You do like tea?', 'Do you like tea?', 'Are you like tea?'], correctIndex: 1, explanation: 'Savol boshida do/does keladi.'),
      ],
    ),
    CourseLevel(
      code: 'A2',
      title: 'Elementary',
      tagline: 'Gaplarni kengaytiring',
      description: 'O‘tgan voqealar, reja va oddiy taqqoslashlar.',
      estimatedHours: 75,
      lessons: [
        Lesson(
          id: 'a2-past-simple',
          levelCode: 'A2',
          title: 'Past Simple',
          subtitle: 'Kecha nima qildingiz?',
          minutes: 12,
          focus: 'Tugagan o‘tgan voqealar',
          body: 'Past Simple aniq o‘tgan vaqtda tugagan ish-harakatlar uchun '
              'ishlatiladi. Muntazam fe’llarga -ed qo‘shiladi; go/went kabi '
              'noto‘g‘ri fe’llarning shakli alohida yodlanadi. Did bilan '
              'savol va inkor tuziladi.',
          examples: [
            'We visited the museum last Sunday.',
            'She went home at six.',
            'Did you enjoy the film?',
          ],
          words: ['visited', 'last Sunday', 'enjoy'],
          question: LessonQuestion(
            prompt: 'I ___ my homework yesterday.',
            options: ['finish', 'finished', 'have finish'],
            correctIndex: 1,
            explanation: 'Yesterday aniq o‘tgan vaqt, shuning uchun “finished”.',
          ),
        ),
        Lesson(
          id: 'a2-comparatives',
          levelCode: 'A2',
          title: 'Taqqoslash: bigger, more useful',
          subtitle: 'Ikki narsani solishtiring',
          minutes: 9,
          focus: 'Comparative adjectives',
          body: 'Qisqa sifatlarda -er, uzunroq sifatlarda more ishlatiladi. '
              'Taqqoslashdan keyin than keladi. “Good” so‘zining qiyosiy '
              'shakli “better”.',
          examples: [
            'This road is wider than the old one.',
            'The train is more comfortable than the bus.',
            'Today is better than yesterday.',
          ],
          words: ['wider', 'comfortable', 'better'],
          question: LessonQuestion(
            prompt: 'This exercise is ___ than the first one.',
            options: ['easy', 'easier', 'more easy'],
            correctIndex: 1,
            explanation: '“Easy” y bilan tugaydi: y → i + er, ya’ni easier.',
          ),
        ),
      ],
      finalExam: [
        LessonQuestion(prompt: 'We ___ a new café last weekend.', options: ['try', 'tried', 'tries'], correctIndex: 1, explanation: 'Last weekend o‘tgan vaqtni bildiradi.'),
        LessonQuestion(prompt: '“More interesting ___” iborasini tugating.', options: ['that', 'than', 'then'], correctIndex: 1, explanation: 'Comparative gaplarda than ishlatiladi.'),
        LessonQuestion(prompt: 'Past Simple savolini belgilang.', options: ['Did she call you?', 'Does she called you?', 'Did she called you?'], correctIndex: 0, explanation: 'Did dan keyin fe’lning asosiy shakli keladi.'),
      ],
    ),
    CourseLevel(
      code: 'B1',
      title: 'Intermediate',
      tagline: 'Mustaqil muloqot',
      description: 'Tajriba, kelajak rejalari va fikr bildirish.',
      estimatedHours: 105,
      lessons: [
        Lesson(
          id: 'b1-present-perfect',
          levelCode: 'B1',
          title: 'Present Perfect va tajriba',
          subtitle: 'Have you ever…?',
          minutes: 12,
          focus: 'Hozir bilan bog‘liq o‘tgan tajriba',
          body: 'Present Perfect have/has + past participle bilan tuziladi. '
              'Hayotiy tajribani so‘rashda ever, inkor javobda never ishlatiladi. '
              'Aniq tugagan vaqt aytilsa Past Simple tanlanadi.',
          examples: [
            'I have visited Samarkand twice.',
            'Have you ever tried Korean food?',
            'We went there in 2024. (aniq vaqt)',
          ],
          words: ['experience', 'ever', 'recently'],
          question: LessonQuestion(
            prompt: 'Have you ever ___ a marathon?',
            options: ['run', 'ran', 'running'],
            correctIndex: 0,
            explanation: 'Have dan keyin past participle keladi: run–ran–run.',
          ),
        ),
        Lesson(
          id: 'b1-first-conditional',
          levelCode: 'B1',
          title: 'First Conditional',
          subtitle: 'Haqiqiy kelajak ehtimoli',
          minutes: 10,
          focus: 'If + Present Simple, will + fe’l',
          body: 'First Conditional kelajakda ro‘y berishi mumkin bo‘lgan '
              'natijani ifodalaydi. If qismida Present Simple, natija qismida '
              'will + fe’l ishlatiladi. If qismi gap boshida kelsa, vergul qo‘ying.',
          examples: [
            'If it rains, we will stay at home.',
            'You will improve if you practise every day.',
            'If I finish early, I will call you.',
          ],
          words: ['improve', 'if', 'unless'],
          question: LessonQuestion(
            prompt: 'If she ___ early, we will catch the bus.',
            options: ['leaves', 'will leave', 'left'],
            correctIndex: 0,
            explanation: 'If qismida kelajak ma’nosida ham Present Simple ishlatiladi.',
          ),
        ),
      ],
      finalExam: [
        LessonQuestion(prompt: 'I have never ___ sushi.', options: ['eat', 'ate', 'eaten'], correctIndex: 2, explanation: 'Present Perfect: have + past participle.'),
        LessonQuestion(prompt: 'If we hurry, we ___ the train.', options: ['catch', 'will catch', 'caught'], correctIndex: 1, explanation: 'Natija qismida will + fe’l ishlatiladi.'),
        LessonQuestion(prompt: 'Qaysi gapda aniq tugagan vaqt bor?', options: ['I have seen it.', 'I saw it yesterday.', 'I have already seen it.'], correctIndex: 1, explanation: 'Yesterday bilan Past Simple ishlatiladi.'),
      ],
    ),
    CourseLevel(
      code: 'B2',
      title: 'Upper Intermediate',
      tagline: 'Murakkab va aniq fikrlar',
      description: 'Murakkab grammatika, argument va akademik lug‘at.',
      estimatedHours: 140,
      lessons: [
        Lesson(
          id: 'b2-passive',
          levelCode: 'B2',
          title: 'Passive Voice',
          subtitle: 'Natijaga e’tibor qarating',
          minutes: 13,
          focus: 'be + past participle',
          body: 'Passive Voice da ishni kim qilganidan ko‘ra, natija yoki '
              'obyekt muhim bo‘ladi. Zamon “be” yordamchi fe’lida, asosiy '
              'fe’l esa past participle shaklida ko‘rsatiladi. Bajaruvchi '
              'zarur bo‘lsa “by” bilan aytiladi.',
          examples: [
            'The report was published in May.',
            'English is spoken in many countries.',
            'The results will be announced tomorrow.',
          ],
          words: ['published', 'announce', 'evidence'],
          question: LessonQuestion(
            prompt: 'The new library ___ last year.',
            options: ['built', 'was built', 'is build'],
            correctIndex: 1,
            explanation: 'O‘tgan zamon passive shakli was/were + past participle.',
          ),
        ),
        Lesson(
          id: 'b2-linking-ideas',
          levelCode: 'B2',
          title: 'Argumentlarni bog‘lash',
          subtitle: 'Although, therefore, moreover',
          minutes: 11,
          focus: 'Coherence va mantiqiy bog‘lanish',
          body: 'Bog‘lovchi vositalar fikrlar orasidagi munosabatni ko‘rsatadi. '
              'Although qarama-qarshilikni, therefore natijani, moreover esa '
              'qo‘shimcha fikrni bildiradi. Bir xil bog‘lovchini qayta-qayta '
              'ishlatish o‘rniga ma’nosiga qarab tanlang.',
          examples: [
            'Although the journey was long, we enjoyed it.',
            'The sample was small; therefore, the result is limited.',
            'Moreover, public transport can reduce congestion.',
          ],
          words: ['although', 'therefore', 'moreover'],
          question: LessonQuestion(
            prompt: 'Qarama-qarshi fikrni qaysi so‘z bilan boshlasak bo‘ladi?',
            options: ['Therefore', 'Although', 'For instance'],
            correctIndex: 1,
            explanation: 'Although qarama-qarshi yoki kutilmagan holatni kiritadi.',
          ),
        ),
      ],
      finalExam: [
        LessonQuestion(prompt: 'The results ___ tomorrow.', options: ['announce', 'will announce', 'will be announced'], correctIndex: 2, explanation: 'Future passive: will be + past participle.'),
        LessonQuestion(prompt: 'Fikrni “natija” ma’nosida bog‘lovchi so‘zni tanlang.', options: ['Nevertheless', 'Therefore', 'Meanwhile'], correctIndex: 1, explanation: 'Therefore natijani bildiradi.'),
        LessonQuestion(prompt: 'The documents ___ by the manager yesterday.', options: ['were signed', 'are signed', 'signed'], correctIndex: 0, explanation: 'Past passive: were + past participle.'),
      ],
    ),
    CourseLevel(
      code: 'C1',
      title: 'Advanced',
      tagline: 'Nozik ma’no va akademik uslub',
      description: 'Murakkab argument, ehtiyotkor da’vo va uslub tanlash.',
      estimatedHours: 170,
      lessons: [
        Lesson(
          id: 'c1-hedging',
          levelCode: 'C1',
          title: 'Hedging: da’voni ehtiyotkor ifodalash',
          subtitle: 'It appears that…',
          minutes: 13,
          focus: 'Akademik fikrni muvozanatli ifodalash',
          body: 'Akademik yozuvda dalil kuchi yetarli bo‘lmasa, qat’iy '
              'xulosa o‘rniga ehtiyotkor ifodalar ishlatiladi. “May”, '
              '“appears to” va “is likely to” aniqlikni oshiradi, lekin '
              'dalilni zaiflashtirmasligi kerak.',
          examples: [
            'The findings suggest that sleep affects concentration.',
            'This approach may be more cost-effective.',
            'It appears that access has improved.',
          ],
          words: ['suggest', 'may', 'likely'],
          question: LessonQuestion(
            prompt: 'Ehtiyotkor akademik xulosani tanlang.',
            options: [
              'This proves every student is successful.',
              'The results suggest that the method may help some learners.',
              'Everyone knows this method is perfect.',
            ],
            correctIndex: 1,
            explanation: 'Suggest va may dalilga mos, muvozanatli da’vo beradi.',
          ),
        ),
        Lesson(
          id: 'c1-inversion',
          levelCode: 'C1',
          title: 'Inversion: urg‘u va rasmiy uslub',
          subtitle: 'Not only did…',
          minutes: 14,
          focus: 'Cheklovchi iboralardan keyingi inversiya',
          body: '“Never”, “Rarely” yoki “Not only” kabi iboralar gap boshida '
              'kelganda, yordamchi fe’l egadan oldinga o‘tadi. Bu tuzilma '
              'rasmiy yozuv yoki nutqda urg‘u beradi; har bir gapda ishlatish '
              'shart emas.',
          examples: [
            'Never have I seen such a rapid change.',
            'Rarely does the report mention cost.',
            'Not only did she analyse the data, but she also presented it.',
          ],
          words: ['rarely', 'emphasis', 'whereas'],
          question: LessonQuestion(
            prompt: 'To‘g‘ri inversiya shaklini tanlang.',
            options: [
              'Rarely the team has failed.',
              'Rarely has the team failed.',
              'Rarely the team failed has.',
            ],
            correctIndex: 1,
            explanation: 'Rarely gap boshida: yordamchi fe’l + ega + asosiy fe’l.',
          ),
        ),
      ],
      finalExam: [
        LessonQuestion(prompt: 'A ehtiyotkor akademik ifodani tanlang.', options: ['This absolutely proves the theory.', 'The findings may indicate a link.', 'There is no possible doubt.'], correctIndex: 1, explanation: 'May indicate dalilga nisbatan ehtiyotkor xulosa.'),
        LessonQuestion(prompt: 'Never ___ such a detailed analysis.', options: ['I have read', 'have I read', 'I read have'], correctIndex: 1, explanation: 'Never gap boshida inversiya talab qiladi.'),
        LessonQuestion(prompt: '“It is likely that” nimani bildiradi?', options: ['Ehtimollikni', 'Qat’iy taqiqni', 'O‘tgan odatni'], correctIndex: 0, explanation: 'Likely — ehtimoliy yoki kutilayotgan holat.'),
      ],
    ),
    CourseLevel(
      code: 'C2',
      title: 'Proficiency',
      tagline: 'Tilni nozik va erkin boshqarish',
      description: 'Registr, idiomatiklik va murakkab matnlarni tahlil qilish.',
      estimatedHours: 200,
      lessons: [
        Lesson(
          id: 'c2-register',
          levelCode: 'C2',
          title: 'Registr va auditoriyani hisobga olish',
          subtitle: 'Rasmiy va norasmiy ingliz tili',
          minutes: 13,
          focus: 'Vaziyatga mos ohang tanlash',
          body: 'Bir xil ma’no turli auditoriyaga turlicha ifodalanadi. '
              '“Could you provide further details?” rasmiyroq; “Can you tell '
              'me a bit more?” esa samimiyroq. Yuqori darajadagi aniqlik '
              'murakkab so‘zlardan ko‘ra, vaziyatga mos tanlovda ko‘rinadi.',
          examples: [
            'Formal: We would appreciate your response by Friday.',
            'Neutral: Please reply by Friday.',
            'Informal: Could you get back to me by Friday?',
          ],
          words: ['register', 'concise', 'nuance'],
          question: LessonQuestion(
            prompt: 'Rasmiy murojaatga mos jumlani tanlang.',
            options: [
              'Send me the file right now.',
              'Could you please forward the document at your convenience?',
              'Hey, chuck that file over.',
            ],
            correctIndex: 1,
            explanation: 'Could you please… rasmiy va muloyim so‘rov shaklidir.',
          ),
        ),
        Lesson(
          id: 'c2-collocations',
          levelCode: 'C2',
          title: 'Tabiiy collocation va aniqlik',
          subtitle: 'Do research, reach a conclusion',
          minutes: 12,
          focus: 'So‘zlarni tabiiy birikmalarda ishlatish',
          body: 'Collocation — odatda birga keladigan so‘zlar birikmasi. '
              '“Do research”, “draw a distinction” va “reach a conclusion” '
              'kabi birikmalarni tayyor qolip sifatida o‘rganing. Bu matnni '
              'ravon va tabiiy qiladi.',
          examples: [
            'The team conducted extensive research.',
            'We should draw a clear distinction between the two groups.',
            'The evidence led us to reach a cautious conclusion.',
          ],
          words: ['conduct research', 'draw a distinction', 'cautious'],
          question: LessonQuestion(
            prompt: 'Tabiiy birikmani tanlang.',
            options: ['make a research', 'do a conclusion', 'conduct research'],
            correctIndex: 2,
            explanation: 'Ingliz tilida odatiy birikma “conduct research” deyiladi.',
          ),
        ),
      ],
      finalExam: [
        LessonQuestion(prompt: 'Rasmiy e-mailga mos so‘rovni belgilang.', options: ['Get this done now.', 'I would be grateful if you could review the attached file.', 'Yo, check the file.'], correctIndex: 1, explanation: 'Bu shakl muloyim va rasmiy registrda.'),
        LessonQuestion(prompt: 'To‘g‘ri collocation qaysi?', options: ['reach a conclusion', 'arrive a conclusion', 'do a conclusion'], correctIndex: 0, explanation: '“Reach a conclusion” tabiiy birikma.'),
        LessonQuestion(prompt: '“Nuance” so‘zi nimani anglatadi?', options: ['Ma’nodagi nozik farq', 'Ovoz balandligi', 'Tezlik birligi'], correctIndex: 0, explanation: 'Nuance — nozik ma’no yoki ohang farqi.'),
      ],
    ),
  ];

  static const List<VocabularyWord> words = [
    VocabularyWord(id: 'v-hello', english: 'greet', uzbek: 'salomlashmoq', pronunciation: '/ɡriːt/', example: 'She greeted the visitors with a smile.', levelCode: 'Pre-A1', synonyms: ['welcome'], antonyms: ['ignore']),
    VocabularyWord(id: 'v-ready', english: 'ready', uzbek: 'tayyor', pronunciation: '/ˈredi/', example: 'Are you ready for the lesson?', levelCode: 'Pre-A1', synonyms: ['prepared'], antonyms: ['unprepared']),
    VocabularyWord(id: 'v-practise', english: 'practise', uzbek: 'mashq qilmoq', pronunciation: '/ˈpræktɪs/', example: 'I practise speaking for ten minutes a day.', levelCode: 'A1', synonyms: ['rehearse'], antonyms: []),
    VocabularyWord(id: 'v-usually', english: 'usually', uzbek: 'odatda', pronunciation: '/ˈjuːʒuəli/', example: 'We usually have breakfast at home.', levelCode: 'A1', synonyms: ['normally'], antonyms: ['rarely']),
    VocabularyWord(id: 'v-improve', english: 'improve', uzbek: 'yaxshilamoq', pronunciation: '/ɪmˈpruːv/', example: 'Reading daily can improve your vocabulary.', levelCode: 'A2', synonyms: ['develop'], antonyms: ['worsen']),
    VocabularyWord(id: 'v-journey', english: 'journey', uzbek: 'safar', pronunciation: '/ˈdʒɜːni/', example: 'The train journey took two hours.', levelCode: 'A2', synonyms: ['trip'], antonyms: []),
    VocabularyWord(id: 'v-achieve', english: 'achieve', uzbek: 'erishmoq', pronunciation: '/əˈtʃiːv/', example: 'She achieved her goal through consistent practice.', levelCode: 'B1', synonyms: ['attain'], antonyms: ['fail']),
    VocabularyWord(id: 'v-evidence', english: 'evidence', uzbek: 'dalil', pronunciation: '/ˈevɪdəns/', example: 'The report presents evidence from three studies.', levelCode: 'B2', synonyms: ['proof'], antonyms: []),
    VocabularyWord(id: 'v-reliable', english: 'reliable', uzbek: 'ishonchli', pronunciation: '/rɪˈlaɪəbl/', example: 'Choose a reliable source for your research.', levelCode: 'B2', synonyms: ['dependable'], antonyms: ['unreliable']),
    VocabularyWord(id: 'v-moreover', english: 'moreover', uzbek: 'bundan tashqari', pronunciation: '/mɔːrˈəʊvə/', example: 'Moreover, the proposal is affordable.', levelCode: 'B2', synonyms: ['furthermore'], antonyms: []),
    VocabularyWord(id: 'v-likely', english: 'likely', uzbek: 'ehtimol', pronunciation: '/ˈlaɪkli/', example: 'The change is likely to affect commuters.', levelCode: 'C1', synonyms: ['probable'], antonyms: ['unlikely']),
    VocabularyWord(id: 'v-nuance', english: 'nuance', uzbek: 'nozik ma’no farqi', pronunciation: '/ˈnjuːɑːns/', example: 'A good translation preserves the nuance of the phrase.', levelCode: 'C2', synonyms: ['subtlety'], antonyms: []),
    VocabularyWord(id: 'v-concise', english: 'concise', uzbek: 'qisqa va lo‘nda', pronunciation: '/kənˈsaɪs/', example: 'Keep your introduction concise and relevant.', levelCode: 'C2', synonyms: ['succinct'], antonyms: ['wordy']),
    VocabularyWord(id: 'v-cautious', english: 'cautious', uzbek: 'ehtiyotkor', pronunciation: '/ˈkɔːʃəs/', example: 'The researcher reached a cautious conclusion.', levelCode: 'C1', synonyms: ['careful'], antonyms: ['reckless']),
    VocabularyWord(id: 'v-traffic', english: 'congestion', uzbek: 'tirbandlik', pronunciation: '/kənˈdʒestʃən/', example: 'The new route may reduce traffic congestion.', levelCode: 'B2', synonyms: ['crowding'], antonyms: []),
    VocabularyWord(id: 'v-approach', english: 'approach', uzbek: 'yondashuv', pronunciation: '/əˈprəʊtʃ/', example: 'We need a practical approach to the problem.', levelCode: 'B1', synonyms: ['method'], antonyms: []),
    VocabularyWord(id: 'v-benefit', english: 'benefit', uzbek: 'foyda', pronunciation: '/ˈbenɪfɪt/', example: 'One benefit of cycling is better health.', levelCode: 'A2', synonyms: ['advantage'], antonyms: ['drawback']),
    VocabularyWord(id: 'v-environment', english: 'environment', uzbek: 'atrof-muhit', pronunciation: '/ɪnˈvaɪrənmənt/', example: 'The city is investing in a cleaner environment.', levelCode: 'A2', synonyms: ['surroundings'], antonyms: []),
    VocabularyWord(id: 'v-suggest', english: 'suggest', uzbek: 'ko‘rsatmoq / taklif qilmoq', pronunciation: '/səˈdʒest/', example: 'The results suggest a link between sleep and focus.', levelCode: 'C1', synonyms: ['indicate'], antonyms: []),
    VocabularyWord(id: 'v-resource', english: 'resource', uzbek: 'resurs / manba', pronunciation: '/rɪˈsɔːs/', example: 'The library is a valuable learning resource.', levelCode: 'B1', synonyms: ['asset'], antonyms: []),
  ];

  static const String readingPassage =
      'In many cities, residents are turning unused rooftops into small gardens. '
      'These spaces rarely produce enough food to supply a whole neighbourhood, '
      'but they can provide fresh herbs and vegetables for local families. '
      'Researchers have also found that shared gardens encourage neighbours to '
      'talk to one another. The greatest challenge is not always a lack of space: '
      'organisers often need permission from building owners and a reliable water '
      'supply. Some projects use rainwater tanks to reduce pressure on public '
      'systems. Although rooftop gardens cannot replace farms, they may make '
      'dense neighbourhoods greener and help people understand where food comes from.';

  static const String generalReadingPassage =
      'Riverside Community Library will stay open until eight o’clock on Tuesdays '
      'and Thursdays from next month. The change is being introduced after local '
      'residents asked for more time to use the study rooms after work. Visitors '
      'can reserve a room online for up to two hours, but reservations must be '
      'made at least one day in advance. The children’s reading club will continue '
      'to meet on Saturday mornings. New volunteers are welcome; they should '
      'attend a short induction before their first shift. To book a place, contact '
      'the volunteer coordinator by email. Library membership is not required '
      'for the induction, although volunteers must bring photo identification.';

  static const String listeningScript =
      'Good morning. This is a message for the community garden group. '
      'Our next meeting is on Thursday, the eighteenth of June, at half past six. '
      'Please meet at the north entrance of Riverside Library. Bring a notebook '
      'and a reusable water bottle. If you cannot attend, email Sam before Tuesday.';

  static const List<PracticeQuestion> readingQuestions = [
    PracticeQuestion(
      kind: 'True / False / Not Given',
      prompt: 'Rooftop gardens can provide some fresh food for nearby families.',
      options: ['True', 'False', 'Not Given'],
      correctIndex: 0,
      explanation: 'Matnda yangi ko‘kat va sabzavotlar mahalliy oilalarga berilishi aytilgan.',
    ),
    PracticeQuestion(
      kind: 'Multiple Choice',
      prompt: 'What is one challenge for garden organisers?',
      options: ['Finding permission and a reliable water supply', 'Training professional farmers', 'Selling produce overseas'],
      correctIndex: 0,
      explanation: 'Matnda bino egasidan ruxsat va suv manbai muammo bo‘lishi mumkinligi ko‘rsatilgan.',
    ),
    PracticeQuestion(
      kind: 'Sentence Completion',
      prompt: 'Some projects collect ___ to reduce pressure on public systems.',
      options: ['rainwater', 'electricity', 'soil'],
      correctIndex: 0,
      explanation: 'Matndagi “rainwater tanks” iborasi javobni ko‘rsatadi.',
    ),
    PracticeQuestion(
      kind: 'Matching Headings',
      prompt: 'Qaysi sarlavha butun matnning asosiy g‘oyasiga mos?',
      options: ['Rooftop gardens: benefits and limits', 'How to build a skyscraper', 'The history of imported vegetables'],
      correctIndex: 0,
      explanation: 'Matn tom bog‘larining foydasi bilan birga cheklovlarini ham tushuntiradi.',
      ),
  ];

  static const List<PracticeQuestion> generalReadingQuestions = [
    PracticeQuestion(
      kind: 'True / False / Not Given',
      prompt: 'The library will stay open until 8 p.m. every weekday.',
      options: ['True', 'False', 'Not Given'],
      correctIndex: 1,
      explanation: 'Yangi ish vaqti faqat seshanba va payshanba kunlari qo‘llanadi.',
    ),
    PracticeQuestion(
      kind: 'Multiple Choice',
      prompt: 'What must a new volunteer do before their first shift?',
      options: ['Attend a short induction', 'Join the Saturday reading club', 'Reserve a study room'],
      correctIndex: 0,
      explanation: 'Matnda ko‘ngillilar birinchi smenadan oldin qisqa tanishtiruvdan o‘tishi kerakligi aytilgan.',
    ),
    PracticeQuestion(
      kind: 'Sentence Completion',
      prompt: 'A study room can be reserved for up to ___ hours.',
      options: ['one', 'two', 'three'],
      correctIndex: 1,
      explanation: 'Matnda “for up to two hours” deb yozilgan.',
    ),
    PracticeQuestion(
      kind: 'Matching Headings',
      prompt: 'Matn uchun eng mos sarlavhani tanlang.',
      options: ['Library hours and volunteer information', 'A guide to buying books', 'The history of Riverside town'],
      correctIndex: 0,
      explanation: 'Matn kutubxona ish vaqti va ko‘ngillilar uchun talablarni beradi.',
    ),
  ];

  static const List<PracticeQuestion> listeningQuestions = [
    PracticeQuestion(
      kind: 'Multiple Choice',
      prompt: 'Guruhning keyingi uchrashuvi qaysi kuni?',
      options: ['Tuesday', 'Thursday', 'Saturday'],
      correctIndex: 1,
      explanation: 'Audio matnda “Thursday, the eighteenth of June” deyiladi.',
    ),
    PracticeQuestion(
      kind: 'Form Completion',
      prompt: 'Uchrashuv vaqti qaysi?',
      options: ['6:00', '6:30', '7:30'],
      correctIndex: 1,
      explanation: '“Half past six” — soat 6:30.',
    ),
    PracticeQuestion(
      kind: 'Map Labelling',
      prompt: 'Kutubxonaning qaysi kirish joyida uchrashishadi?',
      options: ['North entrance', 'South entrance', 'Main car park'],
      correctIndex: 0,
      explanation: 'Xabarda “north entrance” deb aytiladi.',
    ),
    PracticeQuestion(
      kind: 'Note Completion',
      prompt: 'O‘zingiz bilan nima olib kelish kerak?',
      options: ['A notebook and water bottle', 'A camera and a map', 'A laptop and a coat'],
      correctIndex: 0,
      explanation: '“Bring a notebook and a reusable water bottle.”',
    ),
  ];
}
