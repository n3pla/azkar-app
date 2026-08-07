// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Муавия';

  @override
  String get tasbihCounterTitle => 'Счётчик тасбих';

  @override
  String get tasbihCounterSubtitle =>
      'Свободный счётчик зикра с тактильной отдачей';

  @override
  String get azkarCategoriesHeader => 'Категории азкаров';

  @override
  String azkarCountLabel(int count) {
    return '$count азкаров';
  }

  @override
  String get doneLabel => 'Готово';

  @override
  String itemsLeftLabel(int count) {
    return 'Осталось: $count';
  }

  @override
  String get resetTooltip => 'Сбросить';

  @override
  String get categoryTitleMorning => 'Утренние азкары';

  @override
  String get categoryTitleEvening => 'Вечерние азкары';

  @override
  String get categoryTitleAfterPrayer => 'Азкары после молитвы';

  @override
  String get categoryTitleBeforeSleep => 'Азкары перед сном';

  @override
  String get navHome => 'Главная';

  @override
  String get navAzkar => 'Азкары';

  @override
  String get navFavorites => 'Избранное';

  @override
  String get navSearch => 'Поиск';

  @override
  String get navSettings => 'Настройки';

  @override
  String get navBooks => 'Книги';

  @override
  String get booksQuranSubtitle => '114 сур';

  @override
  String get comingSoonLabel => 'Скоро';

  @override
  String get showMoreLabel => 'Показать хадис и детали';

  @override
  String get showLessLabel => 'Скрыть детали';

  @override
  String get hadithLabel => 'Хадис';

  @override
  String get referenceLabel => 'Источник';

  @override
  String get settingsLanguageHeader => 'Язык';

  @override
  String hijriDateLabel(int day, String month, int year) {
    return '$day $month $year г.х.';
  }

  @override
  String prayerNextLabel(String prayer, String time) {
    return 'Следующая: $prayer — $time';
  }

  @override
  String get prayerFajr => 'Фаджр';

  @override
  String get prayerSunrise => 'Восход';

  @override
  String get prayerDhuhr => 'Зухр';

  @override
  String get prayerAsr => 'Аср';

  @override
  String get prayerMaghrib => 'Магриб';

  @override
  String get prayerIsha => 'Иша';

  @override
  String get locationServiceDisabledMessage =>
      'Службы геолокации отключены. Включите их, чтобы увидеть время молитв и направление киблы.';

  @override
  String get locationPermissionDeniedMessage =>
      'Для отображения времени молитв и направления киблы нужен доступ к геолокации.';

  @override
  String get locationGenericErrorMessage =>
      'Не удалось определить местоположение. Попробуйте ещё раз.';

  @override
  String get locationTimeoutMessage =>
      'Определение местоположения занимает слишком долго. Подойдите к окну или введите координаты вручную.';

  @override
  String get retryLabel => 'Повторить';

  @override
  String get qiblaTitle => 'Направление киблы';

  @override
  String get qiblaEntrySubtitle => 'Определить направление на Каабу';

  @override
  String qiblaBearingLabel(int degrees) {
    return '$degrees° от севера';
  }

  @override
  String get qiblaCompassUnavailable =>
      'На этом устройстве нет датчика компаса, поэтому стрелка не двигается. Направление выше рассчитано по вашему местоположению.';

  @override
  String get qiblaLocatingMessage => 'Определяем ваше местоположение…';

  @override
  String get qiblaWaitingForCompass =>
      'Держите телефон горизонтально и опишите им «восьмёрку», чтобы разбудить компас.';

  @override
  String get settingsCalculationMethodHeader => 'Метод расчёта времени молитв';

  @override
  String get settingsAsrMethodHeader => 'Расчёт аср';

  @override
  String get asrStandardLabel => 'Стандартный';

  @override
  String get asrStandardDescription => 'Шафииты, маликиты, ханбалиты';

  @override
  String get asrHanafiLabel => 'Ханафитский';

  @override
  String get asrHanafiDescription => 'Аср примерно на час позже';

  @override
  String get settingsThemeHeader => 'Тема';

  @override
  String get themeSkinStone => 'Камень';

  @override
  String get themeSkinRose => 'Роза';

  @override
  String get themeSkinDark => 'Тёмное золото';

  @override
  String get enterLocationManuallyButton => 'Ввести местоположение вручную';

  @override
  String get manualLocationTitle => 'Ввод местоположения вручную';

  @override
  String get manualLocationDescription =>
      'Введите координаты, чтобы видеть время молитв и направление киблы без GPS. Их можно найти, найдя свой город в Google Maps.';

  @override
  String get manualLocationLatitudeLabel => 'Широта';

  @override
  String get manualLocationLongitudeLabel => 'Долгота';

  @override
  String get manualLocationSaveButton => 'Сохранить';

  @override
  String get manualLocationInvalidMessage =>
      'Введите корректные координаты (широта от -90 до 90, долгота от -180 до 180).';

  @override
  String get favoritesEmptyMessage =>
      'Пока нет избранного. Нажмите на значок сердца рядом с любым азкаром, чтобы добавить его сюда.';

  @override
  String get searchHintText => 'Поиск по азкарам';

  @override
  String get searchPromptMessage =>
      'Начните вводить текст для поиска по всем азкарам';

  @override
  String get searchNoResultsMessage => 'Совпадений не найдено';

  @override
  String get navPrayerTimes => 'Время молитв';

  @override
  String get navStreak => 'Серия';

  @override
  String get categoriesTitle => 'Категории азкаров';

  @override
  String seeAllLabel(int count) {
    return 'Все ($count)';
  }

  @override
  String recitedCountLabel(int done, int total) {
    return '$done / $total прочитано';
  }

  @override
  String get nextPrayerEyebrow => 'СЛЕДУЮЩАЯ МОЛИТВА';

  @override
  String inDurationLabel(int hours, int minutes) {
    return 'через $hours ч $minutes мин';
  }

  @override
  String inMinutesLabel(int minutes) {
    return 'через $minutes мин';
  }

  @override
  String get openLabel => 'Открыть';

  @override
  String get passedLabel => 'Прошла';

  @override
  String get nextLabel => 'Далее';

  @override
  String get upcomingLabel => 'Позже';

  @override
  String streakRowLabel(int count) {
    return 'Серия $count дней';
  }

  @override
  String get streakKeepGoing => 'Не прерывай';

  @override
  String get streakCurrentLabel => 'Сейчас';

  @override
  String get streakBestLabel => 'Лучшая';

  @override
  String get streakCompletionLabel => 'Выполнено';

  @override
  String get streakFullLabel => 'Полностью';

  @override
  String get streakPartialLabel => 'Частично';

  @override
  String get streakMissedLabel => 'Пропуск';

  @override
  String get streakDaysLabel => 'дн.';

  @override
  String get settingsAppearanceHeader => 'Оформление';

  @override
  String get appearanceLight => 'Светлая';

  @override
  String get appearanceDark => 'Тёмная';

  @override
  String get skyFull => 'Живое небо';

  @override
  String get skyFullDesc =>
      'Полные цвета рассвета и заката, лиловая заря и красный вечер.';

  @override
  String get skyCalm => 'Спокойное небо';

  @override
  String get skyCalmDesc =>
      'Тот же свет, но без красного и лилового. Сталь и бледное золото.';

  @override
  String get skyWarm => 'Золотое небо';

  @override
  String get skyWarmDesc =>
      'Янтарные рассветы и закаты, мёд в полдень, тёплый уголь ночью.';

  @override
  String get settingsAccentHeader => 'Акцентный цвет';

  @override
  String get accentCustomHue => 'Свой оттенок';

  @override
  String get accentDerivedTokens => 'Производные цвета';

  @override
  String get settingsPrayerSourceHeader => 'Источник времени молитв';

  @override
  String get prayerSourceOnline => 'Онлайн';

  @override
  String get prayerSourceOffline => 'Офлайн';

  @override
  String get prayerSourceOnlineDescription =>
      'Загружается из достоверного источника в интернете, совпадает с официальным расписанием.';

  @override
  String get prayerSourceOfflineDescription =>
      'Рассчитывается на устройстве без сети. Может отличаться от официального времени на несколько минут.';

  @override
  String get settingsRemindersHeader => 'Напоминания';

  @override
  String get reminderMorningAzkar => 'Утренние азкары';

  @override
  String get reminderEveningAzkar => 'Вечерние азкары';

  @override
  String get reminderPrayerTimes => 'Время молитв';

  @override
  String get qiblaFinderEyebrow => 'ПОИСК КИБЛЫ';

  @override
  String get qiblaCalibratedLabel => 'КАЛИБРОВАНО';

  @override
  String get qiblaFacingLabel => 'Вы обращены к кибле';

  @override
  String qiblaTurnLeftLabel(int degrees) {
    return 'Поверни на $degrees° влево';
  }

  @override
  String qiblaTurnRightLabel(int degrees) {
    return 'Поверни на $degrees° вправо';
  }

  @override
  String get qiblaHeadingLabel => 'Курс';

  @override
  String get qiblaDistanceLabel => 'До Мекки';

  @override
  String qiblaDistanceKm(int km) {
    return '$km км';
  }

  @override
  String get qiblaShortLabel => 'Кибла';

  @override
  String get tasbihTargetLabel => 'Цель';

  @override
  String get tasbihTapToCount => 'нажми для счёта';

  @override
  String prayerTimesSubtitle(String city, String time) {
    return '$city · $time';
  }

  @override
  String get navQuran => 'Коран';

  @override
  String get quranTitle => 'Коран';

  @override
  String quranVersesLabel(int count) {
    return '$count аятов';
  }

  @override
  String get quranMeccan => 'Мекканская';

  @override
  String get quranMedinan => 'Мединская';

  @override
  String get quranContinueReadingLabel => 'Продолжить чтение';

  @override
  String quranContinueReadingSubtitle(String surah, int verse) {
    return '$surah · Аят $verse';
  }

  @override
  String get quranLoadErrorMessage =>
      'Не удалось загрузить Коран. Проверьте соединение и попробуйте снова.';

  @override
  String get quranPlayAyahTooltip => 'Воспроизвести чтение';

  @override
  String get quranPauseAyahTooltip => 'Остановить чтение';

  @override
  String get quranBookmarkAyahTooltip => 'Добавить аят в закладки';

  @override
  String get tasbihTapAnywhere => 'Нажмите в любом месте';

  @override
  String tasbihRoundLabel(int current, int total) {
    return 'Круг $current из $total';
  }

  @override
  String get tasbihVibrationHint => 'Вибрация на каждое нажатие';

  @override
  String get beadDots => 'Точки';

  @override
  String get beadRings => 'Кольца';

  @override
  String get beadPearls => 'Жемчуг';

  @override
  String get beadBars => 'Штрихи';

  @override
  String get settingsCountdownHeader => 'Обратный отсчёт';

  @override
  String get countdownFormatCompact => '2 ч 36 мин';

  @override
  String get countdownFormatLong => '2 часа 36 минут';

  @override
  String get unitHourShort => 'ч';

  @override
  String get unitMinuteShort => 'мин';

  @override
  String unitHourLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'часов',
      few: 'часа',
      one: 'час',
    );
    return '$_temp0';
  }

  @override
  String unitMinuteLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'минут',
      few: 'минуты',
      one: 'минута',
    );
    return '$_temp0';
  }

  @override
  String untilPrayerLabel(String prayer) {
    return 'до $prayer';
  }

  @override
  String get nowLabel => 'Сейчас';

  @override
  String get beginLabel => 'Начать';

  @override
  String get tasbihShortLabel => 'Тасбих';

  @override
  String tasbihTodayLabel(int count) {
    return '$count сегодня';
  }

  @override
  String savedCountLabel(int count) {
    return '$count сохранено';
  }

  @override
  String get previousLabel => 'Назад';

  @override
  String get quranSearchHint => 'Поиск суры…';

  @override
  String get settingsLocationLabel => 'Местоположение';

  @override
  String get settingsVersionLabel => 'Версия';

  @override
  String get quranTajweedTooltip => 'Цвета таджвида';

  @override
  String get quranTypographyTooltip => 'Размер и шрифт текста';

  @override
  String get quranTypographyTitle => 'Текст для чтения';

  @override
  String get quranFontLabel => 'Арабский шрифт';

  @override
  String get quranFontSizeLabel => 'Размер текста';

  @override
  String get quranWordByWordTooltip => 'Пословно';

  @override
  String get quranRecitationLoadErrorMessage =>
      'Не удалось загрузить чтение. Проверьте соединение.';

  @override
  String get settingsQuranHeader => 'Коран';

  @override
  String get settingsReciterLabel => 'Чтец';

  @override
  String get settingsTajweedLabel => 'Цвета таджвида';

  @override
  String get settingsWordByWordLabel => 'Пословный перевод';

  @override
  String get backgroundSky => 'Живое небо';

  @override
  String get backgroundBlack => 'Чёрный';

  @override
  String get backgroundMidnight => 'Полночь';

  @override
  String get backgroundSand => 'Песок';

  @override
  String get backgroundOlive => 'Олива';

  @override
  String get backgroundPlum => 'Слива';

  @override
  String get backgroundRose => 'Роза';

  @override
  String get backgroundBlush => 'Пудра';

  @override
  String get zakatTitle => 'Закят';

  @override
  String get zakatEntrySubtitle => 'Нисаб и калькулятор';

  @override
  String get zakatNisabHeader => 'Порог нисаба';

  @override
  String get zakatGoldNisab => 'Золотой нисаб';

  @override
  String get zakatSilverNisab => 'Серебряный нисаб';

  @override
  String zakatNisabDetail(int grams, String price) {
    return '$grams г по $price / г';
  }

  @override
  String zakatPricesAsOf(String when) {
    return 'Цены на металлы на $when';
  }

  @override
  String get zakatYourWealthHeader => 'Ваше имущество';

  @override
  String get zakatAssetsLabel => 'Имущество, облагаемое закятом';

  @override
  String get zakatAssetsHint => 'Наличные, золото, серебро, акции, товар';

  @override
  String get zakatLiabilitiesLabel => 'Долги';

  @override
  String get zakatLiabilitiesHint => 'Долги к погашению';

  @override
  String get zakatDueLabel => 'Закят к выплате (2,5%)';

  @override
  String get zakatNotDueLabel => 'Ниже нисаба — закят не обязателен';

  @override
  String zakatSummary(String net, String nisab) {
    return 'Чистое имущество $net при нисабе $nisab.';
  }

  @override
  String get zakatDisclaimer =>
      'Это ориентир, а не фетва: нисаб считается по текущим ценам золота и серебра, и учёные расходятся в том, какой порог и какое имущество учитывать. По своей ситуации спросите учёного.';

  @override
  String get zakatNoPricesMessage =>
      'Нисаб зависит от текущих цен золота и серебра, поэтому один раз нужен интернет. Подключитесь и повторите — последние цены затем сохранятся для работы офлайн.';

  @override
  String get duasTitle => 'Дуа';

  @override
  String get duasSubtitle => 'Мольбы на каждый случай';

  @override
  String get duasSearchHint => 'Поиск по случаям…';

  @override
  String get hadithLibraryTitle => 'Хадисы';

  @override
  String hadithLibrarySubtitle(int count) {
    return '$count сборников, чтение офлайн';
  }

  @override
  String hadithCountLabel(int count) {
    return '$count хадисов';
  }

  @override
  String get hadithFreeSpaceLabel => 'Освободить место';

  @override
  String hadithFreeSpaceConfirmMessage(String book) {
    return 'Освободить место, занятое книгой $book? Она останется доступной офлайн и будет подготовлена снова при следующем открытии.';
  }

  @override
  String get hadithPrepareErrorMessage =>
      'Не удалось открыть книгу. Попробуйте ещё раз.';

  @override
  String get hadithPreparingMessage => 'Подготовка книги…';

  @override
  String get hadithSearchHint => 'Поиск в книге…';

  @override
  String get hadithSearchNoResults => 'Ничего не найдено.';

  @override
  String hadithChaptersLabel(int count) {
    return '$count глав';
  }

  @override
  String hadithNumberLabel(String number) {
    return 'Хадис $number';
  }

  @override
  String get hadithGradeLabel => 'Степень';

  @override
  String get hadithReferenceLabel => 'Источник';

  @override
  String get hadithExplanationLabel => 'Пояснение';

  @override
  String get cancelLabel => 'Отмена';

  @override
  String get hadithAttribution => 'Текст с Tohed (en.tohed.com)';

  @override
  String get quranTajweedLegendTooltip => 'Обозначения цветов';

  @override
  String get quranTajweedLegendTitle => 'Цвета таджвида';

  @override
  String get quranTajweedLegendNote =>
      'Правило окрашивает все буквы, к которым относится, — включая букву, в которую скрывается или сливается нун или танвин. Поэтому следующее слово может начинаться тем же цветом. Цвета взяты с quran.com и осветлены ровно настолько, чтобы читаться на тёмном фоне.';

  @override
  String get quranHighlightWordsLabel => 'Подсвечивать слова при чтении';

  @override
  String get quranHighlightAccuracyNote =>
      'Тайминги слов берутся из QUL и не одинаково точны у всех чтецов. Если подсветка сбивается — выключите её, воспроизведение всё равно идёт по аятам.';

  @override
  String get quranTranslationLabel => 'Перевод';

  @override
  String get quranTranslationSearchHint => 'Язык или переводчик…';

  @override
  String get quranTranslationLoadErrorMessage =>
      'Не удалось загрузить список переводов. Проверьте соединение.';

  @override
  String get quranAyahSearchHint => 'Сура, аят или смысл…';

  @override
  String get quranSearchSurahsTab => 'Суры';

  @override
  String get quranSearchAyahsTab => 'Аяты';

  @override
  String get quranSearchAyahsEmpty =>
      'Ничего не найдено. Попробуйте меньше слов.';

  @override
  String get quranSearchAyahsHint =>
      'Введите слово из арабского текста или перевода.';

  @override
  String get hadithChaptersTooltip => 'Главы';

  @override
  String get hadithReadAllLabel => 'Читать всё';

  @override
  String get hadithChaptersTitle => 'Главы';

  @override
  String get duasMachineTranslationNote =>
      'Перевод выполнен автоматически. Источник — арабский текст, английский перевод — справочный.';

  @override
  String get settingsDisclaimer =>
      'Любое сходство в дизайне, названиях или функциях с другими приложениями и сайтами случайно — дизайн и код этого приложения создавались с помощью ИИ.';

  @override
  String get machineTranslationNote =>
      'Перевод выполнен автоматически. Источник — арабский текст хадиса.';

  @override
  String get quranPaletteMushaf => 'Цвета мусхафа';

  @override
  String get quranPaletteQul => 'Цвета по правилам';

  @override
  String get azkarDetailsHint =>
      'Хадис, из которого взят этот зикр, и его источник.';
}
