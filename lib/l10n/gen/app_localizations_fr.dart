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
  String get commonDone => 'Terminé';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonConfirm => 'Confirmer';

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
  String commonLevelShort(int level) {
    return 'Niv. $level';
  }

  @override
  String commonXp(int xp) {
    return '$xp XP';
  }

  @override
  String commonKcal(int value) {
    return '$value kcal';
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
  String get dashboardFocusLanesTitle => 'Domaines clés';

  @override
  String get dashboardFocusLanesSubtitle =>
      'Choisis le domaine qui a besoin d’attention aujourd’hui et fais avancer les autres en parallèle.';

  @override
  String dashboardWelcomeBack(String name) {
    return 'Bon retour, $name';
  }

  @override
  String get dashboardDefaultName => 'Héros';

  @override
  String get dashboardHeaderTagline =>
      'Un espace léger pour prendre de l’élan dans tous les domaines.';

  @override
  String dashboardNarrativeNearLevelUp(String name, int xpLeft, int nextLevel) {
    return '$name, tu es à $xpLeft XP du niveau $nextLevel. Un bon effort dans n’importe quel domaine et tu y es.';
  }

  @override
  String dashboardNarrativeAllGreen(String name, int level, int xpLeft) {
    return 'Tous les domaines sont au vert, $name. Niveau $level pleinement opérationnel — encore $xpLeft XP avant le prochain palier. Profite de cette avance pour aller plus loin.';
  }

  @override
  String dashboardNarrativeHabitsDoneHealthOpen(
    String name,
    int kcalLeft,
    int xpLeft,
    int level,
  ) {
    return 'Habitudes bouclées, $name. Plus que $kcalLeft kcal à enregistrer pour boucler la santé — $xpLeft XP t’attendent encore au niveau $level.';
  }

  @override
  String dashboardNarrativeHabitsDoneFinanceNegative(
    String name,
    int xpLeft,
    int nextLevel,
  ) {
    return 'Habitudes validées, $name. Repasse tes finances dans le positif et empoche l’XP — encore $xpLeft XP avant le niveau $nextLevel.';
  }

  @override
  String dashboardNarrativeHabitsDoneNoQuests(String name, int xpLeft) {
    return 'Habitudes réglées, $name. Lance une quête perso pour faire avancer le quatrième domaine et avaler plus vite les $xpLeft XP qui restent.';
  }

  @override
  String dashboardNarrativeHabitsNearlyDone(
    int remaining,
    String name,
    int level,
    int xpLeft,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: 'Plus que $remaining habitudes',
      one: 'Plus que $remaining habitude',
    );
    return '$_temp0, $name. Niveau $level, encore $xpLeft XP avant le suivant — termine tes habitudes et laisse l’élan porter les autres domaines.';
  }

  @override
  String dashboardNarrativeHabitsOpen(
    String name,
    int remaining,
    int level,
    int xpLeft,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '$remaining habitudes',
      one: '$remaining habitude',
    );
    return '$name, il te reste $_temp0 à faire aujourd’hui. Au niveau $level, chaque répétition fait grimper le compteur d’XP — encore $xpLeft XP.';
  }

  @override
  String dashboardNarrativeFinanceGap(String name, int xpLeft, int nextLevel) {
    return 'Redresse le mois, $name — combler le déficit est ta victoire la plus évidente pour l’instant. Encore $xpLeft XP avant le niveau $nextLevel, et tes indicateurs financiers s’envolent dès que la tendance repasse au positif.';
  }

  @override
  String dashboardNarrativeMilestones(
    int count,
    String name,
    int xpLeft,
    int level,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count étapes terminées',
      one: '$count étape terminée',
    );
    return '$_temp0, $name. Fais avancer tes quêtes en parallèle de tes habitudes — encore $xpLeft XP au niveau $level.';
  }

  @override
  String dashboardNarrativeDefault(String name, int level, int xpLeft) {
    return '$name, tu es niveau $level. Encore $xpLeft XP avant le suivant — aujourd’hui, on avance proprement dans chaque domaine. Enchaîne-les un par un.';
  }

  @override
  String get dashboardSnapshotTitle => 'Aperçu';

  @override
  String get dashboardSnapshotSubtitle =>
      'Un coup d’œil rapide sur ce qui avance en ce moment.';

  @override
  String dashboardHabitsCompletedToday(int completed, int total) {
    return '$completed/$total faites aujourd’hui';
  }

  @override
  String dashboardKcalTracked(int consumed, int target) {
    return '$consumed/$target kcal enregistrées';
  }

  @override
  String dashboardNetThisMonth(String amount) {
    return '$amount net ce mois-ci';
  }

  @override
  String dashboardSnapshotQuests(int quests, int milestones) {
    String _temp0 = intl.Intl.pluralLogic(
      quests,
      locale: localeName,
      other: '$quests quêtes actives',
      one: '$quests quête active',
    );
    String _temp1 = intl.Intl.pluralLogic(
      milestones,
      locale: localeName,
      other: '$milestones étapes terminées',
      one: '$milestones étape terminée',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String dashboardNet(String amount) {
    return '$amount net';
  }

  @override
  String dashboardQuestsActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count quêtes actives',
      one: '$count quête active',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskAllHabitsCompleted =>
      'Toutes les habitudes sont faites';

  @override
  String dashboardTaskFinishHabit(String habit) {
    return 'À terminer : $habit';
  }

  @override
  String dashboardTaskDoneToday(int completed, int total) {
    return '$completed/$total faites aujourd’hui';
  }

  @override
  String dashboardTaskHabitsRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habitudes restantes aujourd’hui',
      one: '$count habitude restante aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskPlanTomorrow => 'Planifie tes habitudes de demain';

  @override
  String get dashboardTaskCompleteRemainingHabits =>
      'Termine toutes les habitudes restantes';

  @override
  String get dashboardTaskCalorieTargetReached => 'Objectif calorique atteint';

  @override
  String dashboardTaskLogMoreKcal(int kcal) {
    return 'Enregistre encore environ $kcal kcal';
  }

  @override
  String get dashboardTaskNoFoodYet => 'Aucun aliment enregistré aujourd’hui';

  @override
  String dashboardTaskFoodEntriesToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aliments enregistrés aujourd’hui',
      one: '$count aliment enregistré aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskLogFirstActivity =>
      'Enregistre ta première activité du jour';

  @override
  String dashboardTaskActivityStreak(int count) {
    return 'Série d’activité : $count aujourd’hui';
  }

  @override
  String get dashboardTaskMovementSubtitle =>
      'Chaque séance notée fait grimper ton XP santé';

  @override
  String get dashboardTaskLogFirstTransaction =>
      'Enregistre ta première transaction du jour';

  @override
  String dashboardTaskTransactionsToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aujourd’hui : $count transactions enregistrées',
      one: 'Aujourd’hui : $count transaction enregistrée',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskDailyCaptureSubtitle =>
      'Tout noter chaque jour garde ton budget précis';

  @override
  String dashboardTaskTransactionSummary(String kind, String label) {
    return '$kind : $label';
  }

  @override
  String get dashboardTaskStayInSurplus => 'Reste dans le positif ce mois-ci';

  @override
  String dashboardTaskRecoverToBreakEven(String amount) {
    return 'Récupère $amount pour revenir à l’équilibre';
  }

  @override
  String get dashboardTaskCreateQuest => 'Crée une quête pour aujourd’hui';

  @override
  String dashboardTaskAdvanceQuest(String quest) {
    return 'Fais avancer : $quest';
  }

  @override
  String dashboardTaskActiveQuests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count quêtes actives',
      one: '$count quête active',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskCompleteOpenMilestone => 'Termine une étape en cours';

  @override
  String get dashboardTaskAllMilestonesComplete =>
      'Toutes les étapes sont terminées';

  @override
  String get dashboardTaskAddMilestones => 'Ajoute des étapes à ta quête';

  @override
  String dashboardTaskMilestonesCompletedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count étapes terminées au total',
      one: '$count étape terminée au total',
    );
    return '$_temp0';
  }

  @override
  String dashboardTasksComplete(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed/$total tâches terminées',
      one: '$completed/$total tâche terminée',
    );
    return '$_temp0';
  }

  @override
  String get dashboardOpenLane => 'Voir le domaine';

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
  String get financeTitle => 'Finances';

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
  String financeAlertLockedCategory(String category, int level) {
    return 'Les dépenses « $category » relèvent du niveau $level — elles peuvent freiner les objectifs de ton niveau actuel.';
  }

  @override
  String financeLevelCardTitle(int level) {
    return 'Parcours financier · Niveau $level';
  }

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
  String financeCreditStatus(String status) {
    return 'Crédit — $status';
  }

  @override
  String financeDebitStatus(String status) {
    return 'Débit — $status';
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
  String financeSummaryTitle(String month) {
    return '$month · non dépensé';
  }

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
  String get financeDeleteTransactionTitle => 'Supprimer la transaction ?';

  @override
  String financeDeleteTransactionBody(String label, String amount) {
    return '$label · $amount. L’XP gagnée sera aussi retirée.';
  }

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
  String financeCategoryLockedTooltip(int level) {
    return 'Fait partie du niveau $level';
  }

  @override
  String financeLockedCategoryTitle(String category, int level) {
    return '$category est une catégorie du niveau $level';
  }

  @override
  String get financeCapReachedTitle => 'Plafond mensuel atteint';

  @override
  String financeLockedCategoryBody(int level) {
    return 'Au niveau $level, le parcours se concentre sur l’essentiel. Tu peux enregistrer cette dépense — elle pèsera simplement sur les objectifs de ce niveau.';
  }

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
  String get financeOnboardingLabel => 'Configuration des finances';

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
  String get habitsTodaysMomentum => 'Ton élan du jour';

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
  String get habitsCompleteForToday => 'Valider pour aujourd’hui';

  @override
  String get habitsCompletedToday => 'Fait aujourd’hui ✓';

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
    );
    return '$_temp0';
  }

  @override
  String habitsStreakRestDay(String streak) {
    return '$streak · jour de repos';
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
  String get healthDailyTargets => 'Objectifs quotidiens';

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
  String healthFoodEntrySummary(int calories, int protein) {
    return '$calories kcal · $protein g de protéines';
  }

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
  String get healthFoodFromLibrary => 'Bibliothèque';

  @override
  String get healthFoodManual => 'Manuel';

  @override
  String get healthMeal => 'Repas';

  @override
  String get healthAddToLog => 'Ajouter au journal';

  @override
  String get healthSearchFoods => 'Rechercher un aliment';

  @override
  String get healthRegionAll => 'Toutes';

  @override
  String get healthFoodNoMatches =>
      'Aucun résultat. Passe en mode Manuel pour ajouter un aliment perso.';

  @override
  String get healthFoodPickRequired =>
      'Choisis un aliment ou utilise le mode Manuel';

  @override
  String healthFoodItemSummary(int calories, int protein, String serving) {
    return '$calories kcal · $protein g de protéines · $serving';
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
  String get healthRegionGlobal => 'International';

  @override
  String get healthRegionSouthAsian => 'Asie du Sud';

  @override
  String get healthRegionEastAsian => 'Asie de l’Est';

  @override
  String get healthRegionMediterranean => 'Méditerranée';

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
  String get categoryFinances => 'Finances';

  @override
  String get categoryHealth => 'Santé';

  @override
  String get categoryHabits => 'Habitudes';

  @override
  String get categoryCustom => 'Perso';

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
  String get sharedBackToDashboard => 'Retour au tableau de bord';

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
  String sharedLevelUpBanner(int level) {
    return 'NIVEAU SUPÉRIEUR ! Tu as atteint le niveau $level.';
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
  String get profileGuest => 'Invité';

  @override
  String get profileXpByCategory => 'XP par catégorie';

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
  String get questsScreenTitle => 'Perso';

  @override
  String get questsEmptyHint =>
      'Aucune quête perso pour l’instant. Crées-en une pour commencer à gagner de l’XP.';

  @override
  String get questsArchivedHeader => 'Archivées';

  @override
  String get questsNewQuestButton => 'Nouvelle quête';

  @override
  String get questsSummaryTitle => 'Crée ton propre parcours de quêtes';

  @override
  String get questsSummaryBody =>
      'Fixe-toi un objectif personnel, découpe chaque niveau en étapes et fais-le monter de niveau en les terminant. Cinq niveaux pour boucler une quête.';

  @override
  String get questsActiveQuestsStat => 'Quêtes actives';

  @override
  String get questsCompletedMilestonesStat => 'Étapes terminées';

  @override
  String questsCardStatusCompleted(int level) {
    return 'Terminée · Niveau $level';
  }

  @override
  String questsCardStatusProgress(
    int level,
    int maxLevel,
    int completed,
    int total,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed/$total étapes',
      one: '$completed/$total étape',
    );
    return 'Niveau $level/$maxLevel · $_temp0';
  }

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
  String get questsNoMilestonesHint =>
      'Aucune étape pour ce niveau. Ajoute-en une ci-dessus.';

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
  String get questsRestoreQuestButton => 'Restaurer la quête';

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
  String get questsOptionalHint => 'Facultatif';

  @override
  String get questsSaveChangesButton => 'Enregistrer les modifications';

  @override
  String get questsCreateQuestButton => 'Créer la quête';
}
