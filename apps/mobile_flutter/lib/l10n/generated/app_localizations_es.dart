// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Suppercook';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get skip => 'Saltar';

  @override
  String get back => 'Atrás';

  @override
  String get close => 'Cerrar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get done => 'Hecho';

  @override
  String get next => 'Siguiente';

  @override
  String get search => 'Buscar';

  @override
  String get seeAll => 'Ver todo';

  @override
  String get retry => 'Intentar de nuevo';

  @override
  String get errorGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get comingSoon => 'Próximamente';

  @override
  String get comingSoonBody => 'Esta función llegará en la próxima versión.';

  @override
  String get add => 'Añadir';

  @override
  String get remove => 'Quitar';

  @override
  String get apply => 'Aplicar';

  @override
  String get all => 'Todo';

  @override
  String get confirm => 'Confirmar';

  @override
  String minShort(int minutes) {
    return '$minutes min';
  }

  @override
  String kcalShort(int value) {
    return '$value kcal';
  }

  @override
  String servingsShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count raciones',
      one: '1 ración',
    );
    return '$_temp0';
  }

  @override
  String matchPercent(int percent) {
    return '$percent% de coincidencia';
  }

  @override
  String missingLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count',
      one: 'Falta 1',
      zero: 'No falta nada',
    );
    return '$_temp0';
  }

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionados',
      one: '1 seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get viewRecipe => 'Ver receta';

  @override
  String get perServing => 'por ración';

  @override
  String get searchRecipes => 'Buscar recetas';

  @override
  String get languageTitle => 'Elige tu idioma';

  @override
  String get languageSubtitle =>
      'Puedes cambiarlo cuando quieras en el perfil.';

  @override
  String get languagePreview => 'Esta noche cocinamos algo increíble.';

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
  String get onboardingTitle1 => 'Cocina con lo que tienes';

  @override
  String get onboardingBody1 =>
      'Haz una foto de tu nevera y recibe recetas que encajan con tus ingredientes.';

  @override
  String get onboardingTitle2 => 'Tu lista de compras inteligente';

  @override
  String get onboardingBody2 =>
      'Solo añadimos lo que falta — sin compras duplicadas y sin desperdicio.';

  @override
  String get onboardingTitle3 => 'Planifica tu semana en minutos';

  @override
  String get onboardingBody3 =>
      'Comidas equilibradas, calorías y macronutrientes según tus objetivos.';

  @override
  String get getStarted => 'Empezar';

  @override
  String get onboardingSkip => 'Saltar intro';

  @override
  String get authTitle => 'Bienvenido a Suppercook';

  @override
  String get authSubtitle => 'Tu cocina, más inteligente.';

  @override
  String get continueWithApple => 'Continuar con Apple';

  @override
  String get continueWithGoogle => 'Continuar con Google';

  @override
  String get continueWithEmail => 'Continuar con correo';

  @override
  String get continueAsGuest => 'Continuar como invitado';

  @override
  String get authTerms =>
      'Al continuar aceptas los términos y la política de privacidad.';

  @override
  String get emailLabel => 'Correo';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get setupTitle => 'Personalicemos tu cocina';

  @override
  String get setupSubtitle =>
      'Así te sugerimos comidas que de verdad te encajan.';

  @override
  String get nameQuestion => '¿Cómo te llamamos?';

  @override
  String get nameHint => 'Tu nombre';

  @override
  String get orLabel => 'o';

  @override
  String get dietTitle => '¿Qué comes?';

  @override
  String get dietOmnivore => 'De todo';

  @override
  String get dietVegetarian => 'Vegetariano';

  @override
  String get dietVegan => 'Vegano';

  @override
  String get dietPescatarian => 'Pescetariano';

  @override
  String get dietGlutenFree => 'Sin gluten';

  @override
  String get allergiesTitle => '¿Alguna alergia?';

  @override
  String get allergyNone => 'Ninguna';

  @override
  String get allergyNuts => 'Frutos secos';

  @override
  String get allergyDairy => 'Lácteos';

  @override
  String get allergyEggs => 'Huevos';

  @override
  String get allergyGluten => 'Gluten';

  @override
  String get allergySoy => 'Soja';

  @override
  String get allergyShellfish => 'Mariscos';

  @override
  String get goalTitle => 'Tu objetivo';

  @override
  String get goalLose => 'Perder peso';

  @override
  String get goalMaintain => 'Mantener';

  @override
  String get goalGain => 'Ganar músculo';

  @override
  String get caloriesTitle => 'Calorías diarias';

  @override
  String caloriesValue(int value) {
    return '$value kcal';
  }

  @override
  String get finishSetup => 'Empezar a cocinar';

  @override
  String get setupHint => 'Puedes cambiar todo esto más tarde.';

  @override
  String greetingMorning(String name) {
    return 'Buenos días, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Buenas tardes, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Buenas noches, $name';
  }

  @override
  String get homeSubtitle => '¿Qué cocinamos hoy?';

  @override
  String get scanIngredients => 'Escanear ingredientes';

  @override
  String get quickScan => 'Escanear';

  @override
  String get quickPantry => 'Despensa';

  @override
  String get quickPlanner => 'Plan';

  @override
  String get quickChat => 'Chef IA';

  @override
  String get recommended => 'Recomendado para ti';

  @override
  String get fromPantry => 'Desde tu despensa';

  @override
  String get noPantryYet =>
      'Añade ingredientes para ver recetas personalizadas';

  @override
  String get addProducts => 'Añadir productos';

  @override
  String get chefTip => 'Consejo del chef';

  @override
  String get scanTitle => 'Escanea tus ingredientes';

  @override
  String get scanSubtitle => 'Apunta la cámara a la nevera o sube una foto.';

  @override
  String get takePhoto => 'Tomar foto';

  @override
  String get uploadPhoto => 'Subir foto';

  @override
  String get useSample => 'Usar foto de ejemplo';

  @override
  String get analyzing => 'Analizando tus ingredientes…';

  @override
  String get analyzingHint =>
      'Nuestra IA está identificando lo que hay en la foto.';

  @override
  String detectedTitle(int count) {
    return 'Encontramos $count ingredientes';
  }

  @override
  String get detectedSubtitle => 'Revisa la lista y corrige lo que esté mal.';

  @override
  String get addIngredient => 'Añadir ingrediente';

  @override
  String get ingredientName => 'Nombre del ingrediente';

  @override
  String get findRecipes => 'Buscar recetas';

  @override
  String get scanError =>
      'No se pudo analizar la foto. Inténtalo de nuevo o añade ingredientes a mano.';

  @override
  String get cameraUnavailable =>
      'La cámara no está disponible en este dispositivo. Sube una foto en su lugar.';

  @override
  String get suggestionsTitle => 'Recetas para ti';

  @override
  String suggestionsSubtitle(int count) {
    return '$count ideas con tus ingredientes';
  }

  @override
  String get filterAll => 'Todo';

  @override
  String get filterQuick => 'Menos de 20 min';

  @override
  String get filterVegan => 'Vegano';

  @override
  String get filterHighProtein => 'Mucha proteína';

  @override
  String get loadingRecipes => 'Cargando recetas…';

  @override
  String get loadingList => 'Cargando…';

  @override
  String get liveBadge => 'API en vivo';

  @override
  String get demoBadge => 'Datos de demo';

  @override
  String get noRecipesTitle => 'Aún no hay recetas';

  @override
  String get noRecipesBody => 'Añade unos ingredientes más y prueba otra vez.';

  @override
  String get matchLabel => 'coincidencia';

  @override
  String get noMissing => 'Lo tienes todo';

  @override
  String get ingredientsTitle => 'Ingredientes';

  @override
  String get stepsTitle => 'Pasos';

  @override
  String get youHave => 'Ya tienes';

  @override
  String get youNeed => 'Te falta';

  @override
  String get nutritionTitle => 'Nutrición por ración';

  @override
  String get protein => 'Proteína';

  @override
  String get carbs => 'Carbohidratos';

  @override
  String get fat => 'Grasa';

  @override
  String get calories => 'Calorías';

  @override
  String get startCooking => 'Empezar a cocinar';

  @override
  String get addMissingToList => 'Añadir lo que falta a la lista';

  @override
  String get addedToList => 'Añadido a tu lista de compras';

  @override
  String get servingsLabel => 'Raciones';

  @override
  String get difficultyEasy => 'Fácil';

  @override
  String get difficultyMedium => 'Media';

  @override
  String get difficultyHard => 'Difícil';

  @override
  String get recipeNotFound => 'Receta no encontrada';

  @override
  String stepOf(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get timerLabel => 'Temporizador';

  @override
  String get startTimer => 'Iniciar temporizador';

  @override
  String get pauseTimer => 'Pausa';

  @override
  String get nextStep => 'Siguiente paso';

  @override
  String get previousStep => 'Atrás';

  @override
  String get finishCooking => 'Terminar de cocinar';

  @override
  String get cookingDoneTitle => '¡Buen provecho!';

  @override
  String get cookingDoneBody =>
      '¡Que aproveche! Tu lista de compras se ha actualizado.';

  @override
  String get ratePrompt => '¿Cómo salió?';

  @override
  String get backToHome => 'Volver al inicio';

  @override
  String get timerDone => '¡Se acabó el tiempo!';

  @override
  String get shoppingTitle => 'Lista de compras';

  @override
  String shoppingProgress(int checked, int total) {
    return '$checked de $total comprados';
  }

  @override
  String get shoppingEmpty => 'Tu lista está vacía';

  @override
  String get shoppingEmptyBody =>
      'Añade ingredientes que falten desde cualquier receta.';

  @override
  String get categoryProduce => 'Frutas y verduras';

  @override
  String get categoryDairy => 'Lácteos y huevos';

  @override
  String get categoryPantry => 'Despensa';

  @override
  String get categoryOther => 'Otros';

  @override
  String get alreadyAtHome => 'Ya lo tienes';

  @override
  String get clearChecked => 'Quitar lo comprado';

  @override
  String get addItemTitle => 'Añadir producto';

  @override
  String get itemName => 'Nombre';

  @override
  String get addToList => 'A la lista';

  @override
  String get shoppingAtHomeHint => 'Estos productos ya están en tu despensa';

  @override
  String get noItems => 'Sin productos';

  @override
  String get plannerTitle => 'Plan de comidas';

  @override
  String get plannerSubtitle => 'Tu semana de un vistazo';

  @override
  String get breakfast => 'Desayuno';

  @override
  String get lunch => 'Almuerzo';

  @override
  String get dinner => 'Cena';

  @override
  String get addMeal => 'Añadir comida';

  @override
  String get generatePlan => 'Generar plan';

  @override
  String get planGenerated => 'Tu semana está planificada';

  @override
  String get today => 'Hoy';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get profileSubtitle => 'Preferencias y cuenta';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get dataSourceLabel => 'Fuente de datos';

  @override
  String get historyTitle => 'Historial de cocina';

  @override
  String get historySubtitle => 'Todo lo que cocinaste, día a día';

  @override
  String get historyEmpty =>
      'Todavía nada. Termina una receta en el modo de cocción y aparecerá aquí.';

  @override
  String get dataSourceDemo => 'Datos de demo';

  @override
  String get dataSourceApi => 'API en vivo';

  @override
  String get dataSourceHint =>
      'La demo funciona sin conexión. La API en vivo habla con el servidor NestJS de tu red.';

  @override
  String get dataSourceDemoHint => 'Recetas integradas; no necesita servidor.';

  @override
  String get dataSourceApiHint =>
      'Recetas y reconocimiento de fotos desde la API NestJS.';

  @override
  String get apiEnabled => 'API en vivo activada';

  @override
  String get apiUnreachable =>
      'No se puede conectar con la API. Comprueba que el servidor esté corriendo.';

  @override
  String get apiSyncFailed =>
      'No se pudo sincronizar — mostrando datos locales.';

  @override
  String get dietLabel => 'Dieta';

  @override
  String get allergiesLabel => 'Alergias';

  @override
  String get goalLabel => 'Objetivo';

  @override
  String get notificationsLabel => 'Notificaciones';

  @override
  String get aboutLabel => 'Acerca de Suppercook';

  @override
  String get aboutBody =>
      'Suppercook es tu compañero de cocina inteligente. Convierte los ingredientes que ya tienes en recetas, planes y una lista de compras que nunca compra dos veces.';

  @override
  String get resetDemo => 'Restablecer datos de demo';

  @override
  String get resetDemoBody =>
      'Esto borra tu despensa, lista de compras y estado de onboarding.';

  @override
  String get resetDialogTitle => '¿Restablecer la demo?';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String version(String version) {
    return 'Versión $version';
  }

  @override
  String get recipesCooked => 'Recetas cocinadas';

  @override
  String get savedRecipes => 'Guardadas';

  @override
  String get savedTitle => 'Recetas guardadas';

  @override
  String get savedSubtitle => 'Todo lo que guardaste vive aquí';

  @override
  String get savedEmpty =>
      'Nada guardado aún. Toca el marcador de cualquier receta para tenerla aquí.';

  @override
  String get settingsSection => 'Preferencias';

  @override
  String get accountSection => 'Cuenta';

  @override
  String get languageChanged => 'Idioma actualizado';

  @override
  String get pantryTitle => 'Mi despensa';

  @override
  String pantrySubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count productos en casa',
      one: '1 producto en casa',
    );
    return '$_temp0';
  }

  @override
  String get pantryEmpty => 'Tu despensa está vacía';

  @override
  String get pantryEmptyBody => 'Escanea la nevera o añade productos a mano.';

  @override
  String get addProduct => 'Añadir producto';

  @override
  String get productName => 'Nombre del producto';

  @override
  String get deleteItem => 'Eliminar';

  @override
  String get addToPantry => 'A la despensa';

  @override
  String get pantryUpdated => 'Despensa actualizada';

  @override
  String get emptyPantryCta => 'Escanear productos';

  @override
  String get chatTitle => 'Chef IA';

  @override
  String get chatSubtitle => 'Cocina con lo que tienes';

  @override
  String get chatGreeting =>
      '¡Hola! Dime qué hay en tu nevera o pide una receta. Solo usaré ingredientes que tengas.';

  @override
  String get chatHint => 'Pregunta por una receta…';

  @override
  String get chatSuggestion1 => '¿Qué puedo cocinar con salmón?';

  @override
  String get chatSuggestion2 => 'Ideas de cena con mucha proteína';

  @override
  String get chatSuggestion3 => 'Almuerzo vegano rápido';

  @override
  String get chatTyping => 'Suppercook está pensando…';

  @override
  String chatMockReply(String title, int minutes, String ingredients) {
    return 'Aquí va una idea: $title. Tarda unos $minutes minutos y usa $ingredients. ¿Quieres la receta completa?';
  }

  @override
  String get chatSend => 'Enviar';

  @override
  String get chatApiError =>
      'El asistente no está disponible ahora. Comprueba el modo API en vivo en el perfil.';

  @override
  String chatFollowUp(String title) {
    return '¿Cómo cocino $title?';
  }

  @override
  String get navHome => 'Inicio';

  @override
  String get navPlanner => 'Plan';

  @override
  String get navScan => 'Escanear';

  @override
  String get navShopping => 'Compras';

  @override
  String get navProfile => 'Perfil';

  @override
  String get createAccount => 'Crear cuenta';

  @override
  String get removeMeal => 'Quitar comida';

  @override
  String get authInvalidEmail => 'Introduce un correo válido';

  @override
  String get authShortPassword =>
      'La contraseña debe tener al menos 8 caracteres';

  @override
  String get authFailed =>
      'No se pudo iniciar sesión. Revisa correo y contraseña.';

  @override
  String get emailTaken =>
      'Este correo ya está registrado — prueba a iniciar sesión.';

  @override
  String get authNetworkError =>
      'No se alcanza el servidor. Comprueba que la API esté corriendo.';

  @override
  String get signedOutMessage =>
      'Sesión cerrada. Tus datos se quedan en este dispositivo.';

  @override
  String get confirmPasswordLabel => 'Repite la contraseña';

  @override
  String get passwordsDontMatch => 'Las contraseñas no coinciden';

  @override
  String get verifyTitle => 'Revisa tu correo';

  @override
  String verifySubtitle(String email) {
    return 'Enviamos un código de 6 dígitos a $email';
  }

  @override
  String get verifyCodeHint => 'Introduce el código';

  @override
  String get verifyButton => 'Confirmar correo';

  @override
  String get resendCode => 'Reenviar código';

  @override
  String get codeResent => 'Un código nuevo va en camino';

  @override
  String get verifyFailed =>
      'Código incorrecto o caducado. Inténtalo de nuevo.';

  @override
  String get emailVerifiedDone => 'Correo confirmado — ¡bienvenido!';

  @override
  String get accountNotVerified =>
      'Primero confirma tu correo. Introduce el código que te enviamos.';

  @override
  String get skillTitle => '¿Qué tal se te da la cocina?';

  @override
  String get skillBeginner => 'Estoy empezando';

  @override
  String get skillIntermediate => 'Cocino a veces';

  @override
  String get skillAdvanced => 'Cocino con confianza';

  @override
  String get householdTitle => '¿Para cuántas personas cocinas?';

  @override
  String householdValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '1 persona',
    );
    return '$_temp0';
  }

  @override
  String get dislikesTitle => 'Ingredientes que no te gustan';

  @override
  String get dislikesHint => 'Separados por comas, p. ej. aceitunas, cilantro';

  @override
  String get cuisinesTitle => 'Cocinas favoritas';

  @override
  String get cuisineItalian => 'Italiana';

  @override
  String get cuisineAsian => 'Asiática';

  @override
  String get cuisineGerman => 'Alemana';

  @override
  String get cuisineRussian => 'Rusa';

  @override
  String get cuisineMediterranean => 'Mediterránea';

  @override
  String get cuisineMexican => 'Mexicana';

  @override
  String get homeAiCardTitle => 'Pregunta al chef IA';

  @override
  String get homeAiCardSubtitle => 'Recetas con lo que ya tienes';

  @override
  String get aiCardCta => 'Preguntar';

  @override
  String get editProfile => 'Editar preferencias';

  @override
  String cookingStepProgress(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get editProduct => 'Editar producto';

  @override
  String get quantityLabel => 'Cantidad';
}
