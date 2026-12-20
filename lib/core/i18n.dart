import 'l10n_data.dart';

enum AppLang { uz, ru, en }

/// Web ilova kabi uch tilli interfeys (uz / ru / en).
class I18n {
  static AppLang lang = AppLang.uz;

  static const labels = {
    AppLang.uz: 'O\'zbek',
    AppLang.ru: 'Русский',
    AppLang.en: 'English',
  };

  static const flags = {
    AppLang.uz: '🇺🇿',
    AppLang.ru: '🇷🇺',
    AppLang.en: '🇬🇧',
  };

  /// Web tarjimalarida yo'q, lekin ilovada kerak bo'lgan so'zlar.
  static const _extraRu = {
    'siz': 'вы',
    'test': 'тестов',
    'savol': 'вопрос',
    'Reja': 'План',
    'Jami': 'Всего',
    'Xato': 'Ошибка',
    'To\'g\'ri': 'Правильно',
    'Topshiriqlar': 'Задания',
    'Sinf reytingi': 'Рейтинг класса',
    'Sinf topilmadi': 'Класс не найден',
    'Sinf chati': 'Чат класса',
    'Reyting hali shakllanmagan.': 'Рейтинг пока не сформирован.',
    'Savollar topilmadi': 'Вопросы не найдены',
    'Test ishlash': 'Прохождение теста',
    'Oldingi': 'Назад',
    'Keyingi': 'Далее',
    'Tanlang': 'Выберите',
    'Juftliklar yo\'q': 'Нет пар',
    'NATIJA': 'РЕЗУЛЬТАТ',
    'Javoblar hali yopiq': 'Ответы пока закрыты',
    'Qayta ishlash': 'Пройти заново',
    'Testlar ro\'yxatiga qaytish': 'Вернуться к списку тестов',
    'Xatolar tahlili': 'Разбор ошибок',
    'Test (variantli)': 'Тест (с вариантами)',
    'Moslashtirish': 'Сопоставление',
    'O\'qituvchi bo\'lish': 'Стать учителем',
    'O\'quvchi bo\'lish': 'Стать учеником',
    'Bepulga o\'tish': 'Перейти на бесплатный',
    'Sinf': 'Класс',
    'AI yordamida test yarating va bilimingizni sinang':
        'Создавайте тесты с AI и проверяйте знания',
    'Kirish': 'Вход',
    'Ro\'yxatdan o\'tish': 'Регистрация',
    'Parol': 'Пароль',
    'To\'liq ism': 'Полное имя',
    'Ismingizni kiriting': 'Введите имя',
    'Telefon': 'Телефон',
    'Telefon raqami': 'Номер телефона',
    'Kamida 6 ta belgi': 'Минимум 6 символов',
    'Parolni kiriting': 'Введите пароль',
    'Parolni tasdiqlang': 'Подтвердите пароль',
    'Parolni qaytadan kiriting': 'Введите пароль ещё раз',
    'Shartlarni qabul qilaman': 'Принимаю условия',
    'Meni eslab qol': 'Запомнить меня',
    'Parollar mos emas': 'Пароли не совпадают',
    'Shartlarni qabul qiling': 'Примите условия',
    'Telefon raqamini to\'liq kiriting': 'Введите номер полностью',
    'Email manzilini to\'g\'ri kiriting': 'Введите корректный email',
    'Parol kamida 6 ta belgidan iborat bo\'lishi kerak':
        'Пароль должен содержать минимум 6 символов',
    'Mavsum temasi': 'Сезонная тема',
    'Qish': 'Зима',
    'Bahor': 'Весна',
    'Yoz': 'Лето',
    'Kuz': 'Осень',
    'Ma\'lumot holati': 'Состояние данных',
    'Server qaytarayotgan ma\'lumotni tekshiradi':
        'Проверяет данные, которые возвращает сервер',
    'Tekshirilmoqda...': 'Проверка...',
    'Tekshirish': 'Проверить',
  };

  static const _extraEn = {
    'siz': 'you',
    'test': 'tests',
    'savol': 'questions',
    'Reja': 'Plan',
    'Jami': 'Total',
    'Xato': 'Wrong',
    'To\'g\'ri': 'Correct',
    'Topshiriqlar': 'Assignments',
    'Sinf reytingi': 'Class rating',
    'Sinf topilmadi': 'Class not found',
    'Sinf chati': 'Class chat',
    'Reyting hali shakllanmagan.': 'Rating is not formed yet.',
    'Savollar topilmadi': 'No questions found',
    'Test ishlash': 'Take test',
    'Oldingi': 'Previous',
    'Keyingi': 'Next',
    'Tanlang': 'Select',
    'Juftliklar yo\'q': 'No pairs',
    'NATIJA': 'RESULT',
    'Javoblar hali yopiq': 'Answers are locked',
    'Qayta ishlash': 'Retake',
    'Testlar ro\'yxatiga qaytish': 'Back to tests',
    'Xatolar tahlili': 'Mistakes review',
    'Test (variantli)': 'Multiple choice',
    'Moslashtirish': 'Matching',
    'O\'qituvchi bo\'lish': 'Become a teacher',
    'O\'quvchi bo\'lish': 'Become a student',
    'Bepulga o\'tish': 'Go free',
    'Sinf': 'Class',
    'AI yordamida test yarating va bilimingizni sinang':
        'Create tests with AI and check your knowledge',
    'Kirish': 'Sign in',
    'Ro\'yxatdan o\'tish': 'Sign up',
    'Parol': 'Password',
    'To\'liq ism': 'Full name',
    'Ismingizni kiriting': 'Enter your name',
    'Telefon': 'Phone',
    'Telefon raqami': 'Phone number',
    'Kamida 6 ta belgi': 'At least 6 characters',
    'Parolni kiriting': 'Enter your password',
    'Parolni tasdiqlang': 'Confirm password',
    'Parolni qaytadan kiriting': 'Enter the password again',
    'Shartlarni qabul qilaman': 'I accept the terms',
    'Meni eslab qol': 'Remember me',
    'Parollar mos emas': 'Passwords do not match',
    'Shartlarni qabul qiling': 'Accept the terms',
    'Telefon raqamini to\'liq kiriting': 'Enter the full phone number',
    'Email manzilini to\'g\'ri kiriting': 'Enter a valid email',
    'Parol kamida 6 ta belgidan iborat bo\'lishi kerak':
        'Password must have at least 6 characters',
    'Mavsum temasi': 'Season theme',
    'Qish': 'Winter',
    'Bahor': 'Spring',
    'Yoz': 'Summer',
    'Kuz': 'Autumn',
    'Ma\'lumot holati': 'Data status',
    'Server qaytarayotgan ma\'lumotni tekshiradi':
        'Checks the data the server returns',
    'Tekshirilmoqda...': 'Checking...',
    'Tekshirish': 'Check',
  };

  /// O'zbekcha matnni joriy tilga o'giradi.
  /// Tarjima bo'lmasa — o'zbekcha matn qaytadi.
  static String tr(String text) {
    switch (lang) {
      case AppLang.uz:
        return text;
      case AppLang.ru:
        return kRuByUz[text] ?? _extraRu[text] ?? text;
      case AppLang.en:
        return kEnByUz[text] ?? _extraEn[text] ?? text;
    }
  }

  static AppLang fromCode(String? code) {
    return switch (code) {
      'ru' => AppLang.ru,
      'en' => AppLang.en,
      _ => AppLang.uz,
    };
  }
}

/// Qisqa yordamchi: `tr('Kirish')`.
String tr(String text) => I18n.tr(text);
