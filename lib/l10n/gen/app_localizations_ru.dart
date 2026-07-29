// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Азкары и Зикр';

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
  String get navFavorites => 'Избранное';

  @override
  String get navSearch => 'Поиск';

  @override
  String get navSettings => 'Настройки';

  @override
  String get comingSoonLabel => 'Скоро';

  @override
  String get showMoreLabel => 'Показать хадис и детали';

  @override
  String get showLessLabel => 'Скрыть детали';

  @override
  String get hadithLabel => 'Хадис';

  @override
  String get virtueLabel => 'Достоинство';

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
      'Live-компас недоступен на этом устройстве или в браузере. Вот направление, рассчитанное по вашему местоположению:';

  @override
  String get qiblaEnableCompassButton => 'Включить компас';

  @override
  String get settingsCalculationMethodHeader => 'Метод расчёта времени молитв';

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
}
