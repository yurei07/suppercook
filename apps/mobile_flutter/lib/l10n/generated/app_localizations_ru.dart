// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Suppercook';

  @override
  String get continueLabel => 'Продолжить';

  @override
  String get skip => 'Пропустить';

  @override
  String get back => 'Назад';

  @override
  String get close => 'Закрыть';

  @override
  String get cancel => 'Отмена';

  @override
  String get save => 'Сохранить';

  @override
  String get done => 'Готово';

  @override
  String get next => 'Далее';

  @override
  String get search => 'Поиск';

  @override
  String get seeAll => 'Смотреть все';

  @override
  String get retry => 'Попробовать ещё раз';

  @override
  String get errorGeneric => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get comingSoon => 'Скоро';

  @override
  String get comingSoonBody => 'Эта функция появится в следующей версии.';

  @override
  String get add => 'Добавить';

  @override
  String get remove => 'Убрать';

  @override
  String get apply => 'Применить';

  @override
  String get all => 'Все';

  @override
  String get confirm => 'Подтвердить';

  @override
  String minShort(int minutes) {
    return '$minutes мин';
  }

  @override
  String kcalShort(int value) {
    return '$value ккал';
  }

  @override
  String servingsShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count порций',
      few: '$count порции',
      one: '1 порция',
    );
    return '$_temp0';
  }

  @override
  String matchPercent(int percent) {
    return 'Совпадение $percent%';
  }

  @override
  String missingLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не хватает $count',
      few: 'Не хватает $count',
      one: 'Не хватает 1',
      zero: 'Всё есть',
    );
    return '$_temp0';
  }

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано $count',
      few: 'Выбрано $count',
      one: 'Выбран 1',
    );
    return '$_temp0';
  }

  @override
  String get viewRecipe => 'Открыть рецепт';

  @override
  String get perServing => 'на порцию';

  @override
  String get searchRecipes => 'Поиск рецептов';

  @override
  String get languageTitle => 'Выберите язык';

  @override
  String get languageSubtitle => 'Его можно поменять в любой момент в профиле.';

  @override
  String get languagePreview => 'Сегодня вечером мы готовим что-то вкусное.';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageFrench => 'Français';

  @override
  String get chefName => 'Chef';

  @override
  String get onboardingTitle1 => 'Готовьте из того, что есть';

  @override
  String get onboardingBody1 =>
      'Сфотографируйте холодильник или полку — и получите рецепты под ваши продукты.';

  @override
  String get onboardingTitle2 => 'Умный список покупок';

  @override
  String get onboardingBody2 =>
      'Мы добавляем только то, чего не хватает — без двойных покупок и лишнего.';

  @override
  String get onboardingTitle3 => 'План на неделю за пару минут';

  @override
  String get onboardingBody3 =>
      'Сбалансированные блюда, калории и КБЖУ под ваши цели.';

  @override
  String get getStarted => 'Начать';

  @override
  String get onboardingSkip => 'Пропустить заставку';

  @override
  String get authTitle => 'Добро пожаловать в Suppercook';

  @override
  String get authSubtitle => 'Ваша кухня стала умнее.';

  @override
  String get continueWithApple => 'Войти через Apple';

  @override
  String get continueWithGoogle => 'Войти через Google';

  @override
  String get continueWithEmail => 'Войти по почте';

  @override
  String get continueAsGuest => 'Войти как гость';

  @override
  String get authTerms =>
      'Продолжая, вы соглашаетесь с условиями и политикой конфиденциальности.';

  @override
  String get emailLabel => 'Почта';

  @override
  String get passwordLabel => 'Пароль';

  @override
  String get signIn => 'Войти';

  @override
  String get setupTitle => 'Настроим кухню под вас';

  @override
  String get setupSubtitle =>
      'Так мы сможем предлагать блюда, которые действительно вам подойдут.';

  @override
  String get nameQuestion => 'Как к вам обращаться?';

  @override
  String get nameHint => 'Ваше имя';

  @override
  String get orLabel => 'или';

  @override
  String get dietTitle => 'Что вы едите?';

  @override
  String get dietOmnivore => 'Всё';

  @override
  String get dietVegetarian => 'Вегетарианское';

  @override
  String get dietVegan => 'Веганское';

  @override
  String get dietPescatarian => 'Рыба + вегет.';

  @override
  String get dietGlutenFree => 'Без глютена';

  @override
  String get allergiesTitle => 'Есть аллергия?';

  @override
  String get allergyNone => 'Нет';

  @override
  String get allergyNuts => 'Орехи';

  @override
  String get allergyDairy => 'Молочные';

  @override
  String get allergyEggs => 'Яйца';

  @override
  String get allergyGluten => 'Глютен';

  @override
  String get allergySoy => 'Соя';

  @override
  String get allergyShellfish => 'Морепродукты';

  @override
  String get goalTitle => 'Ваша цель';

  @override
  String get goalLose => 'Похудеть';

  @override
  String get goalMaintain => 'Держать форму';

  @override
  String get goalGain => 'Набрать массу';

  @override
  String get caloriesTitle => 'Калории на день';

  @override
  String caloriesValue(int value) {
    return '$value ккал';
  }

  @override
  String get finishSetup => 'Начать готовить';

  @override
  String get setupHint => 'Всё это можно поменять позже.';

  @override
  String greetingMorning(String name) {
    return 'Доброе утро, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Добрый день, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Добрый вечер, $name';
  }

  @override
  String get homeSubtitle => 'Что готовим сегодня?';

  @override
  String get scanIngredients => 'Сканировать продукты';

  @override
  String get quickScan => 'Скан';

  @override
  String get quickPantry => 'Запасы';

  @override
  String get quickPlanner => 'План';

  @override
  String get quickChat => 'AI-шеф';

  @override
  String get recommended => 'Рекомендуем вам';

  @override
  String get fromPantry => 'Из ваших запасов';

  @override
  String get noPantryYet =>
      'Добавьте продукты — и увидите персональные рецепты';

  @override
  String get addProducts => 'Добавить продукты';

  @override
  String get chefTip => 'Совет шефа';

  @override
  String get scanTitle => 'Сканируйте продукты';

  @override
  String get scanSubtitle =>
      'Наведите камеру на полку холодильника или загрузите фото.';

  @override
  String get takePhoto => 'Сделать фото';

  @override
  String get uploadPhoto => 'Загрузить фото';

  @override
  String get useSample => 'Пример фото';

  @override
  String get analyzing => 'Анализируем продукты…';

  @override
  String get analyzingHint => 'Наш ИИ рассматривает, что на фото.';

  @override
  String detectedTitle(int count) {
    return 'Нашли $count продуктов';
  }

  @override
  String get detectedSubtitle => 'Проверьте список и поправьте, что не так.';

  @override
  String get addIngredient => 'Добавить продукт';

  @override
  String get ingredientName => 'Название продукта';

  @override
  String get findRecipes => 'Найти рецепты';

  @override
  String get scanError =>
      'Не получилось разобрать фото. Попробуйте ещё раз или добавьте вручную.';

  @override
  String get cameraUnavailable =>
      'Камеры нет на этом устройстве. Загрузите фото из галереи.';

  @override
  String get suggestionsTitle => 'Рецепты для вас';

  @override
  String suggestionsSubtitle(int count) {
    return '$count идей из ваших продуктов';
  }

  @override
  String get filterAll => 'Все';

  @override
  String get filterQuick => 'До 20 минут';

  @override
  String get filterVegan => 'Веган';

  @override
  String get filterHighProtein => 'Много белка';

  @override
  String get loadingRecipes => 'Загружаем рецепты…';

  @override
  String get loadingList => 'Загрузка…';

  @override
  String get liveBadge => 'Живой API';

  @override
  String get demoBadge => 'Демо-данные';

  @override
  String get noRecipesTitle => 'Рецептов пока нет';

  @override
  String get noRecipesBody =>
      'Добавьте ещё немного продуктов и попробуйте снова.';

  @override
  String get matchLabel => 'совпадение';

  @override
  String get noMissing => 'У вас есть всё';

  @override
  String get ingredientsTitle => 'Ингредиенты';

  @override
  String get stepsTitle => 'Шаги';

  @override
  String get youHave => 'У вас есть';

  @override
  String get youNeed => 'Нужно докупить';

  @override
  String get nutritionTitle => 'КБЖУ на порцию';

  @override
  String get protein => 'Белки';

  @override
  String get carbs => 'Углеводы';

  @override
  String get fat => 'Жиры';

  @override
  String get calories => 'Калории';

  @override
  String get startCooking => 'Начать готовить';

  @override
  String get addMissingToList => 'Недостающее — в список';

  @override
  String get addedToList => 'Добавили в список покупок';

  @override
  String get servingsLabel => 'Порции';

  @override
  String get difficultyEasy => 'Легко';

  @override
  String get difficultyMedium => 'Средне';

  @override
  String get difficultyHard => 'Сложно';

  @override
  String get recipeNotFound => 'Рецепт не найден';

  @override
  String stepOf(int current, int total) {
    return 'Шаг $current из $total';
  }

  @override
  String get timerLabel => 'Таймер';

  @override
  String get startTimer => 'Запустить таймер';

  @override
  String get pauseTimer => 'Пауза';

  @override
  String get nextStep => 'Следующий шаг';

  @override
  String get previousStep => 'Назад';

  @override
  String get finishCooking => 'Закончить готовку';

  @override
  String get cookingDoneTitle => 'Приятного аппетита!';

  @override
  String get cookingDoneBody => 'Вкусно получилось! Список покупок обновлён.';

  @override
  String get ratePrompt => 'Как вышло?';

  @override
  String get backToHome => 'На главную';

  @override
  String get timerDone => 'Время вышло!';

  @override
  String get shoppingTitle => 'Список покупок';

  @override
  String shoppingProgress(int checked, int total) {
    return 'Куплено $checked из $total';
  }

  @override
  String get shoppingEmpty => 'Список пуст';

  @override
  String get shoppingEmptyBody =>
      'Добавьте недостающие продукты из любого рецепта.';

  @override
  String get categoryProduce => 'Овощи и фрукты';

  @override
  String get categoryDairy => 'Молочное и яйца';

  @override
  String get categoryPantry => 'Бакалея';

  @override
  String get categoryOther => 'Другое';

  @override
  String get alreadyAtHome => 'Уже дома';

  @override
  String get clearChecked => 'Убрать купленное';

  @override
  String get addItemTitle => 'Добавить позицию';

  @override
  String get itemName => 'Название';

  @override
  String get addToList => 'В список';

  @override
  String get shoppingAtHomeHint => 'Эти продукты уже есть в ваших запасах';

  @override
  String get noItems => 'Пусто';

  @override
  String get plannerTitle => 'План на неделю';

  @override
  String get plannerSubtitle => 'Вся неделя как на ладони';

  @override
  String get breakfast => 'Завтрак';

  @override
  String get lunch => 'Обед';

  @override
  String get dinner => 'Ужин';

  @override
  String get addMeal => 'Добавить блюдо';

  @override
  String get generatePlan => 'Собрать план';

  @override
  String get planGenerated => 'Неделя спланирована';

  @override
  String get today => 'Сегодня';

  @override
  String get profileTitle => 'Профиль';

  @override
  String get profileSubtitle => 'Настройки и аккаунт';

  @override
  String get languageLabel => 'Язык';

  @override
  String get dataSourceLabel => 'Источник данных';

  @override
  String get historyTitle => 'История готовки';

  @override
  String get historySubtitle => 'Всё, что вы готовили, по дням';

  @override
  String get historyEmpty =>
      'Пока пусто. Доготовьте рецепт в режиме готовки — и он появится здесь.';

  @override
  String get dataSourceDemo => 'Демо-данные';

  @override
  String get dataSourceApi => 'Живой API';

  @override
  String get dataSourceHint =>
      'Демо работает без сети. Живой API обращается к серверу NestJS в вашей сети.';

  @override
  String get dataSourceDemoHint => 'Встроенные рецепты; сервер не нужен.';

  @override
  String get dataSourceApiHint =>
      'Рецепты и распознавание фото с сервера NestJS.';

  @override
  String get apiEnabled => 'Живой API включён';

  @override
  String get apiUnreachable => 'Сервер недоступен. Проверьте, что API запущен.';

  @override
  String get apiSyncFailed =>
      'Не получилось синхронизироваться — показываем локальные данные.';

  @override
  String get dietLabel => 'Питание';

  @override
  String get allergiesLabel => 'Аллергии';

  @override
  String get goalLabel => 'Цель';

  @override
  String get notificationsLabel => 'Уведомления';

  @override
  String get aboutLabel => 'О Suppercook';

  @override
  String get aboutBody =>
      'Suppercook — умная кухня. Превращает продукты, которые уже есть, в рецепты, план на неделю и список покупок без двойных покупок.';

  @override
  String get resetDemo => 'Сбросить демо-данные';

  @override
  String get resetDemoBody =>
      'Это очистит запасы, список покупок и статус онбординга.';

  @override
  String get resetDialogTitle => 'Сбросить демо?';

  @override
  String get signOut => 'Выйти';

  @override
  String version(String version) {
    return 'Версия $version';
  }

  @override
  String get recipesCooked => 'Приготовлено';

  @override
  String get savedRecipes => 'Сохранённые';

  @override
  String get savedTitle => 'Сохранённые рецепты';

  @override
  String get savedSubtitle => 'Всё, что вы сохранили';

  @override
  String get savedEmpty =>
      'Пока ничего нет. Нажмите закладку на любом рецепте — он появится здесь.';

  @override
  String get settingsSection => 'Настройки';

  @override
  String get accountSection => 'Аккаунт';

  @override
  String get languageChanged => 'Язык обновлён';

  @override
  String get pantryTitle => 'Мои запасы';

  @override
  String pantrySubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count продуктов дома',
      few: '$count продукта дома',
      one: '1 продукт дома',
    );
    return '$_temp0';
  }

  @override
  String get pantryEmpty => 'Запасы пусты';

  @override
  String get pantryEmptyBody =>
      'Отсканируйте холодильник или добавьте продукты вручную.';

  @override
  String get addProduct => 'Добавить продукт';

  @override
  String get productName => 'Название продукта';

  @override
  String get deleteItem => 'Удалить';

  @override
  String get addToPantry => 'В запасы';

  @override
  String get pantryUpdated => 'Запасы обновлены';

  @override
  String get emptyPantryCta => 'Сканировать продукты';

  @override
  String get chatTitle => 'AI-шеф';

  @override
  String get chatSubtitle => 'Готовьте из того, что есть';

  @override
  String get chatGreeting =>
      'Привет! Скажите, что у вас в холодильнике, или попросите рецепт. Я использую только то, что у вас есть.';

  @override
  String get chatHint => 'Спросите про рецепт…';

  @override
  String get chatSuggestion1 => 'Что приготовить из лосося?';

  @override
  String get chatSuggestion2 => 'Ужин с большим количеством белка';

  @override
  String get chatSuggestion3 => 'Быстрый веганский обед';

  @override
  String get chatTyping => 'Suppercook думает…';

  @override
  String chatMockReply(String title, int minutes, String ingredients) {
    return 'Вот идея: $title. Готовится около $minutes минут, нужны $ingredients. Показать полный рецепт?';
  }

  @override
  String get chatSend => 'Отправить';

  @override
  String get chatApiError =>
      'Ассистент недоступен. Проверьте режим «Живой API» в профиле.';

  @override
  String chatFollowUp(String title) {
    return 'Как готовить $title?';
  }

  @override
  String get navHome => 'Главная';

  @override
  String get navPlanner => 'План';

  @override
  String get navScan => 'Скан';

  @override
  String get navShopping => 'Покупки';

  @override
  String get navProfile => 'Профиль';

  @override
  String get createAccount => 'Создать аккаунт';

  @override
  String get removeMeal => 'Убрать блюдо';

  @override
  String get authInvalidEmail => 'Введите корректную почту';

  @override
  String get authShortPassword => 'Пароль должен быть не короче 8 символов';

  @override
  String get authFailed => 'Не удалось войти. Проверьте почту и пароль.';

  @override
  String get emailTaken => 'Эта почта уже зарегистрирована — попробуйте войти.';

  @override
  String get authNetworkError =>
      'Сервер недоступен. Проверьте, что API запущен.';

  @override
  String get signedOutMessage =>
      'Вы вышли. Данные остались на этом устройстве.';

  @override
  String get confirmPasswordLabel => 'Повторите пароль';

  @override
  String get passwordsDontMatch => 'Пароли не совпадают';

  @override
  String get verifyTitle => 'Проверьте почту';

  @override
  String verifySubtitle(String email) {
    return 'Мы отправили 6-значный код на $email';
  }

  @override
  String get verifyCodeHint => 'Введите код';

  @override
  String get verifyButton => 'Подтвердить почту';

  @override
  String get resendCode => 'Отправить код снова';

  @override
  String get codeResent => 'Новый код уже в пути';

  @override
  String get verifyFailed => 'Код неверный или устарел. Попробуйте снова.';

  @override
  String get emailVerifiedDone => 'Почта подтверждена — добро пожаловать!';

  @override
  String get accountNotVerified =>
      'Сначала подтвердите почту. Введите код, который мы отправили.';

  @override
  String get skillTitle => 'Насколько уверенно вы готовите?';

  @override
  String get skillBeginner => 'Только начинаю';

  @override
  String get skillIntermediate => 'Готовлю иногда';

  @override
  String get skillAdvanced => 'Уверенный повар';

  @override
  String get householdTitle => 'На скольких готовите?';

  @override
  String householdValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count человек',
      few: '$count человека',
      one: '1 человек',
    );
    return '$_temp0';
  }

  @override
  String get dislikesTitle => 'Что не любите';

  @override
  String get dislikesHint => 'Через запятую, например: маслины, кинза';

  @override
  String get cuisinesTitle => 'Любимые кухни';

  @override
  String get cuisineItalian => 'Итальянская';

  @override
  String get cuisineAsian => 'Азиатская';

  @override
  String get cuisineGerman => 'Немецкая';

  @override
  String get cuisineRussian => 'Русская';

  @override
  String get cuisineMediterranean => 'Средиземноморская';

  @override
  String get cuisineMexican => 'Мексиканская';

  @override
  String get homeAiCardTitle => 'Спросите AI-шефа';

  @override
  String get homeAiCardSubtitle => 'Рецепты из того, что уже есть';

  @override
  String get aiCardCta => 'Спросить';

  @override
  String get editProfile => 'Изменить настройки';

  @override
  String cookingStepProgress(int current, int total) {
    return 'Шаг $current из $total';
  }

  @override
  String get editProduct => 'Изменить продукт';

  @override
  String get quantityLabel => 'Количество';
}
