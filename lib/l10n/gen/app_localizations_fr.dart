// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Leveling Solo';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get commonAdd => 'Ajouter';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonNotNow => 'Pas maintenant';

  @override
  String get commonAllow => 'Autoriser';

  @override
  String get commonToday => 'Aujourd’hui';

  @override
  String get commonYesterday => 'Hier';

  @override
  String commonLevel(int level) {
    return 'Niveau $level';
  }

  @override
  String commonXp(int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '$xpString XP';
  }

  @override
  String commonKcal(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString kcal';
  }

  @override
  String commonGrams(int value) {
    return '$value g';
  }

  @override
  String commonMinutes(int count) {
    return '$count min';
  }

  @override
  String commonDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String commonWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semaines',
      one: '$count semaine',
    );
    return '$_temp0';
  }

  @override
  String get commonSomethingWrong => 'Un problème est survenu. Réessaie.';

  @override
  String get financeKindIncome => 'Revenu';

  @override
  String get financeKindExpense => 'Dépense';

  @override
  String get financeKindTransfer => 'Épargne';

  @override
  String get financeCategorySalary => 'Salaire';

  @override
  String get financeCategoryBusiness => 'Activité pro';

  @override
  String get financeCategoryInvestment => 'Placements';

  @override
  String get financeCategoryGift => 'Cadeau';

  @override
  String get financeCategoryFood => 'Alimentation';

  @override
  String get financeCategoryHousing => 'Logement';

  @override
  String get financeCategoryTransport => 'Transports';

  @override
  String get financeCategoryBills => 'Factures';

  @override
  String get financeCategoryShopping => 'Achats';

  @override
  String get financeCategoryHealth => 'Santé';

  @override
  String get financeCategoryFun => 'Loisirs';

  @override
  String get financeCategoryEducation => 'Éducation';

  @override
  String get financeCategoryOther => 'Autre';

  @override
  String get financeCategorySavings => 'Épargne & placements';

  @override
  String get financeSettingsTitle => 'Budget et devise';

  @override
  String financeAlertOverCap(String category, String spent, String cap) {
    return '$category dépasse son plafond ($spent / $cap).';
  }

  @override
  String financeAlertNearCap(String category, String spent, String cap) {
    return '$category approche de son plafond ($spent / $cap).';
  }

  @override
  String get financeAlertSpendingAboveIncome =>
      'Tu as dépensé plus que ce que tu as gagné ce mois-ci.';

  @override
  String financeCriteriaLoggingDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Note tes transactions au moins $days jours par mois',
      one: 'Note tes transactions au moins $days jour par mois',
    );
    return '$_temp0';
  }

  @override
  String financeCriteriaSavingsRate(int percent) {
    return 'Garde au moins $percent % de tes revenus';
  }

  @override
  String financeCriteriaMinSavings(String amount) {
    return 'Épargne au moins $amount par mois';
  }

  @override
  String get financeCriteriaCaps => 'Respecte chaque plafond de catégorie';

  @override
  String get financeCriteriaTransfer =>
      'Verse de l’argent sur ton épargne ou tes placements';

  @override
  String get financeCriteriaPassiveIncome =>
      'Tes revenus de placements couvrent un mois de dépenses essentielles';

  @override
  String financeNextLevelHeading(int level, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Pour atteindre le niveau $level, tiens $months mois d’affilée :',
      one: 'Pour atteindre le niveau $level, tiens $months mois d’affilée :',
    );
    return '$_temp0';
  }

  @override
  String financeFirstMonthPending(String month) {
    return 'Ton premier mois complet compte — vérification le 1er $month.';
  }

  @override
  String financeQualifyingMonths(int count, int total, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other:
          'Mois validés d’affilée : $count/$total (dernière vérification : $date).',
      one:
          'Mois validés d’affilée : $count/$total (dernière vérification : $date).',
    );
    return '$_temp0';
  }

  @override
  String financeLevelUpSnack(int level) {
    return 'Niveau financier supérieur ! Te voilà au niveau $level.';
  }

  @override
  String financeClaimLevel(int level) {
    return 'Passer au niveau $level';
  }

  @override
  String get financeBreakdownTitle => 'Où va ton argent';

  @override
  String get financeAllTags => 'Tous les tags';

  @override
  String get financeNoSpendingThisMonth =>
      'Aucune dépense enregistrée ce mois-ci.';

  @override
  String financeBreakdownLegend(String category, String amount, int percent) {
    return '$category · $amount ($percent %)';
  }

  @override
  String get financeTopSpendingTags => 'Tags les plus coûteux';

  @override
  String get financeIncomeVsSpending => 'Revenus vs dépenses';

  @override
  String get financePreviousMonth => 'Mois précédent';

  @override
  String get financeNextMonth => 'Mois suivant';

  @override
  String get financeStatIncome => 'Revenus';

  @override
  String get financeStatSpent => 'Dépensé';

  @override
  String get financeStatSaved => 'Épargné / investi';

  @override
  String get financeSpendingBudget => 'Budget dépenses';

  @override
  String get financeSavingsGoal => 'Objectif d’épargne';

  @override
  String get financeBackToThisMonth => 'Revenir au mois en cours';

  @override
  String get financeNoTransactions =>
      'Aucune transaction enregistrée pour l’instant.';

  @override
  String financeNoTransactionsForTag(String tag) {
    return 'Aucune transaction trouvée pour le tag « $tag ».';
  }

  @override
  String get financeCurrencyDetectFailed =>
      'Impossible de détecter une devise pour la région de cet appareil. Choisis-en une ci-dessous.';

  @override
  String financeCurrencySetFromRegion(String code) {
    return 'Devise définie sur $code d’après la région de ton appareil.';
  }

  @override
  String get financeMonthlySpendingBudget => 'Budget de dépenses mensuel';

  @override
  String get financeMonthlySavingsGoal => 'Objectif d’épargne mensuel';

  @override
  String get financeSavingsAboveBudgetWarning =>
      'Ton objectif d’épargne dépasse ton budget de dépenses — vérifie les deux.';

  @override
  String financeCurrencyLabel(String code, String symbol) {
    return 'Devise · $code ($symbol)';
  }

  @override
  String get financeCurrencyChangeNote =>
      'Changer de devise ne modifie que l’affichage des objectifs — les transactions passées gardent leur devise d’origine.';

  @override
  String get financeUseDeviceRegion => 'Utiliser la région de l’appareil';

  @override
  String get financeAddTransactionTitle => 'Ajouter une transaction';

  @override
  String get financeTransferExplainer =>
      'Argent placé sur ton épargne, un dépôt ou des investissements. Ce n’est pas une dépense — ça compte dans ce que tu gardes.';

  @override
  String get financeAmountLabel => 'Montant';

  @override
  String get financeAmountWholeError => 'Saisis un montant entier';

  @override
  String financeAmountDecimalsError(int digits) {
    String _temp0 = intl.Intl.pluralLogic(
      digits,
      locale: localeName,
      other: 'Saisis un montant avec $digits décimales maximum',
      one: 'Saisis un montant avec $digits décimale maximum',
    );
    return '$_temp0';
  }

  @override
  String get financeAmountPositiveError => 'Saisis un montant supérieur à zéro';

  @override
  String get financeCategoryLabel => 'Catégorie';

  @override
  String get financeSubcategoryLabel => 'Sous-catégorie';

  @override
  String get financePopularTags => 'Tags populaires';

  @override
  String get financeCustomTagLabel => 'Tag perso';

  @override
  String get financeCustomTagHint => 'ex. déjeuner d’équipe';

  @override
  String get financeNoteLabel => 'Note (facultative)';

  @override
  String get financeNoteHint => 'ex. Déjeuner avec l’équipe';

  @override
  String get financeAddIncome => 'Ajouter un revenu';

  @override
  String get financeAddExpense => 'Ajouter une dépense';

  @override
  String get financeAddSavings => 'Ajouter à l’épargne';

  @override
  String get financeCapReachedTitle => 'Plafond mensuel atteint';

  @override
  String financeCapReachedBody(String category, String cap, int level) {
    return '$category a un plafond mensuel de $cap au niveau $level, et cette dépense le dépasse. Respecter les plafonds fait partie des conditions pour atteindre le niveau suivant.';
  }

  @override
  String get financeCapReview => 'Revoir';

  @override
  String get financeCapLogAnyway => 'Enregistrer quand même';

  @override
  String get financeEnterValidAmount => 'Saisis un montant valide';

  @override
  String get financeOnboardingHeadline => 'Définis ta base en 60 secondes';

  @override
  String get financeOnboardingIntro =>
      'Ton niveau de départ tient compte de tes revenus mensuels (60 %) et de ton solde bancaire (40 %), ajustés selon le coût de la vie là où tu habites. Il ne fixe que ton point de départ — chaque niveau suivant se gagne grâce à tes mois enregistrés.';

  @override
  String get financeOnboardingCurrencyChanged =>
      'Devise modifiée. Saisis à nouveau tes revenus et ton solde pour mettre à jour ton niveau de départ recommandé.';

  @override
  String get financeChooseCurrency => 'Choisis ta devise';

  @override
  String get financeMonthlyIncome => 'Revenus mensuels';

  @override
  String get financeMonthlyIncomeHint => 'ex. 50 000';

  @override
  String get financeBankBalance => 'Solde bancaire actuel';

  @override
  String get financeBankBalanceHint => 'ex. 120 000';

  @override
  String get financeOnboardingStart => 'Commencer mon parcours financier';

  @override
  String get financeOnboardingSkip =>
      'Passer pour l’instant (commencer au niveau 1)';

  @override
  String get financeOnboardingNextLevelsNote =>
      'Les niveaux suivants se gagnent avec tes mois enregistrés : suivi, taux d’épargne et respect des plafonds.';

  @override
  String get habitsScreenTitle => 'Habitudes';

  @override
  String get habitsNewHabitButton => 'Nouvelle habitude';

  @override
  String habitsDueTodayProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done/$total habitudes du jour faites',
      one: '$done/$total habitude du jour faite',
    );
    return '$_temp0';
  }

  @override
  String get habitsEmptyTitle =>
      'Commence par une habitude trop facile pour échouer';

  @override
  String get habitsEmptyBody =>
      'Réduis-la à moins de 2 minutes. La régularité bat l’intensité.';

  @override
  String get habitsDetailTitle => 'Habitude';

  @override
  String get habitsNotFound => 'Habitude introuvable';

  @override
  String habitsLevelWithTitle(int level, String title) {
    return 'Niveau $level · $title';
  }

  @override
  String habitsCurrentStreakLabel(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'week': 'Série actuelle (semaines)',
      'other': 'Série actuelle (jours)',
    });
    return '$_temp0';
  }

  @override
  String habitsLongestStreakLabel(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'week': 'Meilleure série (semaines)',
      'other': 'Meilleure série (jours)',
    });
    return '$_temp0';
  }

  @override
  String get habitsLevelProgressTitle => 'Progression du niveau';

  @override
  String get habitsMaxLevelNote => 'Niveau max — protège ta série.';

  @override
  String habitsLevelProgressDays(int progress, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return '$progress/$_temp0';
  }

  @override
  String habitsLevelProgressWeeks(int progress, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semaines',
      one: '$count semaine',
    );
    return '$progress/$_temp0';
  }

  @override
  String get habitsLeveledUpSnack =>
      'Niveau supérieur ! Nouveau défi débloqué.';

  @override
  String habitsLevelUpButton(int level) {
    return 'Passer au niv. $level';
  }

  @override
  String habitsDropLevelSuggested(int level) {
    return 'Raté deux fois — redescendre au niv. $level';
  }

  @override
  String habitsDropLevelButton(int level) {
    return 'Redescendre au niv. $level';
  }

  @override
  String get habitsIfThenTitle => 'Plan B Si-Alors';

  @override
  String get habitsCompleteForToday => 'Valider aujourd’hui';

  @override
  String get habitsCompletedToday => 'Fait aujourd’hui';

  @override
  String get habitsArchiveHabit => 'Archiver l’habitude';

  @override
  String habitsDropLevelDialogTitle(int level) {
    return 'Redescendre au niveau $level ?';
  }

  @override
  String get habitsDropLevelDialogBody =>
      'Mieux vaut une petite habitude tenue qu’une grande qu’on saute. La progression du niveau repart de zéro ; l’XP gagnée reste.';

  @override
  String get habitsDropLevelConfirm => 'Redescendre d’un niveau';

  @override
  String get habitsLevelPathTitle => 'Le parcours des niveaux';

  @override
  String get habitsEditorTitleNew => 'Nouvelle habitude';

  @override
  String get habitsEditorTitleEdit => 'Modifier l’habitude';

  @override
  String get habitsNameLabel => 'Nom de l’habitude';

  @override
  String get habitsNameHint => 'ex. 1 pompe au réveil';

  @override
  String get habitsNameRequired => 'Donne-lui un nom';

  @override
  String get habitsCategoryLabel => 'Catégorie';

  @override
  String get habitsScheduleLabel => 'Fréquence';

  @override
  String get habitsScheduleDaily => 'Quotidien';

  @override
  String get habitsSchedulePerWeek => 'Par semaine';

  @override
  String get habitsScheduleWeekdays => 'Jours fixes';

  @override
  String habitsTimesPerWeek(int times) {
    String _temp0 = intl.Intl.pluralLogic(
      times,
      locale: localeName,
      other: '$times× par semaine',
    );
    return '$_temp0';
  }

  @override
  String get habitsStartsAtLevelOne =>
      'Chaque habitude commence au niveau 1 — monte de niveau en la tenant.';

  @override
  String get habitsTargetMinutesLabel => 'Objectif en minutes';

  @override
  String get habitsAnchorLabel => 'Ancrage (empilement d’habitudes)';

  @override
  String get habitsAnchorHint => 'Après avoir versé mon café du matin…';

  @override
  String get habitsIfThenLabel => 'Plan de secours Si-Alors';

  @override
  String get habitsIfThenHint =>
      'Si je suis en voyage, alors je ferai 10 squats.';

  @override
  String get habitsAddReminder => 'Ajouter un rappel';

  @override
  String habitsReminderAt(String time) {
    return 'Rappel à $time';
  }

  @override
  String get habitsSaveChanges => 'Enregistrer les modifications';

  @override
  String get habitsCreateHabit => 'Créer l’habitude';

  @override
  String habitsCardSubtitle(int level, String title, String schedule) {
    return 'Niv. $level · $title · $schedule';
  }

  @override
  String habitsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Série de $count jours',
      one: 'Série de $count jour',
      zero: 'Pas encore de série',
    );
    return '$_temp0';
  }

  @override
  String habitsStreakWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Série de $count semaines',
      one: 'Série de $count semaine',
      zero: 'Pas encore de série',
    );
    return '$_temp0';
  }

  @override
  String get habitsReadyToLevelUp => 'Prête à monter de niveau';

  @override
  String get habitsNudgeMissedTwice =>
      'Raté deux fois — descends d’un niveau au lieu d’abandonner.';

  @override
  String get habitsNudgeMissedOnce =>
      'Raté une fois — ne rate jamais deux fois.';

  @override
  String get habitsHistoryTitle => 'Historique';

  @override
  String habitsHistorySummary(int done, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: 'Faite $done fois ces $weeks dernières semaines',
      one: 'Faite $done fois ces $weeks dernières semaines',
    );
    return '$_temp0';
  }

  @override
  String get habitsLegendDone => 'Fait';

  @override
  String get habitsLegendNotDone => 'Pas fait';

  @override
  String get habitsLegendRestDay => 'Jour de repos';

  @override
  String get habitsScheduleEveryDay => 'Tous les jours';

  @override
  String habitsLevelUpRequirementWeekly(int times, int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other:
          'Fais-la $times× par semaine pendant $periods semaines d’affilée. Un raté est pardonné ; deux de suite remettent la progression à zéro.',
      one:
          'Fais-la $times× par semaine pendant $periods semaine d’affilée. Un raté est pardonné ; deux de suite remettent la progression à zéro.',
    );
    return '$_temp0';
  }

  @override
  String habitsLevelUpRequirementWeekdays(int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other:
          'Valide $periods jours prévus d’affilée. Un raté est pardonné ; deux de suite remettent la progression à zéro.',
      one:
          'Valide $periods jour prévu d’affilée. Un raté est pardonné ; deux de suite remettent la progression à zéro.',
    );
    return '$_temp0';
  }

  @override
  String habitsLevelUpRequirementDaily(int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other:
          'Fais-la $periods jours d’affilée. Un raté est pardonné ; deux de suite remettent la progression à zéro.',
      one:
          'Fais-la $periods jour d’affilée. Un raté est pardonné ; deux de suite remettent la progression à zéro.',
    );
    return '$_temp0';
  }

  @override
  String get habitsCategoryFitness => 'Forme';

  @override
  String get habitsCategoryLearning => 'Focus & apprentissage';

  @override
  String get habitsCategoryMindfulness => 'Pleine conscience';

  @override
  String get habitsCategoryOrganization => 'Organisation';

  @override
  String get habitsLevel1Title => 'Micro-habitudes';

  @override
  String get habitsLevel1Goal =>
      'Construire ton identité sans compter sur la volonté. Moins de 2 minutes.';

  @override
  String get habitsLevel1Activity =>
      'Réduis l’habitude à son strict minimum — 1 pompe, 1 page, 3 respirations, 1 objet rangé.';

  @override
  String get habitsLevel2Title => 'Ancrage & empilement';

  @override
  String get habitsLevel2Goal =>
      'Relier une habitude de 5 à 10 minutes à une routine déjà automatique.';

  @override
  String get habitsLevel2Activity =>
      'Utilise l’empilement d’habitudes : « Après [ancrage], je ferai [nouvelle habitude]. » 5 à 10 minutes.';

  @override
  String get habitsLevel3Title => 'Bloc de concentration';

  @override
  String get habitsLevel3Goal =>
      'Passer à un vrai bloc de 20 à 30 minutes, sans distraction.';

  @override
  String get habitsLevel3Activity =>
      'Protège un bloc chronométré de 20 à 30 minutes, notifications coupées avant de lancer le chrono.';

  @override
  String get habitsLevel4Title => 'Le boss final';

  @override
  String get habitsLevel4Goal =>
      'Passer à pleine capacité, avec un suivi et un plan de secours Si-Alors.';

  @override
  String get habitsLevel4Activity =>
      'Fais une séance complète de 45 à 60 minutes. Ajoute un plan « Si-Alors » pour que l’habitude survive au chaos.';

  @override
  String get habitsReminderTitle => 'Garde ta série en vie 🔥';

  @override
  String habitsReminderBody(String habitName, String levelTitle) {
    return '$habitName — $levelTitle';
  }

  @override
  String get habitsRemoveReminder => 'Supprimer le rappel';

  @override
  String get healthTitle => 'Santé';

  @override
  String get healthTodaysNutrition => 'Nutrition du jour';

  @override
  String get healthCalories => 'Calories';

  @override
  String get healthProtein => 'Protéines';

  @override
  String get healthCarbs => 'Glucides';

  @override
  String get healthFat => 'Lipides';

  @override
  String get healthAddFood => 'Ajouter un aliment';

  @override
  String get healthNoFoodToday => 'Aucun aliment enregistré aujourd’hui.';

  @override
  String healthActivityCardTitle(int level) {
    return 'Activité · Niveau $level';
  }

  @override
  String healthActivitiesThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cette semaine',
    );
    return '$_temp0';
  }

  @override
  String healthActivityProgress(int progress, int target, String rule) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$progress / $target jours validés · $rule',
      one: '$progress / $target jour validé · $rule',
    );
    return '$_temp0';
  }

  @override
  String healthActivityLevelUpSnack(int level) {
    return 'Niveau d’activité supérieur ! Te voilà au niveau $level.';
  }

  @override
  String healthActivityLevelUpButton(int level) {
    return 'Passer au niveau $level';
  }

  @override
  String get healthLogActivity => 'Enregistrer une activité';

  @override
  String get healthNoActivity =>
      'Aucune séance d’activité enregistrée pour l’instant.';

  @override
  String healthActivitySessionSummary(
    int minutes,
    String intensity,
    DateTime date,
  ) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$minutes min · $intensity · $dateString';
  }

  @override
  String get healthFoodName => 'Nom de l’aliment';

  @override
  String get healthFoodNameHint => 'ex. Bowl de poulet grillé';

  @override
  String get healthFoodNameRequired => 'Donne-lui un nom';

  @override
  String get healthProteinGrams => 'Protéines (g)';

  @override
  String get healthCarbsGrams => 'Glucides (g)';

  @override
  String get healthFatGrams => 'Lipides (g)';

  @override
  String get healthActivity => 'Activité';

  @override
  String get healthActivityLabelOptional => 'Nom (facultatif)';

  @override
  String get healthActivityLabelHint => 'ex. Tour du parc le matin';

  @override
  String get healthDuration => 'Durée';

  @override
  String get healthSessionQualifies =>
      'Compte pour la progression de ton niveau d’activité.';

  @override
  String healthSessionTip(int minutes) {
    return 'Astuce : $minutes minutes ou plus comptent pour ta progression.';
  }

  @override
  String get healthIntensity => 'Intensité';

  @override
  String get healthNotesOptional => 'Notes (facultatives)';

  @override
  String get healthLogSession => 'Enregistrer la séance';

  @override
  String get healthDailyCalories => 'Calories par jour';

  @override
  String get healthDailyProtein => 'Protéines par jour';

  @override
  String get healthSaveTargets => 'Enregistrer les objectifs';

  @override
  String get healthMealBreakfast => 'Petit-déjeuner';

  @override
  String get healthMealLunch => 'Déjeuner';

  @override
  String get healthMealDinner => 'Dîner';

  @override
  String get healthMealSnack => 'Collation';

  @override
  String get healthActivityTypeWalking => 'Marche';

  @override
  String get healthActivityTypeRunning => 'Course';

  @override
  String get healthActivityTypeCycling => 'Vélo';

  @override
  String get healthActivityTypeSwimming => 'Natation';

  @override
  String get healthActivityTypeStrength => 'Musculation';

  @override
  String get healthActivityTypeMobility => 'Mobilité';

  @override
  String get healthActivityTypeSports => 'Sport';

  @override
  String get healthActivityTypeOther => 'Autre';

  @override
  String get healthIntensityLight => 'Légère';

  @override
  String get healthIntensityModerate => 'Modérée';

  @override
  String get healthIntensityVigorous => 'Intense';

  @override
  String get healthActivityLevel1Title => 'Fondations & habitudes';

  @override
  String get healthActivityLevel1Focus =>
      'Sors de la sédentarité : marches quotidiennes de 10 à 15 min, pauses actives, du mouvement intégré à ta journée.';

  @override
  String get healthActivityLevel1Rule =>
      'Bouge pendant 7 jours validés, puis monte de niveau.';

  @override
  String get healthActivityLevel2Title => 'Bâtir ton endurance';

  @override
  String get healthActivityLevel2Focus =>
      'Marche rapide 20 à 30 min, 4 à 5 jours/semaine ; ajoute de la natation ou du vélo à faible impact.';

  @override
  String get healthActivityLevel2Rule =>
      'Maintiens ta base d’endurance pendant 14 jours validés.';

  @override
  String get healthActivityLevel3Title => 'Force fonctionnelle';

  @override
  String get healthActivityLevel3Focus =>
      'Circuits au poids du corps 2 à 3 jours/semaine : squats, pompes inclinées, ponts fessiers, gainage.';

  @override
  String get healthActivityLevel3Rule =>
      'Garde le mix cardio + renfo pendant 20 jours validés.';

  @override
  String get healthActivityLevel4Title => 'Zone santé optimale';

  @override
  String get healthActivityLevel4Focus =>
      '150 min de cardio modéré/semaine + 2 séances de renforcement complet.';

  @override
  String get healthActivityLevel4Rule =>
      'L’optimisation ne s’arrête jamais — protège ta routine.';

  @override
  String get appDataResetNotice =>
      'Les données de cet appareil étaient illisibles et ont été réinitialisées. Si tu utilises un compte, ta progression est en cours de restauration depuis ta sauvegarde.';

  @override
  String get appSaveFailedNotice =>
      'Tes dernières modifications n’ont pas pu être enregistrées sur cet appareil. Vérifie l’espace de stockage disponible.';

  @override
  String get appStartingUp => 'Démarrage…';

  @override
  String get appStartupFailed => 'Échec du démarrage';

  @override
  String get appUnknownError => 'Erreur inconnue';

  @override
  String get appHabitNotFound => 'Habitude introuvable.';

  @override
  String get appQuestNotFound => 'Quête introuvable.';

  @override
  String get categoryFinances => 'Argent';

  @override
  String get categoryHealth => 'Santé';

  @override
  String get categoryHabits => 'Habitudes';

  @override
  String get categoryCustom => 'Quêtes';

  @override
  String get categoryFinancesTagline => 'De la stabilité à la richesse';

  @override
  String get categoryHealthTagline => 'Alimentation & activité physique';

  @override
  String get categoryHabitsTagline =>
      'Forge ton identité, dépasse tes résistances';

  @override
  String get categoryCustomTagline => 'Tes propres quêtes';

  @override
  String get rankAwakened => 'Éveillé';

  @override
  String get rankSeeker => 'Explorateur';

  @override
  String get rankAdept => 'Adepte';

  @override
  String get rankVeteran => 'Vétéran';

  @override
  String get rankElite => 'Élite';

  @override
  String get rankSovereign => 'Souverain';

  @override
  String rankBadgeLabel(String letter, String title) {
    return 'Rang $letter · $title';
  }

  @override
  String rankNextAt(String letter, int level) {
    return 'Rang $letter au niveau $level';
  }

  @override
  String get sharedNotFoundTitle => 'Introuvable';

  @override
  String get sharedPageNotFound => 'Cette page n’existe pas.';

  @override
  String get sharedLevelRingLabel => 'NIV';

  @override
  String sharedXpProgress(int current, int total) {
    return '$current/$total XP';
  }

  @override
  String sharedValueOfTarget(String value, String target) {
    return '$value / $target';
  }

  @override
  String get notifyAllowRemindersTitle => 'Autoriser les rappels ?';

  @override
  String notifyAllowRemindersBody(String appName) {
    return '$appName n’envoie que les rappels que tu as définis, à l’heure que tu choisis. Rien d’autre.';
  }

  @override
  String get notifyPermissionDenied =>
      'Les notifications sont désactivées. Tu peux les activer dans les réglages du système.';

  @override
  String get notifyChannelHabitsName => 'Rappels d’habitudes';

  @override
  String get notifyChannelHabitsDescription =>
      'Petits rappels pour garder ta série en vie';

  @override
  String get authNeedsConnection =>
      'Les comptes nécessitent une connexion internet. Réessaie plus tard.';

  @override
  String get authGoogleFailed => 'La connexion avec Google a échoué. Réessaie.';

  @override
  String get authInvalidEmail => 'Cette adresse e-mail semble invalide.';

  @override
  String get authWrongCredentials => 'E-mail ou mot de passe incorrect.';

  @override
  String get authEmailInUse => 'Un compte utilise déjà cet e-mail.';

  @override
  String get authWeakPassword =>
      'Utilise un mot de passe d’au moins 6 caractères.';

  @override
  String get authRecentLogin => 'Reconnecte-toi pour continuer.';

  @override
  String get authNetworkFailed =>
      'Pas de connexion. Réessaie une fois en ligne.';

  @override
  String get authTooManyRequests =>
      'Trop de tentatives. Patiente un instant et réessaie.';

  @override
  String get authFailed => 'Échec de l’authentification.';

  @override
  String get authLocalHero => 'Héros local';

  @override
  String get authGuestHero => 'Héros invité';

  @override
  String get authIntro =>
      'Connecte-toi pour sauvegarder ta progression et la retrouver sur tous tes appareils. Tout ce que tu as enregistré en tant qu’invité est conservé.';

  @override
  String get authContinueWithGoogle => 'Continuer avec Google';

  @override
  String get authEmailLabel => 'E-mail';

  @override
  String get authPasswordLabel => 'Mot de passe';

  @override
  String get authPleaseWait => 'Un instant…';

  @override
  String get authCreateAccount => 'Créer un compte';

  @override
  String get authSignIn => 'Se connecter';

  @override
  String get authHaveAccount => 'J’ai déjà un compte';

  @override
  String get authCreateNewAccount => 'Créer un nouveau compte';

  @override
  String get authAccountsUnavailable =>
      'Les comptes sont indisponibles pour le moment. Tu peux continuer à utiliser l’app — ta progression est enregistrée sur cet appareil.';

  @override
  String get authContinueAsGuest => 'Continuer en tant qu’invité';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileDefaultName => 'Héros';

  @override
  String get profileAccountSubtitleSignedIn =>
      'Sauvegarde, déconnexion, suppression du compte';

  @override
  String get profileAccountSubtitleGuest =>
      'Connecte-toi pour sauvegarder ta progression';

  @override
  String get accountTitle => 'Compte & synchro';

  @override
  String get accountDeleteTitle => 'Supprimer le compte';

  @override
  String get accountSignInOrCreate => 'Se connecter ou créer un compte';

  @override
  String get accountSignOut => 'Se déconnecter';

  @override
  String get accountSignOutConfirmTitle => 'Se déconnecter ?';

  @override
  String get accountSignOutConfirmBody =>
      'Ta progression reste dans ton compte. Cet appareil est réinitialisé et démarre une nouvelle session invité.';

  @override
  String get accountSignedOut => 'Déconnexion effectuée.';

  @override
  String get accountSignedIn => 'Compte connecté';

  @override
  String get accountBackedUpToAccount =>
      'Ta progression est sauvegardée sur ton compte.';

  @override
  String get accountGuest => 'Invité';

  @override
  String get accountGuestCloudBody =>
      'Ta progression est sauvegardée dans cette session invité. Connecte-toi pour la garder si tu réinstalles l’app ou changes d’appareil.';

  @override
  String get accountGuestLocalTitle => 'Invité (cet appareil uniquement)';

  @override
  String get accountGuestLocalBody =>
      'Ta progression est enregistrée sur cet appareil.';

  @override
  String get accountSyncOff =>
      'Synchro désactivée — ta progression est enregistrée sur cet appareil.';

  @override
  String get accountSyncOffline =>
      'Hors ligne — les modifications seront envoyées à la reconnexion.';

  @override
  String get accountSyncing => 'Synchronisation…';

  @override
  String get accountUpToDate => 'À jour.';

  @override
  String accountUpToDateAt(String time) {
    return 'À jour · $time';
  }

  @override
  String get accountSyncError =>
      'Certaines modifications ne sont pas encore envoyées — nouvelle tentative automatique.';

  @override
  String get accountSyncNow => 'Synchroniser';

  @override
  String get accountDeleteConfirmTitle =>
      'Supprimer le compte et les données ?';

  @override
  String get accountDeleteConfirmBody =>
      'Cette action supprime définitivement ton compte et tout ce que tu as enregistré — habitudes, santé, finances, quêtes et XP — du cloud et de cet appareil. C’est irréversible.';

  @override
  String get accountDeleteGoogleReauth =>
      'Tu devras te reconnecter avec Google pour confirmer.';

  @override
  String get accountConfirmPassword => 'Confirme ton mot de passe';

  @override
  String get accountDeleteForever => 'Supprimer définitivement';

  @override
  String get accountDeleted => 'Ton compte et tes données ont été supprimés.';

  @override
  String get accountDeleteFailed => 'La suppression a échoué. Réessaie.';

  @override
  String get accountDeleteDescription =>
      'Supprime ton compte et toutes les données enregistrées, du cloud et de cet appareil.';

  @override
  String get accountDeleteButton => 'Supprimer le compte et les données';

  @override
  String get privacyTitle => 'Politique de confidentialité';

  @override
  String get questsScreenTitle => 'Quêtes';

  @override
  String get questsArchivedHeader => 'Archivées';

  @override
  String get questsNewQuestButton => 'Nouvelle quête';

  @override
  String get questsDetailTitle => 'Détails de la quête';

  @override
  String get questsNotFound => 'Quête introuvable';

  @override
  String get questsDeleteDialogTitle => 'Supprimer la quête ?';

  @override
  String questsDeleteDialogBody(String title) {
    return 'Cela supprime « $title », toutes ses étapes et l’XP qu’elles ont rapportée.';
  }

  @override
  String questsLevelUpToast(int level) {
    return 'La quête monte de niveau ! Niveau $level — ajoute ses étapes.';
  }

  @override
  String get questsCompleteToast => 'Quête terminée ! 🏆';

  @override
  String questsLevelMilestonesHeader(int level) {
    return 'Étapes du niveau $level';
  }

  @override
  String get questsAddMilestoneLabel => 'Ajouter une étape';

  @override
  String get questsEarlierLevelsHeader => 'Niveaux précédents';

  @override
  String questsPastMilestone(int level, String title) {
    return 'Niv. $level · $title';
  }

  @override
  String questsCompletedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Quête terminée le $dateString.';
  }

  @override
  String get questsFinalLevelRequirement =>
      'Dernier niveau : termine toutes les étapes pour boucler la quête.';

  @override
  String questsLevelRequirement(int level, int nextLevel) {
    return 'Termine toutes les étapes du niveau $level pour atteindre le niveau $nextLevel.';
  }

  @override
  String questsLevelOfMax(int level, int maxLevel) {
    return 'Niveau $level sur $maxLevel';
  }

  @override
  String get questsCompletedButton => 'Terminée';

  @override
  String get questsCompleteQuestButton => 'Terminer la quête';

  @override
  String get questsLevelUpButton => 'Monter de niveau';

  @override
  String get questsArchiveQuestButton => 'Archiver la quête';

  @override
  String get questsDeleteQuestButton => 'Supprimer la quête';

  @override
  String get questsRenameMilestoneTitle => 'Renommer l’étape';

  @override
  String get questsMilestoneTitleLabel => 'Nom de l’étape';

  @override
  String get questsEditorEditTitle => 'Modifier la quête';

  @override
  String get questsEditorNewTitle => 'Nouvelle quête';

  @override
  String get questsTitleLabel => 'Titre de la quête';

  @override
  String get questsTitleHint => 'ex. Apprendre des solos de guitare';

  @override
  String get questsTitleRequired => 'Donne un titre à ta quête';

  @override
  String get questsDescriptionLabel => 'Description';

  @override
  String get questsDescriptionHint => 'À quoi ressemble la réussite ?';

  @override
  String get questsEditorMilestonesHelp =>
      'Termine-les toutes pour atteindre le niveau 2. Tu ajouteras les étapes du niveau suivant quand tu y seras.';

  @override
  String questsMilestoneNumberLabel(int number) {
    return 'Étape $number';
  }

  @override
  String get questsSaveChangesButton => 'Enregistrer les modifications';

  @override
  String get questsCreateQuestButton => 'Créer la quête';

  @override
  String get navToday => 'Aujourd’hui';

  @override
  String get navHabits => 'Habitudes';

  @override
  String get navHealth => 'Santé';

  @override
  String get navMoney => 'Argent';

  @override
  String get navQuests => 'Quêtes';

  @override
  String get undoAction => 'Annuler';

  @override
  String appRankGemLabel(String letter) {
    return 'Rang $letter';
  }

  @override
  String get appBackToToday => 'Retour à Aujourd’hui';

  @override
  String get habitsDisciplineLabel => 'Discipline';

  @override
  String habitsTodayDone(int done, int total) {
    return '$done sur $total faites';
  }

  @override
  String habitsCompleteHabitAction(String name) {
    return 'Valider $name';
  }

  @override
  String habitsDoneTodayStatus(String name) {
    return '$name, fait aujourd’hui';
  }

  @override
  String habitsDoneThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'faite $count fois cette semaine',
      two: 'faite deux fois cette semaine',
      one: 'faite une fois cette semaine',
    );
    return '$_temp0';
  }

  @override
  String habitsRestMeta(String schedule, String detail) {
    return '$schedule · $detail';
  }

  @override
  String habitsCompletedSnack(String name) {
    return '$name : fait pour aujourd’hui';
  }

  @override
  String habitsArchivedSnack(String name) {
    return 'Habitude archivée : $name';
  }

  @override
  String get habitsMoreOptions => 'Plus d’options';

  @override
  String get habitsFewerTimesPerWeek => 'Moins souvent';

  @override
  String get habitsMoreTimesPerWeek => 'Plus souvent';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsSubtitle => 'Thème, son et compagnon';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get settingsThemeSystem => 'Système';

  @override
  String get settingsThemeNight => 'Nuit';

  @override
  String get settingsThemeDay => 'Jour';

  @override
  String get settingsThemeHint =>
      '« Système » suit le mode clair ou sombre de ton appareil.';

  @override
  String get settingsFeedback => 'Sons et vibrations';

  @override
  String get settingsSound => 'Effets sonores';

  @override
  String get settingsSoundHint =>
      'Des sons doux quand tu termines quelque chose.';

  @override
  String get settingsSoundWebNote =>
      'Le son n’est pas encore disponible sur le web';

  @override
  String get settingsHaptics => 'Vibrations';

  @override
  String get settingsHapticsHint =>
      'De légères vibrations au toucher et lors des récompenses.';

  @override
  String get settingsCompanion => 'Compagnon';

  @override
  String settingsCompanionShow(String name) {
    return 'Afficher $name';
  }

  @override
  String settingsCompanionHint(String name) {
    return '$name laisse un petit mot gentil sur certains écrans.';
  }

  @override
  String get settingsPipName => 'Nom du compagnon';

  @override
  String get settingsPipNameHelper =>
      'S’enregistre dès que tu as fini d’écrire.';

  @override
  String settingsPipNameSaved(String name) {
    return 'Va pour $name.';
  }

  @override
  String get settingsAccountSection => 'Compte et confidentialité';

  @override
  String get profileStatus => 'Statut';

  @override
  String get profileLevelLabel => 'Niveau';

  @override
  String profileXpProgress(int current, int total) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$currentString / $totalString XP';
  }

  @override
  String profileXpToNext(int xp, int level) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '$xpString XP avant le niveau $level';
  }

  @override
  String get profileXpByArea => 'XP par domaine';

  @override
  String get profileBadges => 'Badges';

  @override
  String profileBadgesCount(int earned, int total) {
    return '$earned sur $total';
  }

  @override
  String get profileBadgesSeeAll => 'Tout voir';

  @override
  String get profileBadgesEmpty => 'Ton premier badge n’est qu’à un petit pas.';

  @override
  String get profileShop => 'Boutique';

  @override
  String get profileShopSubtitle =>
      'Dépense tes lueurs pour gâter ton compagnon';

  @override
  String get achTitle => 'Succès';

  @override
  String achEarnedCount(int earned, int total) {
    return '$earned sur $total obtenus';
  }

  @override
  String get achTitleHint =>
      'Certains badges donnent un titre. Touche un badge obtenu pour le porter.';

  @override
  String achCurrentTitle(String title) {
    return 'Ton titre : $title';
  }

  @override
  String achEarnedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Obtenu le $dateString';
  }

  @override
  String get achLocked => 'Verrouillé';

  @override
  String achUnlocksTitle(String title) {
    return 'Titre : $title';
  }

  @override
  String get achWearing => 'Ton titre';

  @override
  String get achUseTitle => 'Porter ce titre';

  @override
  String get achRemoveTitle => 'Retirer le titre';

  @override
  String achTitleSet(String title) {
    return 'Tu portes désormais le titre « $title ».';
  }

  @override
  String get achTitleCleared => 'Titre retiré.';

  @override
  String get achTierBronze => 'Bronze';

  @override
  String get achTierSilver => 'Argent';

  @override
  String get achTierGold => 'Or';

  @override
  String get achTierPlatinum => 'Platine';

  @override
  String get achFirstHabitName => 'Premier pas';

  @override
  String get achStreak7Name => 'Inlassable';

  @override
  String get achStreak30Name => 'Inébranlable';

  @override
  String get achMeals50Name => 'Bon appétit';

  @override
  String get achMoves25Name => 'En mouvement';

  @override
  String get achSpends100Name => 'Comptable';

  @override
  String get achMilestones10Name => 'Étape par étape';

  @override
  String get achQuestCompleteName => 'Quête accomplie';

  @override
  String achRankName(String letter) {
    return 'Rang $letter';
  }

  @override
  String get achFirstBossName => 'Boss vaincu';

  @override
  String get achBossHunterName => 'Chasse aux boss';

  @override
  String get achFirstPlayName => 'C’est la récré';

  @override
  String get achFirstPurchaseName => 'Premier trésor';

  @override
  String get achFullyGrownName => 'Épanouissement';

  @override
  String achHabitsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Valide $count habitudes.',
      one: 'Valide une habitude pour la première fois.',
    );
    return '$_temp0';
  }

  @override
  String achStreakDesc(int count) {
    return 'Atteins une série de $count sur n’importe quelle habitude.';
  }

  @override
  String achMealsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enregistre $count repas.',
      one: 'Enregistre un repas.',
    );
    return '$_temp0';
  }

  @override
  String achMovesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enregistre $count activités qui rapportent de l’XP.',
      one: 'Enregistre une activité qui rapporte de l’XP.',
    );
    return '$_temp0';
  }

  @override
  String achTransactionsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enregistre $count transactions.',
      one: 'Enregistre une transaction.',
    );
    return '$_temp0';
  }

  @override
  String achMilestonesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Termine $count étapes de quête.',
      one: 'Termine une étape de quête.',
    );
    return '$_temp0';
  }

  @override
  String achQuestsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Termine $count quêtes.',
      one: 'Termine une quête.',
    );
    return '$_temp0';
  }

  @override
  String achLevelDesc(int level) {
    return 'Atteins le niveau $level.';
  }

  @override
  String achBossesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bats $count boss de la semaine.',
      one: 'Bats un boss de la semaine.',
    );
    return '$_temp0';
  }

  @override
  String achPlaysDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Termine $count parties récompensées dans le bosquet.',
      one: 'Termine une partie récompensée dans le bosquet.',
    );
    return '$_temp0';
  }

  @override
  String achPurchasesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Achète $count objets en boutique.',
      one: 'Achète quelque chose en boutique.',
    );
    return '$_temp0';
  }

  @override
  String achFullyGrownDesc(int level) {
    return 'Aide ton compagnon à grandir jusqu’au bout : atteins le niveau $level.';
  }

  @override
  String get achTitleSteady => 'L’Inlassable';

  @override
  String get achTitleUnbroken => 'L’Inébranlable';

  @override
  String get achTitlePathfinder => 'Ouvre-voie';

  @override
  String get achTitleBossbreaker => 'Brise-boss';

  @override
  String get achTitleBossHunter => 'Fléau des boss';

  @override
  String get achTitleGroveKeeper => 'Garde du bosquet';

  @override
  String get authOr => 'ou';

  @override
  String get authShowPassword => 'Afficher le mot de passe';

  @override
  String get authHidePassword => 'Masquer le mot de passe';

  @override
  String get authGuestNote =>
      'Tu peux te connecter à tout moment depuis ton profil.';

  @override
  String get accountStatus => 'Compte';

  @override
  String get accountSync => 'Synchro';

  @override
  String healthKcalLeft(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString kcal restantes';
  }

  @override
  String healthKcalOver(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString kcal en plus';
  }

  @override
  String get healthMealsToday => 'Repas du jour';

  @override
  String get healthRecentSessions => 'Séances récentes';

  @override
  String healthDeleteTooltip(String name) {
    return 'Supprimer $name';
  }

  @override
  String healthEntryRemoved(String name) {
    return 'Supprimé : $name';
  }

  @override
  String get healthRecentFoods => 'Récents';

  @override
  String healthStepDown(String amount) {
    return 'Diminuer de $amount';
  }

  @override
  String healthStepUp(String amount) {
    return 'Augmenter de $amount';
  }

  @override
  String get questsHudLabel => 'Épopée';

  @override
  String get questsPipIntro =>
      'Les quêtes, ce sont de grands objectifs découpés en petites étapes. Choisis-en une pour commencer, ou crée la tienne.';

  @override
  String get questsStartWithHeader => 'Pour commencer';

  @override
  String questsTemplateMeta(int levels, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps étapes',
      one: '$steps étape',
    );
    return '$levels niveaux · commence par $_temp0';
  }

  @override
  String get questsTemplateRunTitle => 'Courir un 10 km';

  @override
  String get questsTemplateRunStep1 => 'Courir 2 km sans s’arrêter';

  @override
  String get questsTemplateRunStep2 => 'Courir trois fois dans la semaine';

  @override
  String get questsTemplateRunStep3 => 'Choisir la date de ton 10 km';

  @override
  String get questsTemplateReadTitle => 'Lire 12 livres cette année';

  @override
  String get questsTemplateReadStep1 => 'Choisir ton premier livre';

  @override
  String get questsTemplateReadStep2 =>
      'Lire 20 pages par jour pendant une semaine';

  @override
  String get questsTemplateReadStep3 => 'Finir ton premier livre';

  @override
  String get questsTemplateFundTitle => 'Créer un fonds d’urgence de 3 mois';

  @override
  String get questsTemplateFundStep1 =>
      'Calculer un mois de dépenses essentielles';

  @override
  String get questsTemplateFundStep2 => 'Ouvrir un compte d’épargne dédié';

  @override
  String get questsTemplateFundStep3 =>
      'Mettre en place un virement mensuel automatique';

  @override
  String get questsCreateOwnButton => 'Créer ma propre quête';

  @override
  String questsCardLevel(int level, int maxLevel) {
    return 'Niv. $level/$maxLevel';
  }

  @override
  String questsCardMilestones(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done/$total étapes',
      one: '$done/$total étape',
      zero: 'Aucune étape pour l’instant',
    );
    return '$_temp0';
  }

  @override
  String get questsStatusCompleted => 'Terminée';

  @override
  String get questsCardReadyToLevelUp => 'Prête à monter de niveau';

  @override
  String get questsCardReadyToComplete => 'Prête à être terminée';

  @override
  String questsMilestonesDoneSemantics(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Étapes terminées : $done sur $total',
      one: 'Étape terminée : $done sur $total',
    );
    return '$_temp0';
  }

  @override
  String get questsLevelLabel => 'Niveau';

  @override
  String get questsQuestMenuTooltip => 'Options de la quête';

  @override
  String get questsMilestoneMenuTooltip => 'Options de l’étape';

  @override
  String get questsUnarchiveQuestButton => 'Désarchiver la quête';

  @override
  String get questsArchivedToast => 'Quête archivée';

  @override
  String get questsDeletedToast => 'Quête supprimée';

  @override
  String get questsMilestoneDeletedToast => 'Étape supprimée';

  @override
  String get questsArchivedNote =>
      'Cette quête est archivée. Désarchive-la pour continuer.';

  @override
  String get questsNoMilestonesYet =>
      'Aucune étape pour ce niveau pour l’instant.';

  @override
  String questsMilestoneLimitHint(int max) {
    return 'Jusqu’à $max étapes par niveau.';
  }

  @override
  String get questsRenameMilestoneAction => 'Renommer';

  @override
  String questsRemoveMilestoneTooltip(int number) {
    return 'Retirer l’étape $number';
  }

  @override
  String get questsMilestoneRequired => 'Ajoute au moins une étape';

  @override
  String get financeMoneyPathLabel => 'Parcours financier';

  @override
  String get financeTipsLabel => 'Conseils';

  @override
  String get financeLevelGuideTitle =>
      'Cartes, crédits et dépenses du quotidien';

  @override
  String financeCardsLoansStatus(String status) {
    return 'Cartes et crédits · $status';
  }

  @override
  String financeEverydaySpendingStatus(String status) {
    return 'Dépenses du quotidien · $status';
  }

  @override
  String get financeNotSpentLabel => 'Non dépensé';

  @override
  String get financeTransactionsTitle => 'Transactions';

  @override
  String financeTransactionDeleted(String label) {
    return 'Supprimé : $label';
  }

  @override
  String get financeDateLabel => 'Date';

  @override
  String get financeDateEarlier => 'Plus tôt';

  @override
  String financeDatePickerHelp(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Jusqu’à $days jours en arrière',
      one: 'Jusqu’à $days jour en arrière',
    );
    return '$_temp0';
  }

  @override
  String get financeTagsAndNote => 'Tags et note';

  @override
  String get financeBaselineTitle => 'Définis ta base';

  @override
  String get financeBaselineBody =>
      'Ajoute tes revenus mensuels et ton solde bancaire pour trouver ton niveau de départ. Ça prend une minute.';

  @override
  String get financeBaselineAction => 'Définir ma base';

  @override
  String get financeOnboardingPrivacy =>
      'Tes chiffres restent sur ton appareil et dans ta sauvegarde privée.';

  @override
  String financeOnboardingTargets(String budget, String savings) {
    return 'Objectifs de départ : dépenser au plus $budget et épargner $savings par mois. Tu peux les modifier à tout moment.';
  }

  @override
  String get bossNameSnoozeSlime => 'Slime Somnolent';

  @override
  String get bossNameDoomscrollWisp => 'Feu Follet Scrolleur';

  @override
  String get bossNameClutterGolem => 'Golem Bazar';

  @override
  String get bossNameImpulseImp => 'Diablotin Dépensier';

  @override
  String get bossFlavourSnoozeSlime => 'Il aime un peu trop le bouton snooze.';

  @override
  String get bossFlavourDoomscrollWisp =>
      'Il brille un peu plus à chaque « encore un petit scroll ».';

  @override
  String get bossFlavourClutterGolem =>
      'Un gentil tas d’affaires jamais rangées.';

  @override
  String get bossFlavourImpulseImp =>
      'Il chipe des pièces pour des choses dont tu n’avais pas besoin.';

  @override
  String get bossSpriteSnoozeSlime =>
      'Slime Somnolent, un slime endormi coiffé d’un bonnet de nuit';

  @override
  String get bossSpriteDoomscrollWisp =>
      'Feu Follet Scrolleur, un petit feu follet éclairé par un téléphone';

  @override
  String get bossSpriteClutterGolem =>
      'Golem Bazar, un gentil tas de cartons et de livres';

  @override
  String get bossSpriteImpulseImp =>
      'Diablotin Dépensier, un petit diablotin qui serre une pièce';

  @override
  String get bossScreenLabel => 'Boss de la semaine';

  @override
  String bossDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours restants',
      one: 'Dernier jour',
    );
    return '$_temp0';
  }

  @override
  String get bossHpLabel => 'PV';

  @override
  String bossHpValue(int hp, int max) {
    return '$hp / $max';
  }

  @override
  String bossHpSemantics(int hp, int max) {
    return 'Vie du boss : $hp sur $max';
  }

  @override
  String bossRule(int cap) {
    return 'Habitudes, repas, séances et transactions enregistrés cette semaine frappent tous le boss. Les quêtes terminées et les niveaux gagnés frappent le plus fort. Le boss subit au maximum $cap dégâts par jour.';
  }

  @override
  String get bossLastHits => 'Derniers coups';

  @override
  String get bossNoHits =>
      'Aucun coup pour l’instant. Valide une habitude ou enregistre un repas pour porter le premier.';

  @override
  String bossDamage(int damage) {
    return '−$damage';
  }

  @override
  String bossHitSemantics(String label, int damage) {
    return '$label, $damage dégâts';
  }

  @override
  String get bossHitHabit => 'Habitude validée';

  @override
  String get bossHitMeal => 'Repas noté';

  @override
  String get bossHitActivity => 'Activité';

  @override
  String get bossHitMoney => 'Transaction';

  @override
  String get bossHitMilestone => 'Étape';

  @override
  String get bossHitLevelUp => 'Niveau gagné';

  @override
  String get bossHitQuest => 'Quête terminée';

  @override
  String get bossHitOther => 'Progrès';

  @override
  String get bossRewardTitle => 'À battre d’ici dimanche';

  @override
  String bossRewardBody(int motes) {
    return '$motes lueurs. Ton premier boss, et ton quatrième, rapportent aussi un titre.';
  }

  @override
  String bossDefeatedTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.EEEE(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Vaincu $dateString';
  }

  @override
  String bossDefeatedBody(int motes) {
    return '+$motes lueurs pour le bosquet de Pip. Un nouveau boss arrive lundi.';
  }

  @override
  String get bossDefeatedBadge => 'Vaincu';

  @override
  String get bossLastWeekLabel => 'Semaine dernière';

  @override
  String bossLastWeekBeaten(String name) {
    return 'Tu as vaincu le $name.';
  }

  @override
  String bossLastWeekEscaped(String name, int hp) {
    return 'Le $name s’est enfui avec encore $hp PV. Nouvelle semaine, nouveau départ.';
  }

  @override
  String get shopScreenLabel => 'Boutique';

  @override
  String get shopTitle => 'Cadeaux pour Pip';

  @override
  String shopMotesSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lueurs',
      one: '$count lueur',
    );
    return '$_temp0';
  }

  @override
  String get shopTabAccessories => 'Accessoires';

  @override
  String get shopTabDecorations => 'Décorations';

  @override
  String get shopHint =>
      'Les lueurs s’obtiennent avec les parties récompensées du bosquet de Pip, les succès et le boss de la semaine. Elles ne changent jamais ton XP.';

  @override
  String get shopUnfundedTitle => 'Un achat attend des lueurs';

  @override
  String shopUnfundedBody(String items) {
    return 'Un achat fait sur un autre appareil n’a pas pu être payé, faute de lueurs : $items. Il se débloquera tout seul dès que tu en auras assez.';
  }

  @override
  String get shopStateWearing => 'Porté';

  @override
  String get shopStateOwned => 'À toi';

  @override
  String get shopStateInGrove => 'Au bosquet';

  @override
  String get shopStateHidden => 'Rangé';

  @override
  String shopStateLocked(String letter) {
    return 'Rang $letter requis';
  }

  @override
  String shopStateNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count lueurs',
      one: 'Encore $count lueur',
    );
    return '$_temp0';
  }

  @override
  String get shopStateWaiting => 'En attente de lueurs';

  @override
  String get shopItemBandana => 'Bandana';

  @override
  String get shopItemBell => 'Clochette';

  @override
  String get shopItemCape => 'Cape';

  @override
  String get shopItemLeafWings => 'Ailes de feuille';

  @override
  String get shopItemLantern => 'Lanterne';

  @override
  String get shopItemBook => 'Livre';

  @override
  String get shopItemLanternPost => 'Réverbère';

  @override
  String get shopItemFlowerBed => 'Parterre fleuri';

  @override
  String get shopItemBench => 'Banc';

  @override
  String get shopItemStonePath => 'Chemin de pierres';

  @override
  String get shopItemStarMobile => 'Mobile étoilé';

  @override
  String get shopItemKoi => 'Koï';

  @override
  String get shopDescBandana =>
      'Un foulard tout doux pour les petites aventures.';

  @override
  String get shopDescBell => 'Une clochette qui tinte quand Pip sautille.';

  @override
  String get shopDescCape => 'Une petite cape pour les jours de bravoure.';

  @override
  String get shopDescLeafWings => 'Deux feuilles qui battent comme des ailes.';

  @override
  String get shopDescLantern =>
      'Une lanterne minuscule pour les balades du soir.';

  @override
  String get shopDescBook => 'Un livre de poche pour les moments calmes.';

  @override
  String get shopDescLanternPost => 'Une douce lumière au bord du chemin.';

  @override
  String get shopDescFlowerBed => 'Un coin de fleurs apaisantes.';

  @override
  String get shopDescBench => 'Un endroit où s’asseoir un moment.';

  @override
  String get shopDescStonePath => 'Des pierres plates à travers l’herbe.';

  @override
  String get shopDescStarMobile =>
      'De petites étoiles qui tournent dans la brise.';

  @override
  String get shopDescKoi => 'Un koï paisible et heureux pour la mare.';

  @override
  String get shopSlotNeck => 'Se porte au cou';

  @override
  String get shopSlotBack => 'Se porte sur le dos';

  @override
  String get shopSlotHeld => 'Se tient à la main';

  @override
  String get shopDecorationNote => 'Se place dans le bosquet de Pip';

  @override
  String shopPreviewAccessory(String item) {
    return 'Pip portant l’accessoire $item';
  }

  @override
  String shopBuyButton(int price) {
    return 'Acheter pour $price lueurs';
  }

  @override
  String shopBuyConfirmTitle(String item) {
    return 'Acheter « $item » ?';
  }

  @override
  String shopBuyConfirmBody(int price, int left) {
    return 'Ça coûte $price lueurs. Il t’en restera $left.';
  }

  @override
  String get shopBuyConfirm => 'Acheter';

  @override
  String shopResultOk(String item) {
    return '« $item » est à toi !';
  }

  @override
  String get shopResultNotEnough => 'Pas encore assez de lueurs.';

  @override
  String shopResultRankLocked(String letter) {
    return 'Se débloque au rang $letter.';
  }

  @override
  String get shopResultAlreadyOwned => 'Tu l’as déjà.';

  @override
  String get shopResultUnknown => 'Cet objet n’est plus en boutique.';

  @override
  String shopNotEnoughHint(int balance) {
    return 'Tu as $balance lueurs. Les parties récompensées du bosquet et le boss de la semaine t’en rapportent d’autres.';
  }

  @override
  String shopLockedHint(String letter, int level) {
    return 'Atteins le rang $letter (niveau $level) pour l’acheter.';
  }

  @override
  String shopWaitingHint(int price) {
    return 'Acheté sur un autre appareil. Déblocage dès que tu auras $price lueurs.';
  }

  @override
  String get shopLockedButton => 'Verrouillé';

  @override
  String get shopWear => 'Porter';

  @override
  String get shopTakeOff => 'Retirer';

  @override
  String shopWearReplaces(String item) {
    return 'Pip retire « $item » pour porter ceci.';
  }

  @override
  String get shopShowInGrove => 'Placer au bosquet';

  @override
  String get shopHideFromGrove => 'Retirer du bosquet';

  @override
  String pipSemantics(String name, String mood, String form) {
    return '$name, $mood, forme $form';
  }

  @override
  String get pipMoodNeutral => 'calme';

  @override
  String get pipMoodHappy => 'joyeux';

  @override
  String get pipMoodCheer => 'enthousiaste';

  @override
  String get pipMoodThinking => 'pensif';

  @override
  String get pipMoodSleepy => 'ensommeillé';

  @override
  String get pipFormSprout => 'Pousse';

  @override
  String get pipFormTwoLeaves => 'Deux feuilles';

  @override
  String get pipFormBud => 'Bourgeon';

  @override
  String get pipFormBloom => 'Fleur';

  @override
  String get pipFormLeafCrown => 'Couronne de feuilles';

  @override
  String get pipFormCrown => 'Couronne';

  @override
  String pipNoticeHint(String name) {
    return 'Ouvre le bosquet de $name';
  }

  @override
  String get pipLineAllDone => 'Tout est fait pour aujourd’hui. Beau travail.';

  @override
  String pipLineStreakAtRisk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count habitudes aujourd’hui et leurs séries continuent.',
      one: 'Encore une habitude aujourd’hui et sa série continue.',
    );
    return '$_temp0';
  }

  @override
  String get pipLineLateNight => 'Il est tard. Le reste peut attendre demain.';

  @override
  String get pipLineMissedYesterday =>
      'Raté hier ? Une fois, ça arrive. Évite juste de rater deux fois.';

  @override
  String get pipLineMealNotLogged =>
      'Pas encore de repas noté aujourd’hui. On en ajoute un ?';

  @override
  String pipLineCloseToLevel(int xp, int level) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '$xpString XP avant le niveau $level. Tu y es presque.';
  }

  @override
  String pipLineEvolutionSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count niveaux avant ma prochaine forme.',
      one: 'Encore un niveau avant ma prochaine forme.',
    );
    return '$_temp0';
  }

  @override
  String get pipLineRestDay =>
      'Aucune habitude prévue aujourd’hui. Le repos compte aussi.';

  @override
  String get pipLineNewUser =>
      'Commence par une petite chose. Je m’occupe du suivi.';

  @override
  String pipLineQuestsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count quêtes du jour. Chaque petit pas compte.',
      one: 'Encore $count quête du jour. Chaque petit pas compte.',
    );
    return '$_temp0';
  }

  @override
  String todayDateLabel(String weekday, String date) {
    return '$weekday · $date';
  }

  @override
  String todayGreetingMorning(String name) {
    return 'Bonjour, $name';
  }

  @override
  String todayGreetingAfternoon(String name) {
    return 'Bon après-midi, $name';
  }

  @override
  String todayGreetingEvening(String name) {
    return 'Bonsoir, $name';
  }

  @override
  String get todayGreetingMorningPlain => 'Bonjour';

  @override
  String get todayGreetingAfternoonPlain => 'Bon après-midi';

  @override
  String get todayGreetingEveningPlain => 'Bonsoir';

  @override
  String get todayProfileTooltip => 'Profil';

  @override
  String get todayStatusLabel => 'Statut';

  @override
  String get todayLevelLabel => 'Niveau';

  @override
  String todayXpProgress(int current, int total) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$currentString / $totalString XP';
  }

  @override
  String todayXpToNext(int xp, int level) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '$xpString XP avant le niveau $level';
  }

  @override
  String todayXpBarLabel(int level) {
    return 'XP vers le niveau $level';
  }

  @override
  String todayStatHabitsValue(int done, int total) {
    return '$done/$total';
  }

  @override
  String todayStatHabitsSemantics(int done, int total) {
    return 'Habitudes : $done sur $total faites aujourd’hui';
  }

  @override
  String todayStatHealthSemantics(int kcal) {
    final intl.NumberFormat kcalNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kcalString = kcalNumberFormat.format(kcal);

    return 'Santé : $kcalString kcal enregistrées aujourd’hui';
  }

  @override
  String todayStatMoneySemantics(String amount) {
    return 'Argent : solde net de $amount ce mois-ci';
  }

  @override
  String todayStatQuestsSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quêtes : $count actives',
      one: 'Quêtes : $count active',
    );
    return '$_temp0';
  }

  @override
  String get todayStatNone => '–';

  @override
  String todayStatNoneSemantics(String area) {
    return '$area : rien pour l’instant';
  }

  @override
  String get todayDailyQuests => 'Quêtes du jour';

  @override
  String todayQuestsProgress(int done, int total) {
    return '$done sur $total faites';
  }

  @override
  String get todayQuestsEmpty =>
      'Rien au programme aujourd’hui. Profite du calme.';

  @override
  String get todayQuestMeal => 'Noter un repas';

  @override
  String todayQuestMove(int minutes) {
    return 'Bouger $minutes minutes';
  }

  @override
  String get todayQuestSpend => 'Noter les dépenses du jour';

  @override
  String get todayQuestSetupHabit => 'Commence ta première habitude';

  @override
  String get todayQuestSetupHabitSubtitle =>
      'Une petite chose à faire chaque jour';

  @override
  String get todayQuestSetupQuest => 'Commence une quête';

  @override
  String get todayQuestSetupQuestSubtitle =>
      'Un grand objectif, découpé en petites étapes';

  @override
  String get todayQuestSetupMoney => 'Lance ton suivi financier';

  @override
  String get todayQuestSetupMoneySubtitle => 'Ça prend environ une minute';

  @override
  String todayRewardXp(int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '+$xpString XP';
  }

  @override
  String todayCompleteAction(String title) {
    return 'Valider : $title';
  }

  @override
  String todayDoneStatus(String title) {
    return '$title, fait';
  }

  @override
  String todayUndoAction(String title) {
    return 'Marquer comme non fait : $title';
  }

  @override
  String todayQuestDoneSnack(String title) {
    return '$title : c’est fait';
  }

  @override
  String todayQuestDoneXpSnack(String title, int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '$title : c’est fait · +$xpString XP';
  }

  @override
  String onboardingStep(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String get onboardingSkip => 'Passer';

  @override
  String get onboardingBack => 'Retour';

  @override
  String get onboardingContinue => 'Continuer';

  @override
  String onboardingMeetPip(String name) {
    return 'Salut, moi c’est $name. Je garde un œil sur tes progrès et je t’encourage, tout en douceur.';
  }

  @override
  String onboardingPipForm(String rank, String form) {
    return 'Rang $rank · $form';
  }

  @override
  String get onboardingNameQuestion => 'Comment dois-je t’appeler ?';

  @override
  String get onboardingNameHint => 'Ton prénom';

  @override
  String get onboardingNameNote =>
      'Tu pourras le changer plus tard dans ton profil.';

  @override
  String onboardingFocusGreeting(String name) {
    return 'Enchanté, $name.';
  }

  @override
  String get onboardingFocusQuestion => 'Sur quoi aimerais-tu travailler ?';

  @override
  String get onboardingFocusNote =>
      'Choisis-en autant que tu veux. Tes quêtes du jour s’y adaptent ; sans choix, tout est inclus.';

  @override
  String get onboardingHabitQuestion => 'Choisis une première habitude';

  @override
  String get onboardingHabitNote =>
      'Petit, c’est tout l’intérêt. Tu pourras la changer à tout moment.';

  @override
  String get onboardingHabitStart => 'Commencer avec celle-ci';

  @override
  String get onboardingFinish => 'C’est parti';

  @override
  String get onboardingHabitRead => 'Lire 10 pages';

  @override
  String get onboardingHabitWater => 'Boire un verre d’eau';

  @override
  String get onboardingHabitWalk => 'Marcher 10 minutes';

  @override
  String get onboardingHabitStretch => 'S’étirer 5 minutes';

  @override
  String get onboardingHabitMeditate => 'Méditer 5 minutes';

  @override
  String get onboardingHabitPlan => 'Planifier demain';

  @override
  String onboardingHabitMeta(String category, int minutes) {
    return '$category · $minutes min par jour';
  }

  @override
  String get onboardingHabitCreateError =>
      'Impossible d’ajouter l’habitude. Tu pourras l’ajouter plus tard depuis Habitudes.';

  @override
  String get groveHud => 'Bosquet de Pip';

  @override
  String get groveTitle => 'Fais une pause';

  @override
  String get groveSceneLabel =>
      'Le bosquet de Pip : une mare, un arbre lumineux et le tableau d’affichage de la semaine';

  @override
  String get groveHop => 'Saute-Pip';

  @override
  String get groveHopHint => 'Jouer à sauter sur les nénuphars de la mare';

  @override
  String get groveBreathe => 'Respirer';

  @override
  String get groveBreatheHint => 'Respirer lentement avec Pip';

  @override
  String get groveBoss => 'Boss de la semaine';

  @override
  String get groveBossHint => 'Voir le boss de la semaine';

  @override
  String get groveShop => 'Boutique';

  @override
  String get groveGames => 'Jeux';

  @override
  String get groveShopHint =>
      'Dépenser des lueurs en décorations et accessoires';

  @override
  String get grovePlaysTitle => 'Parties récompensées du jour';

  @override
  String grovePlaysCount(int left, int max) {
    return '$left sur $max';
  }

  @override
  String grovePlaysSemantics(int left, int max, int used) {
    return 'Parties récompensées restantes aujourd’hui : $left sur $max. Utilisées aujourd’hui : $used.';
  }

  @override
  String get grovePlaysBody =>
      'Chaque quête du jour terminée te donne une partie. Les jeux rapportent des lueurs pour le bosquet de Pip, jamais d’XP.';

  @override
  String groveMotesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lueurs',
      one: '$count lueur',
    );
    return '$_temp0';
  }

  @override
  String groveMotesUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'lueurs',
      one: 'lueur',
    );
    return '$_temp0';
  }

  @override
  String get groveRewardSaving => 'Sauvegarde de ta partie…';

  @override
  String groveRewardEarned(int motes) {
    return '+$motes lueurs pour le bosquet de Pip';
  }

  @override
  String get groveRewardPractice =>
      'Partie d’entraînement. Termine une quête du jour pour gagner une partie récompensée.';

  @override
  String groveRewardAllUsed(int max) {
    return 'Partie d’entraînement. Les $max parties récompensées du jour sont déjà jouées.';
  }

  @override
  String get groveBackToGrove => 'Retour au bosquet';

  @override
  String get grovePause => 'Mettre en pause';

  @override
  String get grovePaused => 'En pause';

  @override
  String get groveResume => 'Reprendre';

  @override
  String get groveStartOver => 'Recommencer';

  @override
  String get hopHint => 'Touche pour sauter · maintiens pour sauter plus haut';

  @override
  String get hopGameLabel =>
      'Saute-Pip. Touche pour sauter, maintiens pour sauter plus haut.';

  @override
  String hopTimeLeft(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds secondes restantes',
      one: '$seconds seconde restante',
    );
    return '$_temp0';
  }

  @override
  String hopHearts(int left, int total) {
    return 'Cœurs restants : $left sur $total';
  }

  @override
  String get hopTimeUp => 'Temps écoulé !';

  @override
  String get hopOutOfHearts => 'Plus de cœurs';

  @override
  String get hopScore => 'Score';

  @override
  String get hopMotes => 'Lueurs';

  @override
  String get hopPads => 'Nénuphars';

  @override
  String get hopBest => 'Record';

  @override
  String get hopNewBest => 'Nouveau record !';

  @override
  String get hopPlayAgain => 'Rejouer';

  @override
  String get breatheHud => 'Respire avec Pip';

  @override
  String get breathePattern => 'Carré · 4-4-4-4';

  @override
  String get breathePatternLabel =>
      'Respiration carrée : inspire, retiens, expire, retiens, 4 secondes par phase';

  @override
  String get breatheGetReady => 'Prépare-toi';

  @override
  String get breatheIn => 'Inspire';

  @override
  String get breatheHold => 'Retiens';

  @override
  String get breatheOut => 'Expire';

  @override
  String breatheCycle(int current, int total) {
    return 'Respiration $current sur $total';
  }

  @override
  String get breatheHint =>
      'Maintiens le doigt n’importe où en inspirant.\nRelâche pour expirer.';

  @override
  String breatheCountsToward(String habit) {
    return 'Terminer compte pour $habit';
  }

  @override
  String get breatheFinishedTitle => 'Bien joué';

  @override
  String breatheFinishedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count respirations lentes avec Pip.',
      one: '$count respiration lente avec Pip.',
    );
    return '$_temp0';
  }

  @override
  String breatheMarkDone(String habit) {
    return 'Valider $habit';
  }

  @override
  String breatheMarkedDone(String habit) {
    return '$habit : fait pour aujourd’hui';
  }

  @override
  String get breatheAgain => 'Respirer encore';

  @override
  String get celebrateLevelUp => 'Niveau supérieur';

  @override
  String get celebrateLevel => 'Niveau';

  @override
  String celebrateLevelShort(int level) {
    return 'Niv. $level';
  }

  @override
  String celebratePipGrewLabel(String name, int from, int to) {
    return '$name est passé du niveau $from au niveau $to';
  }

  @override
  String get celebrateMarkSpot => 'Tache';

  @override
  String get celebrateMarkSash => 'Écharpe';

  @override
  String get celebrateMarkSpark => 'Étincelle';

  @override
  String get celebrateMarkArms => 'Bras';

  @override
  String get celebrateMarkTassel => 'Pompon';

  @override
  String get celebrateMarkEyeGlint => 'Regard pétillant';

  @override
  String get celebrateMarkBlush => 'Joues roses';

  @override
  String get celebrateMarkRankPin => 'Insigne de rang';

  @override
  String get celebrateMarkAura => 'Aura';

  @override
  String get celebrateMarkGoldRim => 'Liseré doré';

  @override
  String celebrateMarkGained(String mark) {
    return '+ $mark';
  }

  @override
  String celebrateFoundSpot(String name) {
    return '$name arbore une nouvelle tache';
  }

  @override
  String celebrateFoundSash(String name) {
    return '$name a trouvé une écharpe';
  }

  @override
  String celebrateFoundSpark(String name) {
    return '$name a trouvé une étincelle';
  }

  @override
  String celebrateFoundArms(String name) {
    return '$name a fait pousser de petits bras';
  }

  @override
  String celebrateFoundTassel(String name) {
    return '$name a trouvé un pompon';
  }

  @override
  String celebrateFoundEyeGlint(String name) {
    return 'Les yeux de $name pétillent';
  }

  @override
  String celebrateFoundBlush(String name) {
    return '$name a les joues toutes roses';
  }

  @override
  String celebrateFoundRankPin(String name) {
    return '$name a gagné un insigne de rang';
  }

  @override
  String celebrateFoundAura(String name) {
    return '$name a trouvé une douce aura';
  }

  @override
  String celebrateFoundGoldRim(String name) {
    return '$name a gagné un liseré doré';
  }

  @override
  String celebrateFoundMarks(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name a trouvé $count nouvelles marques',
      one: '$name a trouvé une nouvelle marque',
    );
    return '$_temp0';
  }

  @override
  String celebrateFullyGrown(String name) {
    return '$name a fini de grandir, et il est fier de toi';
  }

  @override
  String get celebrateMarkPerLevel =>
      'Une nouvelle marque de croissance par niveau.';

  @override
  String celebrateUntilTwoLeaves(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Encore $count niveaux : au rang $letter, $name aura deux feuilles.',
      one: 'Encore $count niveau : au rang $letter, $name aura deux feuilles.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilBud(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count niveaux : au rang $letter, $name aura un bourgeon.',
      one: 'Encore $count niveau : au rang $letter, $name aura un bourgeon.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilBloom(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count niveaux : au rang $letter, $name fleurira.',
      one: 'Encore $count niveau : au rang $letter, $name fleurira.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilLeafCrown(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Encore $count niveaux : au rang $letter, $name aura une couronne de feuilles.',
      one:
          'Encore $count niveau : au rang $letter, $name aura une couronne de feuilles.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilCrown(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Encore $count niveaux : au rang $letter, $name gagnera sa couronne.',
      one: 'Encore $count niveau : au rang $letter, $name gagnera sa couronne.',
    );
    return '$_temp0';
  }

  @override
  String celebrateFinalForm(String name) {
    return '$name a atteint sa forme finale. Chaque niveau ajoute encore une marque.';
  }

  @override
  String celebrateXpProgress(int current, int total) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$currentString / $totalString XP';
  }

  @override
  String celebrateToLevel(int level) {
    return 'vers le niveau $level';
  }

  @override
  String get celebrateNice => 'Super';

  @override
  String get celebrateSystemNotice => 'Message du système';

  @override
  String get celebrateRankUp => 'Rang supérieur';

  @override
  String celebrateRankReached(int level) {
    return 'Tu as atteint le niveau $level. Toutes tes habitudes, tes repas, tes dépenses et tes étapes y ont contribué.';
  }

  @override
  String celebrateGrewTwoLeaves(String name) {
    return '$name a fait pousser deux feuilles';
  }

  @override
  String celebrateGrewBud(String name) {
    return '$name a fait pousser un bourgeon';
  }

  @override
  String celebrateGrewBloom(String name) {
    return '$name a fleuri';
  }

  @override
  String celebrateGrewLeafCrown(String name) {
    return '$name a fait pousser une couronne de feuilles';
  }

  @override
  String celebrateGrewCrown(String name) {
    return '$name porte désormais une couronne';
  }

  @override
  String get celebrateGrowthRule =>
      'Une nouvelle forme à chaque rang, une nouvelle marque à chaque niveau.';

  @override
  String get celebrateTotalXp => 'XP totale';

  @override
  String get celebrateNextRank => 'Rang suivant';

  @override
  String get celebrateTopRank => 'Rang maximal atteint';

  @override
  String get celebrateContinue => 'Continuer';

  @override
  String get celebrateSkip => 'Passer';

  @override
  String celebrateLevelUpAnnouncement(int level) {
    return 'Niveau supérieur ! Tu as atteint le niveau $level.';
  }

  @override
  String celebrateRankUpAnnouncement(String rank) {
    return 'Rang supérieur ! Nouveau rang : $rank.';
  }

  @override
  String get todayQuestMealHint => 'Un repas ou un en-cas';

  @override
  String get todayQuestMoveHint => 'Une marche compte';

  @override
  String get todayQuestSpendHint => 'Tout ce que tu as dépensé ou gagné';

  @override
  String get todayAttrSetUp => 'Configurer';

  @override
  String get todayAttrStartOne => 'En lancer une';

  @override
  String get fireflyTitle => 'Chasse aux lucioles';

  @override
  String get fireflyHotspotHint =>
      'Attrape des lucioles dans un bocal, dans la prairie';

  @override
  String get fireflyGameLabel =>
      'Chasse aux lucioles. Fais glisser pour déplacer Pip et attrape les lucioles dans le bocal.';

  @override
  String get fireflyHint =>
      'Fais glisser pour déplacer Pip · attrape les lucioles';

  @override
  String fireflyJarLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lucioles dans le bocal',
      one: '$count luciole dans le bocal',
    );
    return '$_temp0';
  }

  @override
  String get fireflyGlow => 'Éclat';

  @override
  String fireflyGlowAt(int count) {
    return '×2 à $count';
  }

  @override
  String get fireflyDouble => '×2';

  @override
  String fireflyGlowStreak(int count, int total) {
    return 'Série d’éclat : $count sur $total';
  }

  @override
  String fireflyGlowActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bocal lumineux : les $count prochaines prises comptent double',
      one: 'Bocal lumineux : la prochaine prise compte double',
    );
    return '$_temp0';
  }

  @override
  String fireflyPoints(int points) {
    return '+$points';
  }

  @override
  String get fireflyFireflies => 'Lucioles';

  @override
  String get fireflyGolden => 'Dorées';

  @override
  String fireflyResultAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Temps écoulé ! Tu as marqué $score points.',
      one: 'Temps écoulé ! Tu as marqué $score point.',
    );
    return '$_temp0';
  }

  @override
  String get glideTitle => 'Vol de feuille';

  @override
  String get glideHotspotHint =>
      'Glisse sur une feuille qui tombe, entre les branches';

  @override
  String get glideGameLabel =>
      'Vol de feuille. Touche pour t’élever et glisse entre les branches.';

  @override
  String get glideHint => 'Touche pour t’élever · passe entre les branches';

  @override
  String glideScoreLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Score : $count points',
      one: 'Score : $count point',
    );
    return '$_temp0';
  }

  @override
  String get glideGaps => 'Passages';

  @override
  String get glideDew => 'Rosée';

  @override
  String glideOutOfHeartsAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Plus de cœurs. Tu as marqué $score points.',
      one: 'Plus de cœurs. Tu as marqué $score point.',
    );
    return '$_temp0';
  }

  @override
  String get lanternTitle => 'Écho des lanternes';

  @override
  String get lanternHotspotHint =>
      'Regarde les lanternes s’allumer, puis refais la séquence dans l’ordre';

  @override
  String get lanternGameLabel =>
      'Écho des lanternes. Regarde les lanternes s’allumer, puis touche-les dans le même ordre.';

  @override
  String get lanternHint =>
      'Regarde les lanternes · puis touche-les dans l’ordre';

  @override
  String get lanternRound => 'Manche';

  @override
  String lanternRoundLabel(int round) {
    return 'Manche $round';
  }

  @override
  String get lanternWatch => 'Regarde';

  @override
  String get lanternYourTurn => 'À toi';

  @override
  String lanternProgress(int step, int total) {
    return '$step/$total';
  }

  @override
  String lanternWatchStatus(int step, int total) {
    return 'Regarde : étape $step sur $total';
  }

  @override
  String lanternTurnStatus(int step, int total) {
    return 'À toi : étape $step sur $total';
  }

  @override
  String get lanternLeaf => 'Feuille';

  @override
  String get lanternMoon => 'Lune';

  @override
  String get lanternStar => 'Étoile';

  @override
  String get lanternDrop => 'Goutte';

  @override
  String lanternButton(String name) {
    return 'Lanterne $name';
  }

  @override
  String lanternButtonLit(String name) {
    return 'Lanterne $name, allumée';
  }

  @override
  String get lanternMistakeAnnounce => 'Pas celle-là. Regarde encore.';

  @override
  String get lanternLanterns => 'Lanternes';

  @override
  String get lanternPerfect => 'Écho parfait !';

  @override
  String lanternOutOfHeartsAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Plus de cœurs. Tu as répété $score manches.',
      one: 'Plus de cœurs. Tu as répété $score manche.',
    );
    return '$_temp0';
  }

  @override
  String lanternPerfectAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Écho parfait ! Tu as répété les $score manches.',
      one: 'Écho parfait ! Tu as répété $score manche.',
    );
    return '$_temp0';
  }

  @override
  String get grovePipGreetMorning => 'Bonjour ! La mare se réveille à peine.';

  @override
  String get grovePipGreetAfternoon =>
      'Bon après-midi. L’herbe est bien chaude aujourd’hui.';

  @override
  String get grovePipGreetEvening =>
      'Bonsoir. Le bosquet est si calme maintenant.';

  @override
  String grovePipGreetName(String name) {
    return 'Salut, $name. Je suis content que tu passes.';
  }

  @override
  String grovePipNudge(int count, String game) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count parties récompensées. $game ?',
      one: 'Encore $count partie récompensée. $game ?',
    );
    return '$_temp0';
  }

  @override
  String grovePipMotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lueurs de côté. Ça s’accumule.',
      one: '$count lueur de côté. Ça s’accumule.',
    );
    return '$_temp0';
  }

  @override
  String get grovePipMotesNone =>
      'Pas encore de lueurs. Les parties récompensées en rapportent.';

  @override
  String get grovePipIdleFireflies => 'Les lucioles sont de sortie ce soir.';

  @override
  String get grovePipIdlePollen => 'Regarde, le pollen danse.';

  @override
  String get grovePipIdleHere => 'J’aime bien être ici.';

  @override
  String get grovePipIdlePond => 'La mare est si calme. C’est beau, non ?';

  @override
  String get grovePipIdleTree =>
      'Le vieil arbre fredonne quand le vent souffle.';

  @override
  String get grovePipTickles => 'Ça chatouille !';

  @override
  String get grovePipWake => 'Oh ! Je reposais juste mes yeux.';

  @override
  String grovePipLabel(String name) {
    return '$name. Touche pour discuter, appui long pour la fiche de $name';
  }

  @override
  String grovePipPetAction(String name) {
    return 'Caresser $name';
  }

  @override
  String grovePipCardForm(String form) {
    return 'Forme : $form';
  }

  @override
  String grovePipCardMarks(int count, int total) {
    return '$count marques de croissance sur $total';
  }

  @override
  String get grovePipCardWearingNone =>
      'Rien pour l’instant. La boutique a quelques petites choses.';

  @override
  String grovePipRenameTitle(String name) {
    return 'Renommer $name';
  }

  @override
  String get foodCategoryBreakfast => 'Petit-déjeuner';

  @override
  String get foodCategoryBreadsRice => 'Riz et pains';

  @override
  String get foodCategoryDals => 'Dals';

  @override
  String get foodCategoryCurries => 'Currys';

  @override
  String get foodCategorySouthIndian => 'Inde du Sud';

  @override
  String get foodCategorySnacks => 'En-cas';

  @override
  String get foodCategorySweets => 'Douceurs';

  @override
  String get foodCategoryDrinks => 'Boissons';

  @override
  String get foodCategoryFruitsVeg => 'Fruits et légumes';

  @override
  String get foodCategoryProtein => 'Laitages, œufs et noix';

  @override
  String get foodCategoryGlobal => 'Quotidien et monde';

  @override
  String get foodCategoryMine => 'Mon aliment';

  @override
  String get foodFilterAll => 'Tous';

  @override
  String get foodFilterMine => 'Mes aliments';

  @override
  String get foodUnitGram => 'g';

  @override
  String get foodUnitMl => 'ml';

  @override
  String foodUnitSmall(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'petits',
      one: 'petit',
    );
    return '$_temp0';
  }

  @override
  String foodUnitMedium(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'moyens',
      one: 'moyen',
    );
    return '$_temp0';
  }

  @override
  String foodUnitLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'gros',
    );
    return '$_temp0';
  }

  @override
  String foodUnitPiece(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pièces',
      one: 'pièce',
    );
    return '$_temp0';
  }

  @override
  String foodUnitKatori(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'katoris',
      one: 'katori',
    );
    return '$_temp0';
  }

  @override
  String foodUnitBowl(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'bols',
      one: 'bol',
    );
    return '$_temp0';
  }

  @override
  String foodUnitPlate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'assiettes',
      one: 'assiette',
    );
    return '$_temp0';
  }

  @override
  String foodUnitCup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tasses',
      one: 'tasse',
    );
    return '$_temp0';
  }

  @override
  String foodUnitGlass(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'verres',
      one: 'verre',
    );
    return '$_temp0';
  }

  @override
  String foodUnitTbsp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'c. à s.',
    );
    return '$_temp0';
  }

  @override
  String foodUnitTsp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'c. à c.',
    );
    return '$_temp0';
  }

  @override
  String foodUnitSlice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tranches',
      one: 'tranche',
    );
    return '$_temp0';
  }

  @override
  String foodUnitScoop(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'doses',
      one: 'dose',
    );
    return '$_temp0';
  }

  @override
  String foodAmount(String qty, String unit) {
    return '$qty $unit';
  }

  @override
  String foodAmountWithWeight(String amount, String weight) {
    return '$amount ($weight)';
  }

  @override
  String foodProteinAmount(String value) {
    return '$value g de protéines';
  }

  @override
  String foodFibreAmount(String value) {
    return '$value g de fibres';
  }

  @override
  String foodTotalsSummary(String kcal, String protein, String fibre) {
    return '$kcal kcal · $protein g de protéines · $fibre g de fibres';
  }

  @override
  String foodPer100g(String values) {
    return 'Pour 100 g : $values';
  }

  @override
  String foodPer100ml(String values) {
    return 'Pour 100 ml : $values';
  }

  @override
  String get foodFibre => 'Fibres';

  @override
  String get foodKcalUnit => 'kcal';

  @override
  String foodMealToday(String meal) {
    return '$meal · Aujourd’hui';
  }

  @override
  String get foodChangeMeal => 'Changer de repas';

  @override
  String get foodQuickAdd => 'Ajout rapide';

  @override
  String get foodSearchHint => 'Rechercher : poha, dal, chawal…';

  @override
  String get foodSearchClear => 'Effacer la recherche';

  @override
  String get foodMyMeals => 'Mes repas';

  @override
  String foodSavedMealSummary(int count, String kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aliments · $kcal kcal',
      one: '$count aliment · $kcal kcal',
    );
    return '$_temp0';
  }

  @override
  String get foodAddAll => 'Tout ajouter';

  @override
  String foodAddAllOf(String name) {
    return 'Ajouter tous les aliments de « $name » à l’assiette';
  }

  @override
  String foodOptionsFor(String name) {
    return 'Options pour $name';
  }

  @override
  String get foodDeleteSavedMeal => 'Supprimer de mes repas';

  @override
  String foodDeleted(String name) {
    return 'Supprimé : $name';
  }

  @override
  String get foodSavePlateTitle => 'Sauvegarder une assiette';

  @override
  String get foodSavePlateBody => 'Pour l’enregistrer à nouveau d’un geste';

  @override
  String foodLibraryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bibliothèque · $countString aliments',
      one: 'Bibliothèque · $countString aliment',
    );
    return '$_temp0';
  }

  @override
  String foodMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats',
      one: '$count résultat',
    );
    return '$_temp0';
  }

  @override
  String foodAddTooltip(String name) {
    return 'Ajouter $name';
  }

  @override
  String foodAdded(String name) {
    return 'Ajouté : $name';
  }

  @override
  String get foodYours => 'À toi';

  @override
  String get foodCantFind => 'Tu ne le trouves pas ?';

  @override
  String get foodCreateFood => 'Créer un aliment';

  @override
  String foodNoMatches(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get foodNoMatchesBody =>
      'Crée-le une fois pour le retrouver ensuite, ou saisis les valeurs avec l’ajout rapide.';

  @override
  String foodPlateItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Assiette · $count aliments',
      one: 'Assiette · $count aliment',
    );
    return '$_temp0';
  }

  @override
  String get foodReview => 'Vérifier';

  @override
  String get foodDiscardTitle => 'Abandonner cette assiette ?';

  @override
  String get foodDiscardBody =>
      'Les aliments qu’elle contient ne seront pas enregistrés.';

  @override
  String get foodDiscard => 'Abandonner';

  @override
  String get foodLoading => 'Chargement des aliments';

  @override
  String get foodSize => 'Taille';

  @override
  String get foodMeasure => 'Mesure';

  @override
  String get foodGramsChip => 'Grammes';

  @override
  String get foodMlChip => 'ml';

  @override
  String get foodTotalWeight => 'Poids total';

  @override
  String get foodAddToPlate => 'Ajouter à l’assiette';

  @override
  String get foodLogJustThis => 'Enregistrer juste celui-ci';

  @override
  String get foodUpdate => 'Mettre à jour';

  @override
  String get foodRemove => 'Retirer';

  @override
  String get foodEditFood => 'Modifier l’aliment';

  @override
  String get foodYourPlate => 'Ton assiette';

  @override
  String get foodBackToSearch => 'Retour à la recherche';

  @override
  String foodChangeAmountOf(String name) {
    return 'Modifier la quantité : $name';
  }

  @override
  String foodRemoveItem(String name) {
    return 'Retirer $name';
  }

  @override
  String get foodAddMore => 'Ajouter d’autres aliments';

  @override
  String get foodPlateEmpty => 'Ton assiette est vide.';

  @override
  String get foodOnThisPlate => 'kcal dans cette assiette';

  @override
  String get foodAfterThisMeal => 'Après ce repas';

  @override
  String get foodEstimates => 'Valeurs estimées';

  @override
  String get foodSaveAsMeal => 'Sauvegarder dans mes repas';

  @override
  String get foodSaveAsMealBody =>
      'Pour enregistrer à nouveau cette assiette d’un geste';

  @override
  String get foodMealName => 'Nom du repas';

  @override
  String foodDefaultMealName(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Mon petit-déjeuner',
      'lunch': 'Mon déjeuner',
      'dinner': 'Mon dîner',
      'other': 'Ma collation',
    });
    return '$_temp0';
  }

  @override
  String foodLogMeal(String kcal) {
    return 'Enregistrer le repas · $kcal kcal';
  }

  @override
  String foodMealLogged(String meal, String kcal) {
    return '$meal · $kcal kcal enregistrées';
  }

  @override
  String foodMealSaved(String name) {
    return 'Sauvegardé sous « $name »';
  }

  @override
  String get foodQuickAddBody =>
      'Saisis les valeurs d’une étiquette ou d’un menu.';

  @override
  String get foodKcalLabel => 'Calories (kcal)';

  @override
  String get foodKcalRequired => 'Indique les calories';

  @override
  String get foodFibreGrams => 'Fibres (g)';

  @override
  String foodValueTooHigh(String max) {
    return '$max au maximum';
  }

  @override
  String get foodEditorPer100 => 'Valeurs pour 100 g';

  @override
  String get foodEditorPer100Hint =>
      'Recopie-les depuis l’emballage ou une recette. Tu pourras les modifier plus tard.';

  @override
  String get foodPieceWeight => 'Poids d’une pièce (facultatif)';

  @override
  String get foodPieceWeightHelp => 'Pour l’enregistrer à la pièce.';

  @override
  String get foodSaveFood => 'Enregistrer l’aliment';

  @override
  String get foodNotFound => 'Cet aliment n’existe plus.';

  @override
  String foodEditItem(String name) {
    return 'Modifier $name';
  }

  @override
  String foodMoveTo(String meal) {
    return 'Déplacer vers $meal';
  }

  @override
  String get foodDeleteMeal => 'Supprimer le repas';

  @override
  String get healthDailyFibre => 'Fibres par jour';

  @override
  String get foodEnterNumber => 'Saisis un nombre';

  @override
  String get notifyChannelMealsName => 'Rappels de repas';

  @override
  String get notifyChannelMealsDescription =>
      'Un petit rappel à l’heure du repas, quand ce qui est prévu n’est pas encore enregistré';

  @override
  String get mealReminderTitleBreakfast => 'C’est l’heure du petit-déjeuner';

  @override
  String get mealReminderTitleLunch => 'C’est l’heure du déjeuner';

  @override
  String get mealReminderTitleDinner => 'C’est l’heure du dîner';

  @override
  String get mealReminderTitleSnack => 'C’est l’heure de la collation';

  @override
  String mealReminderBody(String foods) {
    return 'Au menu : $foods';
  }

  @override
  String planQuestMealLogged(String meal, int kcal) {
    return '$meal · $kcal kcal enregistrées';
  }

  @override
  String get dietVeg => 'Végétarien';

  @override
  String get dietEgg => 'Contient de l’œuf';

  @override
  String get dietNonVeg => 'Non végétarien';

  @override
  String dietHidden(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString masqués par ton régime',
      one: '$countString masqué par ton régime',
    );
    return '$_temp0';
  }

  @override
  String get dietShowAll => 'Tout afficher';

  @override
  String get dietShowingAll => 'Tous les aliments sont affichés';

  @override
  String get dietHideAgain => 'Masquer à nouveau';

  @override
  String get dietNoMatchesTitle => 'Rien ici ne correspond à ton régime';

  @override
  String dietNoMatchesBody(int count, String query) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countString aliments correspondent à « $query », mais pas à ton régime.',
      one:
          '$countString aliment correspond à « $query », mais pas à ton régime.',
    );
    return '$_temp0';
  }

  @override
  String foodPlanTitle(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Prévoir le petit-déjeuner',
      'lunch': 'Prévoir le déjeuner',
      'dinner': 'Prévoir le dîner',
      'other': 'Prévoir une collation',
    });
    return '$_temp0';
  }

  @override
  String foodPlanHud(String meal, String date) {
    return '$meal · $date';
  }

  @override
  String get foodPlanForDay => 'Prévu sur la journée';

  @override
  String get foodPlanRepeat => 'Prévoir pour';

  @override
  String foodPlanEveryWeekday(String weekday) {
    return 'Chaque $weekday';
  }

  @override
  String foodPlanOnlyDate(String date) {
    return 'Seulement le $date';
  }

  @override
  String foodPlanSave(String kcal) {
    return 'Ajouter au planning · $kcal kcal';
  }

  @override
  String get foodPlanTooBig =>
      'Trop d’aliments dans cette assiette pour le planning. Retires-en quelques-uns.';

  @override
  String get foodPlanPastDay =>
      'Les jours passés ne peuvent plus être modifiés.';

  @override
  String get foodPlanDiscardTitle => 'Abandonner ces modifications ?';

  @override
  String get foodPlanDiscardBody => 'Le planning reste tel quel.';

  @override
  String get planTitle => 'Planning des repas';

  @override
  String planWeekLabel(int week, String range) {
    return 'Semaine $week · $range';
  }

  @override
  String planDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get planPreviousWeek => 'Semaine précédente';

  @override
  String get planNextWeek => 'Semaine suivante';

  @override
  String get planMoreOptions => 'Plus d’options';

  @override
  String get planCopyDay => 'Copier la journée';

  @override
  String get planTemplates => 'Modèles';

  @override
  String get planClearDay => 'Vider la journée';

  @override
  String get planUseWeekly => 'Revenir à la semaine type';

  @override
  String planDayTotals(
    String kcal,
    String kcalTarget,
    String fibre,
    String fibreTarget,
  ) {
    return '$kcal / $kcalTarget kcal · $fibre / $fibreTarget g de fibres';
  }

  @override
  String get planChangedToday => 'Modifié pour aujourd’hui';

  @override
  String get planChangedThisDay => 'Modifié pour ce jour';

  @override
  String planAddMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Prévoir le petit-déjeuner',
      'lunch': 'Prévoir le déjeuner',
      'dinner': 'Prévoir le dîner',
      'other': 'Prévoir une collation',
    });
    return '$_temp0';
  }

  @override
  String get planNothingPlanned => 'Rien de prévu';

  @override
  String get planCopyToDays => 'Copier vers d’autres jours';

  @override
  String get planClearThisDay => 'Retirer pour ce jour';

  @override
  String planClearEveryWeek(String weekday) {
    return 'Retirer chaque $weekday';
  }

  @override
  String planMealCleared(String meal) {
    return 'Repas retiré : $meal';
  }

  @override
  String planDayCleared(String day) {
    return 'Journée vidée : $day';
  }

  @override
  String planBackToWeekly(String day) {
    return 'Retour à la semaine type pour $day';
  }

  @override
  String get planRepeatsNote =>
      'Ton planning se répète chaque semaine. Touche un repas pour le modifier.';

  @override
  String planItemCounted(String qty, String food) {
    return '$qty $food';
  }

  @override
  String get planEmptyTitle => 'Prévois tes repas une seule fois';

  @override
  String get planEmptyBody =>
      'Le planning se répète chaque semaine, et chaque jour peut être ajusté à part.';

  @override
  String get planEmptyStart => 'Prévoir les repas du jour';

  @override
  String get planEmptyTemplate => 'Partir d’un modèle';

  @override
  String get planEmptyMyMeals =>
      'Tu peux piocher dans tes repas sauvegardés (Mes repas).';

  @override
  String planClearDayTitle(String day) {
    return 'Vider la journée de $day ?';
  }

  @override
  String planClearDayBody(String weekday) {
    return 'Vider cette date uniquement, ou chaque $weekday de ta semaine type ?';
  }

  @override
  String get planClearOnlyThisDate => 'Cette date uniquement';

  @override
  String planCopyDayTitle(String day) {
    return 'Copier la journée de $day';
  }

  @override
  String planCopyMealTitle(String meal, String day) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Copier le petit-déjeuner du $day',
      'lunch': 'Copier le déjeuner du $day',
      'dinner': 'Copier le dîner du $day',
      'other': 'Copier la collation du $day',
    });
    return '$_temp0';
  }

  @override
  String get planCopyTo => 'Copier vers';

  @override
  String get planCopyRepeat => 'Répéter';

  @override
  String get planCopyEveryWeek => 'Chaque semaine';

  @override
  String get planCopyOnlyDates => 'Ces dates uniquement';

  @override
  String get planCopyReplaces => 'Cela remplace ce qui est prévu ces jours-là.';

  @override
  String planCopyConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copier vers $count jours',
      one: 'Copier vers 1 jour',
      zero: 'Copier',
    );
    return '$_temp0';
  }

  @override
  String planCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copié vers $count jours',
      one: 'Copié vers $count jour',
    );
    return '$_temp0';
  }

  @override
  String get planCopyNothing => 'Rien n’est encore prévu ce jour-là.';

  @override
  String planDayPast(String day) {
    return '$day, passé';
  }

  @override
  String get planTemplatesEmpty =>
      'Sauvegarde une semaine qui te plaît, puis réapplique-la quand tu veux.';

  @override
  String planTemplateMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repas',
      one: '$count repas',
    );
    return '$_temp0';
  }

  @override
  String get planTemplateApply => 'Appliquer';

  @override
  String get planTemplateRename => 'Renommer';

  @override
  String get planTemplateSaveWeek => 'Sauvegarder cette semaine comme modèle';

  @override
  String planTemplateDefaultName(String date) {
    return 'Semaine du $date';
  }

  @override
  String get planTemplateName => 'Nom du modèle';

  @override
  String get planTemplateNameRequired => 'Donne-lui un nom';

  @override
  String planTemplateLimit(int count) {
    return 'Tu peux garder jusqu’à $count modèles. Supprimes-en un pour en sauvegarder un autre.';
  }

  @override
  String get planTemplateEmptyWeek =>
      'Prévois quelques repas cette semaine pour pouvoir la sauvegarder.';

  @override
  String planTemplateApplyTitle(String name) {
    return 'Appliquer « $name » ?';
  }

  @override
  String get planTemplateApplyBody =>
      'Ce modèle remplace ta semaine type. Les jours passés ne changent pas.';

  @override
  String get planTemplateResetChanged =>
      'Réinitialiser aussi les jours modifiés';

  @override
  String planTemplateApplied(String name) {
    return 'Modèle « $name » appliqué';
  }

  @override
  String planTemplateDeleted(String name) {
    return 'Modèle « $name » supprimé';
  }

  @override
  String get planPlannedTag => 'Prévu';

  @override
  String get planAteThis => 'Je l’ai mangé';

  @override
  String get planChange => 'Modifier';

  @override
  String planLogMeal(String meal) {
    return 'Enregistrer comme prévu : $meal';
  }

  @override
  String get planInvite =>
      'Prévois tes repas une fois : ils se répètent chaque semaine';

  @override
  String get planInviteAction => 'Ouvrir le planning';

  @override
  String todayQuestPlanTitle(int done, int total) {
    return 'Manger comme prévu · $done sur $total';
  }

  @override
  String todayQuestPlanNext(String meal, String foods) {
    return '$meal à suivre : $foods';
  }

  @override
  String get todayQuestPlanDone => 'Tous les repas prévus sont enregistrés';

  @override
  String todayQuestPlanLog(String meal) {
    return 'Enregistrer comme prévu : $meal';
  }

  @override
  String get groceryTitle => 'Liste de courses';

  @override
  String get groceryThisWeek => 'Cette semaine';

  @override
  String get groceryNextWeek => 'Semaine prochaine';

  @override
  String get groceryToBuy => 'À acheter';

  @override
  String get groceryToCook => 'À cuisiner';

  @override
  String get groceryMine => 'Mes articles';

  @override
  String groceryTicked(int done, int total) {
    return '$done sur $total cochés';
  }

  @override
  String groceryMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repas',
      one: '$count repas',
    );
    return '$_temp0';
  }

  @override
  String groceryTimes(String count) {
    return '× $count';
  }

  @override
  String groceryKg(String value) {
    return '$value kg';
  }

  @override
  String groceryLitres(String value) {
    return '$value L';
  }

  @override
  String get groceryAddHint => 'Ajouter un article';

  @override
  String get groceryAmountHint => 'Quantité';

  @override
  String get groceryAdd => 'Ajouter à la liste';

  @override
  String groceryRemove(String name) {
    return 'Retirer $name';
  }

  @override
  String get groceryEmpty => 'Rien n’est encore prévu pour cette semaine.';

  @override
  String groceryNoteToday(String sunday) {
    return 'D’après ton planning des repas, d’aujourd’hui à $sunday. Les quantités sont arrondies à la hausse.';
  }

  @override
  String groceryNoteWeek(String monday, String sunday) {
    return 'D’après ton planning des repas, de $monday à $sunday. Les quantités sont arrondies à la hausse.';
  }

  @override
  String get groceryCopy => 'Copier';

  @override
  String get groceryCopied => 'Liste de courses copiée';

  @override
  String get groceryLoading => 'Préparation de ta liste';

  @override
  String get healthDietTitle => 'Régime alimentaire';

  @override
  String get healthDietEverything => 'Tout';

  @override
  String get healthDietEgg => 'Ovo-végétarien';

  @override
  String get healthDietVeg => 'Végétarien';

  @override
  String get healthDietNote =>
      'Masque les aliments de la bibliothèque qui ne conviennent pas. Tu peux toujours tout afficher pendant une recherche.';

  @override
  String get healthDietAppliesNow => 'S’applique tout de suite';

  @override
  String get healthReminderTitle => 'Rappels de repas';

  @override
  String get healthReminderSwitch => 'Me rappeler à l’heure des repas';

  @override
  String get healthReminderNote =>
      'Uniquement si ce repas est prévu et pas encore enregistré.';

  @override
  String get healthReminderOff => 'Désactivé';

  @override
  String healthReminderTimeFor(String meal) {
    return 'Heure du rappel : $meal';
  }

  @override
  String healthReminderFor(String meal) {
    return 'Rappel : $meal';
  }

  @override
  String get healthSettingsTitle => 'Réglages santé';
}
