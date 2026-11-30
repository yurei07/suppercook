// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Suppercook';

  @override
  String get continueLabel => 'Continuer';

  @override
  String get skip => 'Passer';

  @override
  String get back => 'Retour';

  @override
  String get close => 'Fermer';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get done => 'Terminé';

  @override
  String get next => 'Suivant';

  @override
  String get search => 'Rechercher';

  @override
  String get seeAll => 'Tout voir';

  @override
  String get retry => 'Réessayer';

  @override
  String get errorGeneric => 'Un problème est survenu. Réessaie.';

  @override
  String get comingSoon => 'Bientôt';

  @override
  String get comingSoonBody =>
      'Cette fonction arrive dans la prochaine version.';

  @override
  String get add => 'Ajouter';

  @override
  String get remove => 'Retirer';

  @override
  String get apply => 'Appliquer';

  @override
  String get all => 'Tout';

  @override
  String get confirm => 'Confirmer';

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
      other: '$count portions',
      one: '1 portion',
    );
    return '$_temp0';
  }

  @override
  String matchPercent(int percent) {
    return '$percent% de correspondance';
  }

  @override
  String missingLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingrédients manquent',
      one: '1 ingrédient manque',
      zero: 'Rien ne manque',
    );
    return '$_temp0';
  }

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sélectionnés',
      one: '1 sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get viewRecipe => 'Voir la recette';

  @override
  String get perServing => 'par portion';

  @override
  String get searchRecipes => 'Rechercher des recettes';

  @override
  String get languageTitle => 'Choisis ta langue';

  @override
  String get languageSubtitle =>
      'Tu peux la changer à tout moment dans le profil.';

  @override
  String get languagePreview => 'Ce soir, on cuisine quelque chose de génial.';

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
  String get onboardingTitle1 => 'Cuisine avec ce que tu as';

  @override
  String get onboardingBody1 =>
      'Prends en photo ton frigo et reçois des recettes adaptées à tes ingrédients.';

  @override
  String get onboardingTitle2 => 'Ta liste de courses intelligente';

  @override
  String get onboardingBody2 =>
      'On n\'ajoute que ce qui manque — sans doublons et sans gaspillage.';

  @override
  String get onboardingTitle3 => 'Planifie ta semaine en quelques minutes';

  @override
  String get onboardingBody3 =>
      'Repas équilibrés, calories et macros adaptés à tes objectifs.';

  @override
  String get getStarted => 'Commencer';

  @override
  String get onboardingSkip => 'Passer l\'intro';

  @override
  String get authTitle => 'Bienvenue chez Suppercook';

  @override
  String get authSubtitle => 'Ta cuisine, en plus maligne.';

  @override
  String get continueWithApple => 'Continuer avec Apple';

  @override
  String get continueWithGoogle => 'Continuer avec Google';

  @override
  String get continueWithEmail => 'Continuer avec un e-mail';

  @override
  String get continueAsGuest => 'Continuer en invité';

  @override
  String get authTerms =>
      'En continuant, tu acceptes nos conditions et notre politique de confidentialité.';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get signIn => 'Se connecter';

  @override
  String get setupTitle => 'Personnalisons ta cuisine';

  @override
  String get setupSubtitle =>
      'Comme ça, on te propose des repas qui te correspondent vraiment.';

  @override
  String get nameQuestion => 'Comment on t\'appelle ?';

  @override
  String get nameHint => 'Ton prénom';

  @override
  String get orLabel => 'ou';

  @override
  String get dietTitle => 'Que manges-tu ?';

  @override
  String get dietOmnivore => 'De tout';

  @override
  String get dietVegetarian => 'Végétarien';

  @override
  String get dietVegan => 'Végan';

  @override
  String get dietPescatarian => 'Pescétarien';

  @override
  String get dietGlutenFree => 'Sans gluten';

  @override
  String get allergiesTitle => 'Des allergies ?';

  @override
  String get allergyNone => 'Aucune';

  @override
  String get allergyNuts => 'Fruits à coque';

  @override
  String get allergyDairy => 'Produits laitiers';

  @override
  String get allergyEggs => 'Œufs';

  @override
  String get allergyGluten => 'Gluten';

  @override
  String get allergySoy => 'Soja';

  @override
  String get allergyShellfish => 'Fruits de mer';

  @override
  String get goalTitle => 'Ton objectif';

  @override
  String get goalLose => 'Perdre du poids';

  @override
  String get goalMaintain => 'Se maintenir';

  @override
  String get goalGain => 'Prendre du muscle';

  @override
  String get caloriesTitle => 'Calories par jour';

  @override
  String caloriesValue(int value) {
    return '$value kcal';
  }

  @override
  String get finishSetup => 'Commencer à cuisiner';

  @override
  String get setupHint => 'Tu pourras tout changer plus tard.';

  @override
  String greetingMorning(String name) {
    return 'Bonjour, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Bon après-midi, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Bonsoir, $name';
  }

  @override
  String get homeSubtitle => 'On cuisine quoi aujourd\'hui ?';

  @override
  String get scanIngredients => 'Scanner les ingrédients';

  @override
  String get quickScan => 'Scan';

  @override
  String get quickPantry => 'Garde-manger';

  @override
  String get quickPlanner => 'Planning';

  @override
  String get quickChat => 'Chef IA';

  @override
  String get recommended => 'Recommandé pour toi';

  @override
  String get fromPantry => 'Depuis ton garde-manger';

  @override
  String get noPantryYet =>
      'Ajoute des ingrédients pour voir des recettes personnalisées';

  @override
  String get addProducts => 'Ajouter des produits';

  @override
  String get chefTip => 'Astuce du chef';

  @override
  String get scanTitle => 'Scanne tes ingrédients';

  @override
  String get scanSubtitle =>
      'Vise la tablette du frigo avec la caméra ou envoie une photo.';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get uploadPhoto => 'Envoyer une photo';

  @override
  String get useSample => 'Photo d\'exemple';

  @override
  String get analyzing => 'Analyse de tes ingrédients…';

  @override
  String get analyzingHint => 'Notre IA identifie ce qu\'il y a sur la photo.';

  @override
  String detectedTitle(int count) {
    return 'Nous avons trouvé $count ingrédients';
  }

  @override
  String get detectedSubtitle =>
      'Vérifie la liste et corrige ce qui ne va pas.';

  @override
  String get addIngredient => 'Ajouter un ingrédient';

  @override
  String get ingredientName => 'Nom de l\'ingrédient';

  @override
  String get findRecipes => 'Trouver des recettes';

  @override
  String get scanError =>
      'Impossible d\'analyser la photo. Réessaie ou ajoute les ingrédients à la main.';

  @override
  String get cameraUnavailable =>
      'La caméra n\'est pas disponible sur cet appareil. Envoie plutôt une photo.';

  @override
  String get suggestionsTitle => 'Recettes pour toi';

  @override
  String suggestionsSubtitle(int count) {
    return '$count idées avec tes ingrédients';
  }

  @override
  String get filterAll => 'Tout';

  @override
  String get filterQuick => 'Moins de 20 min';

  @override
  String get filterVegan => 'Végan';

  @override
  String get filterHighProtein => 'Riche en protéines';

  @override
  String get loadingRecipes => 'Chargement des recettes…';

  @override
  String get loadingList => 'Chargement…';

  @override
  String get liveBadge => 'API en direct';

  @override
  String get demoBadge => 'Données démo';

  @override
  String get noRecipesTitle => 'Pas encore de recettes';

  @override
  String get noRecipesBody => 'Ajoute encore quelques ingrédients et réessaie.';

  @override
  String get matchLabel => 'correspondance';

  @override
  String get noMissing => 'Tu as tout';

  @override
  String get ingredientsTitle => 'Ingrédients';

  @override
  String get stepsTitle => 'Étapes';

  @override
  String get youHave => 'Tu as';

  @override
  String get youNeed => 'Il te faut';

  @override
  String get nutritionTitle => 'Nutrition par portion';

  @override
  String get protein => 'Protéines';

  @override
  String get carbs => 'Glucides';

  @override
  String get fat => 'Lipides';

  @override
  String get calories => 'Calories';

  @override
  String get startCooking => 'Commencer à cuisiner';

  @override
  String get addMissingToList => 'Ajouter le manquant à la liste';

  @override
  String get addedToList => 'Ajouté à ta liste de courses';

  @override
  String get servingsLabel => 'Portions';

  @override
  String get difficultyEasy => 'Facile';

  @override
  String get difficultyMedium => 'Moyen';

  @override
  String get difficultyHard => 'Difficile';

  @override
  String get recipeNotFound => 'Recette introuvable';

  @override
  String stepOf(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get timerLabel => 'Minuteur';

  @override
  String get startTimer => 'Lancer le minuteur';

  @override
  String get pauseTimer => 'Pause';

  @override
  String get nextStep => 'Étape suivante';

  @override
  String get previousStep => 'Retour';

  @override
  String get finishCooking => 'Terminer la cuisine';

  @override
  String get cookingDoneTitle => 'Bon appétit !';

  @override
  String get cookingDoneBody =>
      'Régale-toi ! Ta liste de courses a été mise à jour.';

  @override
  String get ratePrompt => 'Alors, c\'était comment ?';

  @override
  String get backToHome => 'Retour à l\'accueil';

  @override
  String get timerDone => 'C\'est prêt !';

  @override
  String get shoppingTitle => 'Liste de courses';

  @override
  String shoppingProgress(int checked, int total) {
    return '$checked achetés sur $total';
  }

  @override
  String get shoppingEmpty => 'Ta liste est vide';

  @override
  String get shoppingEmptyBody =>
      'Ajoute les ingrédients manquants depuis n\'importe quelle recette.';

  @override
  String get categoryProduce => 'Fruits et légumes';

  @override
  String get categoryDairy => 'Laitiers et œufs';

  @override
  String get categoryPantry => 'Épicerie';

  @override
  String get categoryOther => 'Autres';

  @override
  String get alreadyAtHome => 'Déjà à la maison';

  @override
  String get clearChecked => 'Vider les achats';

  @override
  String get addItemTitle => 'Ajouter un article';

  @override
  String get itemName => 'Nom de l\'article';

  @override
  String get addToList => 'À la liste';

  @override
  String get shoppingAtHomeHint =>
      'Ces articles sont déjà dans ton garde-manger';

  @override
  String get noItems => 'Aucun article';

  @override
  String get plannerTitle => 'Planning des repas';

  @override
  String get plannerSubtitle => 'Ta semaine en un coup d\'œil';

  @override
  String get breakfast => 'Petit-déjeuner';

  @override
  String get lunch => 'Déjeuner';

  @override
  String get dinner => 'Dîner';

  @override
  String get addMeal => 'Ajouter un repas';

  @override
  String get generatePlan => 'Générer le planning';

  @override
  String get planGenerated => 'Ta semaine est planifiée';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileSubtitle => 'Préférences et compte';

  @override
  String get languageLabel => 'Langue';

  @override
  String get dataSourceLabel => 'Source de données';

  @override
  String get historyTitle => 'Historique de cuisine';

  @override
  String get historySubtitle => 'Tout ce que tu as cuisiné, jour par jour';

  @override
  String get historyEmpty =>
      'Rien pour l\'instant. Termine une recette en mode cuisine et elle apparaîtra ici.';

  @override
  String get dataSourceDemo => 'Données démo';

  @override
  String get dataSourceApi => 'API en direct';

  @override
  String get dataSourceHint =>
      'La démo marche hors ligne. L\'API en direct parle au serveur NestJS de ton réseau.';

  @override
  String get dataSourceDemoHint =>
      'Recettes intégrées ; pas besoin de serveur.';

  @override
  String get dataSourceApiHint =>
      'Recettes et reconnaissance photo depuis l\'API NestJS.';

  @override
  String get apiEnabled => 'API en direct activée';

  @override
  String get apiUnreachable =>
      'Impossible de joindre l\'API. Vérifie que le serveur tourne.';

  @override
  String get apiSyncFailed =>
      'Synchronisation impossible — affichage des données locales.';

  @override
  String get dietLabel => 'Régime';

  @override
  String get allergiesLabel => 'Allergies';

  @override
  String get goalLabel => 'Objectif';

  @override
  String get notificationsLabel => 'Notifications';

  @override
  String get aboutLabel => 'À propos de Suppercook';

  @override
  String get aboutBody =>
      'Suppercook est ton compagnon de cuisine intelligent. Il transforme les ingrédients que tu as déjà en recettes, en planning et en liste de courses sans doublons.';

  @override
  String get resetDemo => 'Réinitialiser la démo';

  @override
  String get resetDemoBody =>
      'Cela efface ton garde-manger, ta liste de courses et l\'état de l\'onboarding.';

  @override
  String get resetDialogTitle => 'Réinitialiser la démo ?';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get recipesCooked => 'Recettes cuisinées';

  @override
  String get savedRecipes => 'Enregistrées';

  @override
  String get savedTitle => 'Recettes enregistrées';

  @override
  String get savedSubtitle => 'Tout ce que tu as mis de côté';

  @override
  String get savedEmpty =>
      'Rien d\'enregistré. Touche le marque-page d\'une recette pour la garder ici.';

  @override
  String get settingsSection => 'Préférences';

  @override
  String get accountSection => 'Compte';

  @override
  String get languageChanged => 'Langue mise à jour';

  @override
  String get pantryTitle => 'Mon garde-manger';

  @override
  String pantrySubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits à la maison',
      one: '1 produit à la maison',
    );
    return '$_temp0';
  }

  @override
  String get pantryEmpty => 'Ton garde-manger est vide';

  @override
  String get pantryEmptyBody =>
      'Scanne ton frigo ou ajoute des produits à la main.';

  @override
  String get addProduct => 'Ajouter un produit';

  @override
  String get productName => 'Nom du produit';

  @override
  String get deleteItem => 'Supprimer';

  @override
  String get addToPantry => 'Au garde-manger';

  @override
  String get pantryUpdated => 'Garde-manger mis à jour';

  @override
  String get emptyPantryCta => 'Scanner des produits';

  @override
  String get chatTitle => 'Chef IA';

  @override
  String get chatSubtitle => 'Cuisine avec ce que tu as';

  @override
  String get chatGreeting =>
      'Salut ! Dis-moi ce qu\'il y a dans ton frigo ou demande une recette. Je n\'utiliserai que tes ingrédients.';

  @override
  String get chatHint => 'Demande une recette…';

  @override
  String get chatSuggestion1 => 'Que puis-je cuisiner avec du saumon ?';

  @override
  String get chatSuggestion2 => 'Idées de dîner riches en protéines';

  @override
  String get chatSuggestion3 => 'Déjeuner végan rapide';

  @override
  String get chatTyping => 'Suppercook réfléchit…';

  @override
  String chatMockReply(String title, int minutes, String ingredients) {
    return 'Voilà une idée : $title. Compte environ $minutes minutes avec $ingredients. Tu veux la recette complète ?';
  }

  @override
  String get chatSend => 'Envoyer';

  @override
  String get chatApiError =>
      'L\'assistant est injoignable. Vérifie le mode API en direct dans le profil.';

  @override
  String chatFollowUp(String title) {
    return 'Comment cuisiner $title ?';
  }

  @override
  String get navHome => 'Accueil';

  @override
  String get navPlanner => 'Planning';

  @override
  String get navScan => 'Scan';

  @override
  String get navShopping => 'Courses';

  @override
  String get navProfile => 'Profil';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get removeMeal => 'Retirer le repas';

  @override
  String get authInvalidEmail => 'Entre une adresse e-mail valide';

  @override
  String get authShortPassword =>
      'Le mot de passe doit faire au moins 8 caractères';

  @override
  String get authFailed =>
      'Connexion impossible. Vérifie e-mail et mot de passe.';

  @override
  String get emailTaken =>
      'Cet e-mail est déjà enregistré — essaie de te connecter.';

  @override
  String get authNetworkError =>
      'Serveur injoignable. Vérifie que l\'API tourne.';

  @override
  String get signedOutMessage =>
      'Déconnecté. Tes données restent sur cet appareil.';

  @override
  String get confirmPasswordLabel => 'Confirme le mot de passe';

  @override
  String get passwordsDontMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get verifyTitle => 'Regarde ta boîte mail';

  @override
  String verifySubtitle(String email) {
    return 'Nous avons envoyé un code à 6 chiffres à $email';
  }

  @override
  String get verifyCodeHint => 'Entre le code';

  @override
  String get verifyButton => 'Confirmer l\'e-mail';

  @override
  String get resendCode => 'Renvoyer le code';

  @override
  String get codeResent => 'Un nouveau code arrive';

  @override
  String get verifyFailed => 'Code faux ou expiré. Réessaie.';

  @override
  String get emailVerifiedDone => 'E-mail confirmé — bienvenue !';

  @override
  String get accountNotVerified =>
      'Confirme d\'abord ton e-mail. Entre le code que nous t\'avons envoyé.';

  @override
  String get skillTitle => 'À quel point te débrouilles-tu en cuisine ?';

  @override
  String get skillBeginner => 'Je débute';

  @override
  String get skillIntermediate => 'Je cuisine parfois';

  @override
  String get skillAdvanced => 'Cuisinier confirmé';

  @override
  String get householdTitle => 'Pour combien de personnes cuisines-tu ?';

  @override
  String householdValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes',
      one: '1 personne',
    );
    return '$_temp0';
  }

  @override
  String get dislikesTitle => 'Ingrédients que tu n\'aimes pas';

  @override
  String get dislikesHint => 'Séparés par des virgules, ex. olives, coriandre';

  @override
  String get cuisinesTitle => 'Cuisines préférées';

  @override
  String get cuisineItalian => 'Italienne';

  @override
  String get cuisineAsian => 'Asiatique';

  @override
  String get cuisineGerman => 'Allemande';

  @override
  String get cuisineRussian => 'Russe';

  @override
  String get cuisineMediterranean => 'Méditerranéenne';

  @override
  String get cuisineMexican => 'Mexicaine';

  @override
  String get homeAiCardTitle => 'Demande au chef IA';

  @override
  String get homeAiCardSubtitle => 'Des recettes avec ce que tu as déjà';

  @override
  String get aiCardCta => 'Demander';

  @override
  String get editProfile => 'Modifier les préférences';

  @override
  String cookingStepProgress(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get editProduct => 'Modifier le produit';

  @override
  String get quantityLabel => 'Quantité';
}
