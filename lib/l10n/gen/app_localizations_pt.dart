// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Leveling Solo';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonDelete => 'Excluir';

  @override
  String get commonSave => 'Salvar';

  @override
  String get commonEdit => 'Editar';

  @override
  String get commonAdd => 'Adicionar';

  @override
  String get commonClose => 'Fechar';

  @override
  String get commonNotNow => 'Agora não';

  @override
  String get commonAllow => 'Permitir';

  @override
  String get commonToday => 'Hoje';

  @override
  String get commonYesterday => 'Ontem';

  @override
  String commonLevel(int level) {
    return 'Nível $level';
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
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String commonWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas',
      one: '$count semana',
    );
    return '$_temp0';
  }

  @override
  String get commonSomethingWrong => 'Algo deu errado. Tente novamente.';

  @override
  String get financeKindIncome => 'Receita';

  @override
  String get financeKindExpense => 'Despesa';

  @override
  String get financeKindTransfer => 'Poupança';

  @override
  String get financeCategorySalary => 'Salário';

  @override
  String get financeCategoryBusiness => 'Negócios';

  @override
  String get financeCategoryInvestment => 'Investimentos';

  @override
  String get financeCategoryGift => 'Presentes';

  @override
  String get financeCategoryFood => 'Alimentação';

  @override
  String get financeCategoryHousing => 'Moradia';

  @override
  String get financeCategoryTransport => 'Transporte';

  @override
  String get financeCategoryBills => 'Contas';

  @override
  String get financeCategoryShopping => 'Compras';

  @override
  String get financeCategoryHealth => 'Saúde';

  @override
  String get financeCategoryFun => 'Lazer';

  @override
  String get financeCategoryEducation => 'Educação';

  @override
  String get financeCategoryOther => 'Outros';

  @override
  String get financeCategorySavings => 'Poupança e investimentos';

  @override
  String get financeSettingsTitle => 'Orçamento e moeda';

  @override
  String financeAlertOverCap(String category, String spent, String cap) {
    return '$category passou do limite ($spent / $cap).';
  }

  @override
  String financeAlertNearCap(String category, String spent, String cap) {
    return '$category está perto do limite ($spent / $cap).';
  }

  @override
  String get financeAlertSpendingAboveIncome =>
      'Você gastou mais do que ganhou este mês.';

  @override
  String financeCriteriaLoggingDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Registrar movimentações em $days+ dias por mês',
    );
    return '$_temp0';
  }

  @override
  String financeCriteriaSavingsRate(int percent) {
    return 'Manter $percent%+ da renda sem gastar';
  }

  @override
  String financeCriteriaMinSavings(String amount) {
    return 'Poupar pelo menos $amount por mês';
  }

  @override
  String get financeCriteriaCaps =>
      'Ficar dentro de todos os limites de categoria';

  @override
  String get financeCriteriaTransfer =>
      'Mover dinheiro para poupança ou investimentos';

  @override
  String get financeCriteriaPassiveIncome =>
      'Renda de investimentos cobre um mês de gastos essenciais';

  @override
  String financeNextLevelHeading(int level, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Para chegar ao Nível $level: $months meses seguidos com',
      one: 'Para chegar ao Nível $level: $months mês seguido com',
    );
    return '$_temp0';
  }

  @override
  String financeFirstMonthPending(String month) {
    return 'Seu primeiro mês completo conta — verificado quando $month começar.';
  }

  @override
  String financeQualifyingMonths(int count, int total, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other:
          '$count/$total meses válidos seguidos (última verificação: $date).',
      one: '$count/$total mês válido seguido (última verificação: $date).',
    );
    return '$_temp0';
  }

  @override
  String financeLevelUpSnack(int level) {
    return 'Subiu de nível nas finanças! Agora no Nível $level.';
  }

  @override
  String financeClaimLevel(int level) {
    return 'Resgatar Nível $level';
  }

  @override
  String get financeBreakdownTitle => 'Para onde vai';

  @override
  String get financeAllTags => 'Todas as tags';

  @override
  String get financeNoSpendingThisMonth =>
      'Nenhum gasto registrado este mês ainda.';

  @override
  String financeBreakdownLegend(String category, String amount, int percent) {
    return '$category · $amount ($percent%)';
  }

  @override
  String get financeTopSpendingTags => 'Tags com mais gastos';

  @override
  String get financeIncomeVsSpending => 'Receitas vs. gastos';

  @override
  String get financePreviousMonth => 'Mês anterior';

  @override
  String get financeNextMonth => 'Próximo mês';

  @override
  String get financeStatIncome => 'Receitas';

  @override
  String get financeStatSpent => 'Gasto';

  @override
  String get financeStatSaved => 'Poupado / investido';

  @override
  String get financeSpendingBudget => 'Orçamento de gastos';

  @override
  String get financeSavingsGoal => 'Meta de poupança';

  @override
  String get financeBackToThisMonth => 'Voltar para este mês';

  @override
  String get financeNoTransactions => 'Nenhuma transação registrada ainda.';

  @override
  String financeNoTransactionsForTag(String tag) {
    return 'Nenhuma transação encontrada para a tag “$tag”.';
  }

  @override
  String get financeCurrencyDetectFailed =>
      'Não foi possível detectar uma moeda para a região deste dispositivo. Escolha uma abaixo.';

  @override
  String financeCurrencySetFromRegion(String code) {
    return 'Moeda definida como $code com base na região do seu dispositivo.';
  }

  @override
  String get financeMonthlySpendingBudget => 'Orçamento mensal de gastos';

  @override
  String get financeMonthlySavingsGoal => 'Meta mensal de poupança';

  @override
  String get financeSavingsAboveBudgetWarning =>
      'Sua meta de poupança é maior que seu orçamento de gastos — confira os dois valores.';

  @override
  String financeCurrencyLabel(String code, String symbol) {
    return 'Moeda · $code ($symbol)';
  }

  @override
  String get financeCurrencyChangeNote =>
      'A mudança só altera o rótulo das metas — transações antigas mantêm a moeda em que foram registradas.';

  @override
  String get financeUseDeviceRegion => 'Usar região do dispositivo';

  @override
  String get financeAddTransactionTitle => 'Adicionar transação';

  @override
  String get financeTransferExplainer =>
      'Dinheiro movido para poupança, depósitos ou investimentos. Não é gasto — conta para o que você guarda.';

  @override
  String get financeAmountLabel => 'Valor';

  @override
  String get financeAmountWholeError => 'Insira um valor inteiro';

  @override
  String financeAmountDecimalsError(int digits) {
    String _temp0 = intl.Intl.pluralLogic(
      digits,
      locale: localeName,
      other: 'Insira um valor com até $digits casas decimais',
      one: 'Insira um valor com até $digits casa decimal',
    );
    return '$_temp0';
  }

  @override
  String get financeAmountPositiveError => 'Insira um valor maior que zero';

  @override
  String get financeCategoryLabel => 'Categoria';

  @override
  String get financeSubcategoryLabel => 'Subcategoria';

  @override
  String get financePopularTags => 'Tags populares';

  @override
  String get financeCustomTagLabel => 'Tag personalizada';

  @override
  String get financeCustomTagHint => 'ex.: almoço da equipe';

  @override
  String get financeNoteLabel => 'Observação (opcional)';

  @override
  String get financeNoteHint => 'ex.: Almoço com a equipe';

  @override
  String get financeAddIncome => 'Adicionar receita';

  @override
  String get financeAddExpense => 'Adicionar despesa';

  @override
  String get financeAddSavings => 'Adicionar poupança';

  @override
  String get financeCapReachedTitle => 'Limite mensal atingido';

  @override
  String financeCapReachedBody(String category, String cap, int level) {
    return '$category tem um limite mensal de $cap no Nível $level, e este lançamento passa dele. Ficar dentro dos limites faz parte de conquistar o próximo nível.';
  }

  @override
  String get financeCapReview => 'Revisar';

  @override
  String get financeCapLogAnyway => 'Registrar mesmo assim';

  @override
  String get financeEnterValidAmount => 'Insira um valor válido';

  @override
  String get financeOnboardingHeadline =>
      'Defina seu ponto de partida em 60 segundos';

  @override
  String get financeOnboardingIntro =>
      'Seu nível inicial considera sua renda mensal (60%) e seu saldo bancário (40%), ajustados ao poder de compra de onde você mora. Ele só define seu ponto de partida — cada nível seguinte é conquistado com os meses que você registrar.';

  @override
  String get financeOnboardingCurrencyChanged =>
      'Moeda alterada. Informe a renda e o saldo de novo para atualizar o nível inicial recomendado.';

  @override
  String get financeChooseCurrency => 'Escolha sua moeda';

  @override
  String get financeMonthlyIncome => 'Renda mensal';

  @override
  String get financeMonthlyIncomeHint => 'ex.: 50.000';

  @override
  String get financeBankBalance => 'Saldo bancário atual';

  @override
  String get financeBankBalanceHint => 'ex.: 120.000';

  @override
  String get financeOnboardingStart => 'Começar minha jornada financeira';

  @override
  String get financeOnboardingSkip => 'Pular por agora (começar no nível 1)';

  @override
  String get financeOnboardingNextLevelsNote =>
      'Os próximos níveis são conquistados com os meses registrados: acompanhamento, taxa de poupança e respeito aos limites.';

  @override
  String get habitsScreenTitle => 'Hábitos';

  @override
  String get habitsNewHabitButton => 'Novo hábito';

  @override
  String habitsDueTodayProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done de $total hábitos de hoje concluídos',
      one: '$done de $total hábito de hoje concluído',
    );
    return '$_temp0';
  }

  @override
  String get habitsEmptyTitle =>
      'Comece com um hábito fácil demais para falhar';

  @override
  String get habitsEmptyBody =>
      'Reduza para menos de 2 minutos. Constância vence intensidade.';

  @override
  String get habitsDetailTitle => 'Hábito';

  @override
  String get habitsNotFound => 'Hábito não encontrado';

  @override
  String habitsLevelWithTitle(int level, String title) {
    return 'Nível $level · $title';
  }

  @override
  String habitsCurrentStreakLabel(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'week': 'Sequência atual (semanas)',
      'other': 'Sequência atual (dias)',
    });
    return '$_temp0';
  }

  @override
  String habitsLongestStreakLabel(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'week': 'Maior sequência (semanas)',
      'other': 'Maior sequência (dias)',
    });
    return '$_temp0';
  }

  @override
  String get habitsLevelProgressTitle => 'Progresso de nível';

  @override
  String get habitsMaxLevelNote => 'Nível máximo — proteja a sequência.';

  @override
  String habitsLevelProgressDays(int progress, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '$count dia',
    );
    return '$progress/$_temp0';
  }

  @override
  String habitsLevelProgressWeeks(int progress, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas',
      one: '$count semana',
    );
    return '$progress/$_temp0';
  }

  @override
  String get habitsLeveledUpSnack =>
      'Subiu de nível! Novo desafio desbloqueado.';

  @override
  String habitsLevelUpButton(int level) {
    return 'Subir para Nv$level';
  }

  @override
  String habitsDropLevelSuggested(int level) {
    return 'Falhou duas vezes — descer para Nv$level';
  }

  @override
  String habitsDropLevelButton(int level) {
    return 'Descer para Nv$level';
  }

  @override
  String get habitsIfThenTitle => 'Plano B Se-Então';

  @override
  String get habitsCompleteForToday => 'Concluir hoje';

  @override
  String get habitsCompletedToday => 'Feito hoje';

  @override
  String get habitsArchiveHabit => 'Arquivar hábito';

  @override
  String habitsDropLevelDialogTitle(int level) {
    return 'Descer para o Nível $level?';
  }

  @override
  String get habitsDropLevelDialogBody =>
      'Um hábito menor que você mantém vale mais que um grande que você pula. O progresso do nível recomeça; o XP que você ganhou continua.';

  @override
  String get habitsDropLevelConfirm => 'Descer um nível';

  @override
  String get habitsLevelPathTitle => 'A trilha de níveis';

  @override
  String get habitsEditorTitleNew => 'Novo hábito';

  @override
  String get habitsEditorTitleEdit => 'Editar hábito';

  @override
  String get habitsNameLabel => 'Nome do hábito';

  @override
  String get habitsNameHint => 'ex.: 1 flexão ao acordar';

  @override
  String get habitsNameRequired => 'Dê um nome a ele';

  @override
  String get habitsCategoryLabel => 'Categoria';

  @override
  String get habitsScheduleLabel => 'Frequência';

  @override
  String get habitsScheduleDaily => 'Diário';

  @override
  String get habitsSchedulePerWeek => 'Por semana';

  @override
  String get habitsScheduleWeekdays => 'Dias fixos';

  @override
  String habitsTimesPerWeek(int times) {
    String _temp0 = intl.Intl.pluralLogic(
      times,
      locale: localeName,
      other: '$times× por semana',
    );
    return '$_temp0';
  }

  @override
  String get habitsStartsAtLevelOne =>
      'Todo hábito começa no nível 1 — suba de nível mantendo a constância.';

  @override
  String get habitsTargetMinutesLabel => 'Meta de minutos';

  @override
  String get habitsAnchorLabel => 'Âncora (empilhamento de hábitos)';

  @override
  String get habitsAnchorHint => 'Depois de servir meu café da manhã…';

  @override
  String get habitsIfThenLabel => 'Plano B Se-Então';

  @override
  String get habitsIfThenHint =>
      'Se eu estiver viajando, então farei 10 agachamentos livres.';

  @override
  String get habitsAddReminder => 'Adicionar lembrete';

  @override
  String habitsReminderAt(String time) {
    return 'Lembrete às $time';
  }

  @override
  String get habitsSaveChanges => 'Salvar alterações';

  @override
  String get habitsCreateHabit => 'Criar hábito';

  @override
  String habitsCardSubtitle(int level, String title, String schedule) {
    return 'Nv $level · $title · $schedule';
  }

  @override
  String habitsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sequência de $count dias',
      one: 'Sequência de $count dia',
      zero: 'Ainda sem sequência',
    );
    return '$_temp0';
  }

  @override
  String habitsStreakWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sequência de $count semanas',
      one: 'Sequência de $count semana',
      zero: 'Ainda sem sequência',
    );
    return '$_temp0';
  }

  @override
  String get habitsReadyToLevelUp => 'Pronto para subir de nível';

  @override
  String get habitsNudgeMissedTwice =>
      'Falhou duas vezes — desça um nível em vez de desistir.';

  @override
  String get habitsNudgeMissedOnce => 'Falhou uma vez — nunca falhe duas.';

  @override
  String get habitsHistoryTitle => 'Histórico';

  @override
  String habitsHistorySummary(int done, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done conclusões nas últimas $weeks semanas',
      one: '$done conclusão nas últimas $weeks semanas',
    );
    return '$_temp0';
  }

  @override
  String get habitsLegendDone => 'Feito';

  @override
  String get habitsLegendNotDone => 'Não feito';

  @override
  String get habitsLegendRestDay => 'Dia de descanso';

  @override
  String get habitsScheduleEveryDay => 'Todo dia';

  @override
  String habitsLevelUpRequirementWeekly(int times, int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other:
          'Cumpra $times× por semana durante $periods semanas seguidas. Uma falha é perdoada; duas seguidas zeram o progresso.',
    );
    return '$_temp0';
  }

  @override
  String habitsLevelUpRequirementWeekdays(int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other:
          'Conclua $periods dias programados seguidos. Uma falha é perdoada; duas seguidas zeram o progresso.',
    );
    return '$_temp0';
  }

  @override
  String habitsLevelUpRequirementDaily(int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other:
          'Conclua o hábito $periods dias seguidos. Uma falha é perdoada; duas seguidas zeram o progresso.',
    );
    return '$_temp0';
  }

  @override
  String get habitsCategoryFitness => 'Exercícios';

  @override
  String get habitsCategoryLearning => 'Foco e Aprendizado';

  @override
  String get habitsCategoryMindfulness => 'Atenção plena';

  @override
  String get habitsCategoryOrganization => 'Organização';

  @override
  String get habitsLevel1Title => 'Micro-hábitos';

  @override
  String get habitsLevel1Goal =>
      'Construa a identidade sem depender de força de vontade. Menos de 2 minutos.';

  @override
  String get habitsLevel1Activity =>
      'Reduza o hábito ao mínimo absoluto — 1 flexão, 1 página, 3 respirações, arrumar 1 item.';

  @override
  String get habitsLevel2Title => 'Âncora e Empilhamento';

  @override
  String get habitsLevel2Goal =>
      'Ligue um hábito de 5-10 minutos a uma rotina automática que você já tem.';

  @override
  String get habitsLevel2Activity =>
      'Use o empilhamento de hábitos: “Depois de [âncora], vou [novo hábito].” 5-10 minutos.';

  @override
  String get habitsLevel3Title => 'Bloco de Foco Profundo';

  @override
  String get habitsLevel3Goal =>
      'Expanda para um bloco significativo de 20-30 minutos, sem distrações.';

  @override
  String get habitsLevel3Activity =>
      'Proteja um bloco cronometrado de 20-30 minutos, com as notificações desligadas antes de o relógio começar.';

  @override
  String get habitsLevel4Title => 'A Luta contra o Chefe';

  @override
  String get habitsLevel4Goal =>
      'Chegue à capacidade total com acompanhamento e um plano B se-então.';

  @override
  String get habitsLevel4Activity =>
      'Faça uma sessão completa de 45-60 minutos. Adicione um plano “Se-Então” para o hábito sobreviver ao caos.';

  @override
  String get habitsReminderTitle => 'Mantenha sua sequência viva 🔥';

  @override
  String habitsReminderBody(String habitName, String levelTitle) {
    return '$habitName — $levelTitle';
  }

  @override
  String get habitsRemoveReminder => 'Remover lembrete';

  @override
  String get healthTitle => 'Saúde';

  @override
  String get healthTodaysNutrition => 'Nutrição de hoje';

  @override
  String get healthCalories => 'Calorias';

  @override
  String get healthProtein => 'Proteína';

  @override
  String get healthCarbs => 'Carboidratos';

  @override
  String get healthFat => 'Gordura';

  @override
  String get healthAddFood => 'Adicionar alimento';

  @override
  String get healthNoFoodToday => 'Nenhum alimento registrado hoje.';

  @override
  String healthActivityCardTitle(int level) {
    return 'Atividade · Nível $level';
  }

  @override
  String healthActivitiesThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nesta semana',
    );
    return '$_temp0';
  }

  @override
  String healthActivityProgress(int progress, int target, String rule) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$progress / $target dias válidos · $rule',
      one: '$progress / $target dia válido · $rule',
    );
    return '$_temp0';
  }

  @override
  String healthActivityLevelUpSnack(int level) {
    return 'Subiu de nível em atividade! Agora no Nível $level.';
  }

  @override
  String healthActivityLevelUpButton(int level) {
    return 'Subir para o Nível $level';
  }

  @override
  String get healthLogActivity => 'Registrar atividade';

  @override
  String get healthNoActivity =>
      'Nenhuma sessão de atividade registrada ainda.';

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
  String get healthFoodName => 'Nome do alimento';

  @override
  String get healthFoodNameHint => 'ex.: Bowl de frango grelhado';

  @override
  String get healthFoodNameRequired => 'Dê um nome a ele';

  @override
  String get healthProteinGrams => 'Proteína (g)';

  @override
  String get healthCarbsGrams => 'Carboidratos (g)';

  @override
  String get healthFatGrams => 'Gordura (g)';

  @override
  String get healthActivity => 'Atividade';

  @override
  String get healthActivityLabelOptional => 'Nome (opcional)';

  @override
  String get healthActivityLabelHint => 'ex.: Volta matinal no parque';

  @override
  String get healthDuration => 'Duração';

  @override
  String get healthSessionQualifies =>
      'Conta para o progresso do seu nível de atividade.';

  @override
  String healthSessionTip(int minutes) {
    return 'Dica: $minutes+ minutos contam para o progresso de nível.';
  }

  @override
  String get healthIntensity => 'Intensidade';

  @override
  String get healthNotesOptional => 'Observações (opcional)';

  @override
  String get healthLogSession => 'Registrar sessão';

  @override
  String get healthDailyCalories => 'Calorias diárias';

  @override
  String get healthDailyProtein => 'Proteína diária';

  @override
  String get healthSaveTargets => 'Salvar metas';

  @override
  String get healthMealBreakfast => 'Café da manhã';

  @override
  String get healthMealLunch => 'Almoço';

  @override
  String get healthMealDinner => 'Jantar';

  @override
  String get healthMealSnack => 'Lanche';

  @override
  String get healthActivityTypeWalking => 'Caminhada';

  @override
  String get healthActivityTypeRunning => 'Corrida';

  @override
  String get healthActivityTypeCycling => 'Ciclismo';

  @override
  String get healthActivityTypeSwimming => 'Natação';

  @override
  String get healthActivityTypeStrength => 'Musculação';

  @override
  String get healthActivityTypeMobility => 'Mobilidade';

  @override
  String get healthActivityTypeSports => 'Esportes';

  @override
  String get healthActivityTypeOther => 'Outra';

  @override
  String get healthIntensityLight => 'Leve';

  @override
  String get healthIntensityModerate => 'Moderada';

  @override
  String get healthIntensityVigorous => 'Intensa';

  @override
  String get healthActivityLevel1Title => 'Base e Criação de Hábito';

  @override
  String get healthActivityLevel1Focus =>
      'Quebre o sedentarismo: caminhadas diárias de 10-15 min, pausas ativas e movimento embutido na rotina.';

  @override
  String get healthActivityLevel1Rule =>
      'Mexa-se em 7 dias válidos e depois suba de nível.';

  @override
  String get healthActivityLevel2Title => 'Construindo a Base Aeróbica';

  @override
  String get healthActivityLevel2Focus =>
      'Caminhada rápida de 20-30 min, 4-5 dias/semana; inclua natação ou ciclismo de baixo impacto.';

  @override
  String get healthActivityLevel2Rule =>
      'Mantenha a base aeróbica por 14 dias válidos.';

  @override
  String get healthActivityLevel3Title => 'Força Funcional';

  @override
  String get healthActivityLevel3Focus =>
      'Circuitos com peso corporal 2-3 dias/semana: agachamentos, flexões inclinadas, elevações de quadril, pranchas.';

  @override
  String get healthActivityLevel3Rule =>
      'Mantenha a combinação de cardio + força por 20 dias válidos.';

  @override
  String get healthActivityLevel4Title => 'Zona de Saúde Otimizada';

  @override
  String get healthActivityLevel4Focus =>
      '150 min de cardio moderado/semana + 2 sessões de força de corpo inteiro.';

  @override
  String get healthActivityLevel4Rule =>
      'A otimização é contínua — proteja a rotina.';

  @override
  String get appDataResetNotice =>
      'Não foi possível ler os dados deste dispositivo, então eles foram redefinidos. Se você usa uma conta, seu progresso está sendo restaurado do backup.';

  @override
  String get appSaveFailedNotice =>
      'Não foi possível salvar suas últimas alterações neste dispositivo. Verifique o espaço livre de armazenamento.';

  @override
  String get appStartingUp => 'Iniciando...';

  @override
  String get appStartupFailed => 'Falha ao iniciar';

  @override
  String get appUnknownError => 'Erro desconhecido';

  @override
  String get appHabitNotFound => 'Hábito não encontrado.';

  @override
  String get appQuestNotFound => 'Missão não encontrada.';

  @override
  String get categoryFinances => 'Finanças';

  @override
  String get categoryHealth => 'Saúde';

  @override
  String get categoryHabits => 'Hábitos';

  @override
  String get categoryCustom => 'Missões';

  @override
  String get categoryFinancesTagline => 'Da estabilidade à riqueza';

  @override
  String get categoryHealthTagline => 'Alimentação e atividade física';

  @override
  String get categoryHabitsTagline =>
      'Construa identidade, vença a resistência';

  @override
  String get categoryCustomTagline => 'Suas próprias missões';

  @override
  String get rankAwakened => 'Despertado';

  @override
  String get rankSeeker => 'Buscador';

  @override
  String get rankAdept => 'Adepto';

  @override
  String get rankVeteran => 'Veterano';

  @override
  String get rankElite => 'Elite';

  @override
  String get rankSovereign => 'Soberano';

  @override
  String rankBadgeLabel(String letter, String title) {
    return 'Rank $letter · $title';
  }

  @override
  String rankNextAt(String letter, int level) {
    return 'Rank $letter no nível $level';
  }

  @override
  String get sharedNotFoundTitle => 'Não encontrado';

  @override
  String get sharedPageNotFound => 'Esta página não existe.';

  @override
  String get sharedLevelRingLabel => 'NV';

  @override
  String sharedXpProgress(int current, int total) {
    return '$current/$total XP';
  }

  @override
  String sharedValueOfTarget(String value, String target) {
    return '$value / $target';
  }

  @override
  String get notifyAllowRemindersTitle => 'Permitir lembretes?';

  @override
  String notifyAllowRemindersBody(String appName) {
    return 'O $appName só envia os lembretes que você definir, no horário que escolher. Nada mais.';
  }

  @override
  String get notifyPermissionDenied =>
      'As notificações estão desativadas. Você pode ativá-las nas configurações do sistema.';

  @override
  String get notifyChannelHabitsName => 'Lembretes de hábitos';

  @override
  String get notifyChannelHabitsDescription =>
      'Incentivos para manter sua sequência viva';

  @override
  String get authNeedsConnection =>
      'Contas precisam de conexão com a internet. Tente novamente mais tarde.';

  @override
  String get authGoogleFailed =>
      'Falha ao entrar com o Google. Tente novamente.';

  @override
  String get authInvalidEmail => 'Esse endereço de e-mail parece inválido.';

  @override
  String get authWrongCredentials => 'E-mail ou senha incorretos.';

  @override
  String get authEmailInUse => 'Já existe uma conta com esse e-mail.';

  @override
  String get authWeakPassword => 'Use uma senha com pelo menos 6 caracteres.';

  @override
  String get authRecentLogin => 'Entre novamente para continuar.';

  @override
  String get authNetworkFailed =>
      'Sem conexão. Tente novamente quando estiver online.';

  @override
  String get authTooManyRequests =>
      'Muitas tentativas. Aguarde um momento e tente de novo.';

  @override
  String get authFailed => 'Falha na autenticação.';

  @override
  String get authLocalHero => 'Herói local';

  @override
  String get authGuestHero => 'Herói convidado';

  @override
  String get authIntro =>
      'Entre para fazer backup do seu progresso e usá-lo em todos os seus dispositivos. Tudo o que você registrou como convidado será mantido.';

  @override
  String get authContinueWithGoogle => 'Continuar com o Google';

  @override
  String get authEmailLabel => 'E-mail';

  @override
  String get authPasswordLabel => 'Senha';

  @override
  String get authPleaseWait => 'Aguarde…';

  @override
  String get authCreateAccount => 'Criar conta';

  @override
  String get authSignIn => 'Entrar';

  @override
  String get authHaveAccount => 'Já tenho uma conta';

  @override
  String get authCreateNewAccount => 'Criar uma nova conta';

  @override
  String get authAccountsUnavailable =>
      'As contas estão indisponíveis no momento. Você pode continuar usando o app — o progresso fica salvo neste dispositivo.';

  @override
  String get authContinueAsGuest => 'Continuar como convidado';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get profileDefaultName => 'Herói';

  @override
  String get profileAccountSubtitleSignedIn => 'Backup, sair, excluir conta';

  @override
  String get profileAccountSubtitleGuest =>
      'Entre para fazer backup do seu progresso';

  @override
  String get accountTitle => 'Conta e sincronização';

  @override
  String get accountDeleteTitle => 'Excluir conta';

  @override
  String get accountSignInOrCreate => 'Entrar ou criar uma conta';

  @override
  String get accountSignOut => 'Sair';

  @override
  String get accountSignOutConfirmTitle => 'Sair da conta?';

  @override
  String get accountSignOutConfirmBody =>
      'Seu progresso continua na sua conta. Este dispositivo será limpo e iniciará uma nova sessão de convidado.';

  @override
  String get accountSignedOut => 'Você saiu da conta.';

  @override
  String get accountSignedIn => 'Conectado';

  @override
  String get accountBackedUpToAccount =>
      'Seu progresso está salvo na sua conta.';

  @override
  String get accountGuest => 'Convidado';

  @override
  String get accountGuestCloudBody =>
      'O progresso está salvo nesta sessão de convidado. Entre para mantê-lo se reinstalar o app ou trocar de dispositivo.';

  @override
  String get accountGuestLocalTitle => 'Convidado (só neste dispositivo)';

  @override
  String get accountGuestLocalBody =>
      'O progresso fica salvo neste dispositivo.';

  @override
  String get accountSyncOff =>
      'Sincronização desativada — o progresso fica salvo neste dispositivo.';

  @override
  String get accountSyncOffline =>
      'Offline — as alterações serão enviadas quando você se reconectar.';

  @override
  String get accountSyncing => 'Sincronizando…';

  @override
  String get accountUpToDate => 'Tudo atualizado.';

  @override
  String accountUpToDateAt(String time) {
    return 'Atualizado · $time';
  }

  @override
  String get accountSyncError =>
      'Algumas alterações ainda não foram enviadas — tentando de novo automaticamente.';

  @override
  String get accountSyncNow => 'Sincronizar agora';

  @override
  String get accountDeleteConfirmTitle => 'Excluir conta e dados?';

  @override
  String get accountDeleteConfirmBody =>
      'Isso exclui permanentemente sua conta e tudo o que você registrou — hábitos, saúde, finanças, missões e XP — da nuvem e deste dispositivo. Não é possível desfazer.';

  @override
  String get accountDeleteGoogleReauth =>
      'Você precisará entrar com o Google de novo para confirmar.';

  @override
  String get accountConfirmPassword => 'Confirme sua senha';

  @override
  String get accountDeleteForever => 'Excluir para sempre';

  @override
  String get accountDeleted => 'Sua conta e seus dados foram excluídos.';

  @override
  String get accountDeleteFailed => 'Falha ao excluir. Tente novamente.';

  @override
  String get accountDeleteDescription =>
      'Remove sua conta e todos os dados que você registrou, da nuvem e deste dispositivo.';

  @override
  String get accountDeleteButton => 'Excluir conta e dados';

  @override
  String get privacyTitle => 'Política de privacidade';

  @override
  String get questsScreenTitle => 'Missões';

  @override
  String get questsArchivedHeader => 'Arquivadas';

  @override
  String get questsNewQuestButton => 'Nova missão';

  @override
  String get questsDetailTitle => 'Detalhes da missão';

  @override
  String get questsNotFound => 'Missão não encontrada';

  @override
  String get questsDeleteDialogTitle => 'Excluir missão?';

  @override
  String questsDeleteDialogBody(String title) {
    return 'Isso remove “$title”, todos os seus marcos e o XP que eles geraram.';
  }

  @override
  String questsLevelUpToast(int level) {
    return 'Missão subiu de nível! Nível $level — adicione os marcos dele.';
  }

  @override
  String get questsCompleteToast => 'Missão concluída! 🏆';

  @override
  String questsLevelMilestonesHeader(int level) {
    return 'Marcos do Nível $level';
  }

  @override
  String get questsAddMilestoneLabel => 'Adicionar marco';

  @override
  String get questsEarlierLevelsHeader => 'Níveis anteriores';

  @override
  String questsPastMilestone(int level, String title) {
    return 'Nv$level · $title';
  }

  @override
  String questsCompletedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Missão concluída em $dateString.';
  }

  @override
  String get questsFinalLevelRequirement =>
      'Nível final: conclua todos os marcos para completar a missão.';

  @override
  String questsLevelRequirement(int level, int nextLevel) {
    return 'Conclua todos os marcos do Nível $level para chegar ao Nível $nextLevel.';
  }

  @override
  String questsLevelOfMax(int level, int maxLevel) {
    return 'Nível $level de $maxLevel';
  }

  @override
  String get questsCompletedButton => 'Concluída';

  @override
  String get questsCompleteQuestButton => 'Concluir missão';

  @override
  String get questsLevelUpButton => 'Subir de nível';

  @override
  String get questsArchiveQuestButton => 'Arquivar missão';

  @override
  String get questsDeleteQuestButton => 'Excluir missão';

  @override
  String get questsRenameMilestoneTitle => 'Renomear marco';

  @override
  String get questsMilestoneTitleLabel => 'Título do marco';

  @override
  String get questsEditorEditTitle => 'Editar missão';

  @override
  String get questsEditorNewTitle => 'Nova missão';

  @override
  String get questsTitleLabel => 'Título da missão';

  @override
  String get questsTitleHint => 'ex.: Aprender solos de guitarra';

  @override
  String get questsTitleRequired => 'Dê um título à missão';

  @override
  String get questsDescriptionLabel => 'Descrição';

  @override
  String get questsDescriptionHint => 'Como é o sucesso para você?';

  @override
  String get questsEditorMilestonesHelp =>
      'Conclua todos eles para chegar ao nível 2. Você adiciona os marcos do próximo nível quando chegar lá.';

  @override
  String questsMilestoneNumberLabel(int number) {
    return 'Marco $number';
  }

  @override
  String get questsSaveChangesButton => 'Salvar alterações';

  @override
  String get questsCreateQuestButton => 'Criar missão';

  @override
  String get navToday => 'Hoje';

  @override
  String get navHabits => 'Hábitos';

  @override
  String get navHealth => 'Saúde';

  @override
  String get navMoney => 'Finanças';

  @override
  String get navQuests => 'Missões';

  @override
  String get undoAction => 'Desfazer';

  @override
  String appRankGemLabel(String letter) {
    return 'Rank $letter';
  }

  @override
  String get appBackToToday => 'Voltar para Hoje';

  @override
  String get habitsDisciplineLabel => 'Disciplina';

  @override
  String habitsTodayDone(int done, int total) {
    return '$done de $total concluídos';
  }

  @override
  String habitsCompleteHabitAction(String name) {
    return 'Concluir $name';
  }

  @override
  String habitsDoneTodayStatus(String name) {
    return '$name, feito hoje';
  }

  @override
  String habitsDoneThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'feito $count vezes nesta semana',
      two: 'feito duas vezes nesta semana',
      one: 'feito uma vez nesta semana',
    );
    return '$_temp0';
  }

  @override
  String habitsRestMeta(String schedule, String detail) {
    return '$schedule · $detail';
  }

  @override
  String habitsCompletedSnack(String name) {
    return '$name: feito por hoje';
  }

  @override
  String habitsArchivedSnack(String name) {
    return 'Hábito arquivado: $name';
  }

  @override
  String get habitsMoreOptions => 'Mais opções';

  @override
  String get habitsFewerTimesPerWeek => 'Menos vezes por semana';

  @override
  String get habitsMoreTimesPerWeek => 'Mais vezes por semana';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsSubtitle => 'Tema, som e companheiro';

  @override
  String get settingsAppearance => 'Aparência';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeNight => 'Noite';

  @override
  String get settingsThemeDay => 'Dia';

  @override
  String get settingsThemeHint =>
      'Sistema segue o modo claro ou escuro do seu dispositivo.';

  @override
  String get settingsFeedback => 'Som e vibração';

  @override
  String get settingsSound => 'Efeitos sonoros';

  @override
  String get settingsSoundHint => 'Sons suaves quando você conclui algo.';

  @override
  String get settingsSoundWebNote => 'O som ainda não está disponível na web';

  @override
  String get settingsHaptics => 'Vibração';

  @override
  String get settingsHapticsHint => 'Vibrações suaves em toques e recompensas.';

  @override
  String get settingsCompanion => 'Companheiro';

  @override
  String settingsCompanionShow(String name) {
    return 'Mostrar $name';
  }

  @override
  String settingsCompanionHint(String name) {
    return '$name deixa uma frase curta e amigável em algumas telas.';
  }

  @override
  String get settingsPipName => 'Nome do companheiro';

  @override
  String get settingsPipNameHelper => 'Salva quando você terminar de digitar.';

  @override
  String settingsPipNameSaved(String name) {
    return 'Combinado: $name.';
  }

  @override
  String get settingsAccountSection => 'Conta e privacidade';

  @override
  String get profileStatus => 'Seu status';

  @override
  String get profileLevelLabel => 'Nível';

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

    return '$xpString XP para o nível $level';
  }

  @override
  String get profileXpByArea => 'XP por área';

  @override
  String get profileBadges => 'Emblemas';

  @override
  String profileBadgesCount(int earned, int total) {
    return '$earned de $total';
  }

  @override
  String get profileBadgesSeeAll => 'Ver todos';

  @override
  String get profileBadgesEmpty =>
      'Seu primeiro emblema está a um pequeno passo.';

  @override
  String get profileShop => 'Loja';

  @override
  String get profileShopSubtitle =>
      'Use cintilas em mimos para seu companheiro';

  @override
  String get achTitle => 'Conquistas';

  @override
  String achEarnedCount(int earned, int total) {
    return '$earned de $total conquistadas';
  }

  @override
  String get achTitleHint =>
      'Alguns emblemas vêm com um título. Toque em um que você ganhou para usá-lo.';

  @override
  String achCurrentTitle(String title) {
    return 'Seu título: $title';
  }

  @override
  String achEarnedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Conquistado em $dateString';
  }

  @override
  String get achLocked => 'Bloqueado';

  @override
  String achUnlocksTitle(String title) {
    return 'Título: $title';
  }

  @override
  String get achWearing => 'Seu título';

  @override
  String get achUseTitle => 'Usar como título';

  @override
  String get achRemoveTitle => 'Remover título';

  @override
  String achTitleSet(String title) {
    return 'Agora você é $title.';
  }

  @override
  String get achTitleCleared => 'Título removido.';

  @override
  String get achTierBronze => 'Bronze';

  @override
  String get achTierSilver => 'Prata';

  @override
  String get achTierGold => 'Ouro';

  @override
  String get achTierPlatinum => 'Platina';

  @override
  String get achFirstHabitName => 'Primeiro passo';

  @override
  String get achStreak7Name => 'Constante';

  @override
  String get achStreak30Name => 'Inabalável';

  @override
  String get achMeals50Name => 'Prato cheio';

  @override
  String get achMoves25Name => 'Em movimento';

  @override
  String get achSpends100Name => 'Guarda-livros';

  @override
  String get achMilestones10Name => 'Marco a marco';

  @override
  String get achQuestCompleteName => 'Missão cumprida';

  @override
  String achRankName(String letter) {
    return 'Rank $letter';
  }

  @override
  String get achFirstBossName => 'Chefe derrotado';

  @override
  String get achBossHunterName => 'Caça aos chefes';

  @override
  String get achFirstPlayName => 'Hora de brincar';

  @override
  String get achFirstPurchaseName => 'Primeiro tesouro';

  @override
  String get achFullyGrownName => 'Crescimento completo';

  @override
  String achHabitsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Conclua $count hábitos.',
      one: 'Conclua um hábito pela primeira vez.',
    );
    return '$_temp0';
  }

  @override
  String achStreakDesc(int count) {
    return 'Alcance uma sequência de $count em qualquer hábito.';
  }

  @override
  String achMealsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Registre $count refeições.',
      one: 'Registre uma refeição.',
    );
    return '$_temp0';
  }

  @override
  String achMovesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Registre $count atividades que rendam XP.',
      one: 'Registre uma atividade que renda XP.',
    );
    return '$_temp0';
  }

  @override
  String achTransactionsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Registre $count transações.',
      one: 'Registre uma transação.',
    );
    return '$_temp0';
  }

  @override
  String achMilestonesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alcance $count marcos de missão.',
      one: 'Alcance um marco de missão.',
    );
    return '$_temp0';
  }

  @override
  String achQuestsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Conclua $count missões.',
      one: 'Conclua uma missão.',
    );
    return '$_temp0';
  }

  @override
  String achLevelDesc(int level) {
    return 'Alcance o nível $level.';
  }

  @override
  String achBossesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Derrote $count chefes semanais.',
      one: 'Derrote um chefe semanal.',
    );
    return '$_temp0';
  }

  @override
  String achPlaysDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Termine $count partidas premiadas na Clareira.',
      one: 'Termine uma partida premiada na Clareira.',
    );
    return '$_temp0';
  }

  @override
  String achPurchasesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Compre $count itens na loja.',
      one: 'Compre algo na loja.',
    );
    return '$_temp0';
  }

  @override
  String achFullyGrownDesc(int level) {
    return 'Ajude seu companheiro a crescer por completo: alcance o nível $level.';
  }

  @override
  String get achTitleSteady => 'Constante';

  @override
  String get achTitleUnbroken => 'Inabalável';

  @override
  String get achTitlePathfinder => 'Abre-Caminhos';

  @override
  String get achTitleBossbreaker => 'Quebra-Chefes';

  @override
  String get achTitleBossHunter => 'Caça-Chefes';

  @override
  String get achTitleGroveKeeper => 'Guarda da Clareira';

  @override
  String get authOr => 'ou';

  @override
  String get authShowPassword => 'Mostrar senha';

  @override
  String get authHidePassword => 'Ocultar senha';

  @override
  String get authGuestNote => 'Você pode entrar quando quiser pelo seu perfil.';

  @override
  String get accountStatus => 'Conta';

  @override
  String get accountSync => 'Sincronização';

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

    return '$valueString kcal acima';
  }

  @override
  String get healthMealsToday => 'Refeições de hoje';

  @override
  String get healthRecentSessions => 'Sessões recentes';

  @override
  String healthDeleteTooltip(String name) {
    return 'Excluir $name';
  }

  @override
  String healthEntryRemoved(String name) {
    return 'Removido: $name';
  }

  @override
  String get healthRecentFoods => 'Recentes';

  @override
  String healthStepDown(String amount) {
    return 'Diminuir em $amount';
  }

  @override
  String healthStepUp(String amount) {
    return 'Aumentar em $amount';
  }

  @override
  String get questsHudLabel => 'Jornada';

  @override
  String get questsPipIntro =>
      'Missões são grandes metas divididas em pequenos passos. Escolha uma para começar ou crie a sua.';

  @override
  String get questsStartWithHeader => 'Comece com';

  @override
  String questsTemplateMeta(int levels, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps passos',
      one: '$steps passo',
    );
    return '$levels níveis · começa com $_temp0';
  }

  @override
  String get questsTemplateRunTitle => 'Correr 10 km';

  @override
  String get questsTemplateRunStep1 => 'Correr 2 km sem parar';

  @override
  String get questsTemplateRunStep2 => 'Correr três vezes em uma semana';

  @override
  String get questsTemplateRunStep3 => 'Marcar uma data para seus 10 km';

  @override
  String get questsTemplateReadTitle => 'Ler 12 livros este ano';

  @override
  String get questsTemplateReadStep1 => 'Escolher seu primeiro livro';

  @override
  String get questsTemplateReadStep2 =>
      'Ler 20 páginas por dia durante uma semana';

  @override
  String get questsTemplateReadStep3 => 'Terminar seu primeiro livro';

  @override
  String get questsTemplateFundTitle =>
      'Criar uma reserva de emergência de 3 meses';

  @override
  String get questsTemplateFundStep1 => 'Somar um mês de gastos essenciais';

  @override
  String get questsTemplateFundStep2 => 'Abrir uma conta poupança separada';

  @override
  String get questsTemplateFundStep3 =>
      'Programar uma transferência mensal automática';

  @override
  String get questsCreateOwnButton => 'Criar sua própria missão';

  @override
  String questsCardLevel(int level, int maxLevel) {
    return 'Nv $level/$maxLevel';
  }

  @override
  String questsCardMilestones(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done/$total marcos',
      one: '$done/$total marco',
      zero: 'Nenhum marco ainda',
    );
    return '$_temp0';
  }

  @override
  String get questsStatusCompleted => 'Concluída';

  @override
  String get questsCardReadyToLevelUp => 'Pronta para subir de nível';

  @override
  String get questsCardReadyToComplete => 'Pronta para concluir';

  @override
  String questsMilestonesDoneSemantics(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done de $total marcos concluídos',
      one: '$done de $total marco concluído',
    );
    return '$_temp0';
  }

  @override
  String get questsLevelLabel => 'Nível';

  @override
  String get questsQuestMenuTooltip => 'Opções da missão';

  @override
  String get questsMilestoneMenuTooltip => 'Opções do marco';

  @override
  String get questsUnarchiveQuestButton => 'Desarquivar missão';

  @override
  String get questsArchivedToast => 'Missão arquivada';

  @override
  String get questsDeletedToast => 'Missão excluída';

  @override
  String get questsMilestoneDeletedToast => 'Marco excluído';

  @override
  String get questsArchivedNote =>
      'Esta missão está arquivada. Desarquive-a para continuar.';

  @override
  String get questsNoMilestonesYet => 'Ainda não há marcos neste nível.';

  @override
  String questsMilestoneLimitHint(int max) {
    return 'Até $max marcos por nível.';
  }

  @override
  String get questsRenameMilestoneAction => 'Renomear';

  @override
  String questsRemoveMilestoneTooltip(int number) {
    return 'Remover marco $number';
  }

  @override
  String get questsMilestoneRequired => 'Adicione pelo menos um marco';

  @override
  String get financeMoneyPathLabel => 'Trilha financeira';

  @override
  String get financeTipsLabel => 'Dicas';

  @override
  String get financeLevelGuideTitle =>
      'Cartões, empréstimos e gastos do dia a dia';

  @override
  String financeCardsLoansStatus(String status) {
    return 'Cartões e empréstimos · $status';
  }

  @override
  String financeEverydaySpendingStatus(String status) {
    return 'Gastos do dia a dia · $status';
  }

  @override
  String get financeNotSpentLabel => 'Não gasto';

  @override
  String get financeTransactionsTitle => 'Transações';

  @override
  String financeTransactionDeleted(String label) {
    return 'Transação excluída: $label';
  }

  @override
  String get financeDateLabel => 'Data';

  @override
  String get financeDateEarlier => 'Outro dia';

  @override
  String financeDatePickerHelp(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Registre até $days dias atrás',
      one: 'Registre até $days dia atrás',
    );
    return '$_temp0';
  }

  @override
  String get financeTagsAndNote => 'Tags e observação';

  @override
  String get financeBaselineTitle => 'Defina seu ponto de partida';

  @override
  String get financeBaselineBody =>
      'Informe sua renda mensal e seu saldo bancário para descobrir seu nível inicial. Leva um minuto.';

  @override
  String get financeBaselineAction => 'Definir agora';

  @override
  String get financeOnboardingPrivacy =>
      'Seus números ficam no seu dispositivo e no seu backup privado.';

  @override
  String financeOnboardingTargets(String budget, String savings) {
    return 'Metas iniciais: gastar até $budget e poupar $savings por mês. Você pode mudá-las quando quiser.';
  }

  @override
  String get bossNameSnoozeSlime => 'Geleca Soneca';

  @override
  String get bossNameDoomscrollWisp => 'Fogo-Fátuo do Feed';

  @override
  String get bossNameClutterGolem => 'Golem Guarda-Tudo';

  @override
  String get bossNameImpulseImp => 'Capetinha Consumista';

  @override
  String get bossFlavourSnoozeSlime =>
      'Ama o botão soneca um pouquinho demais.';

  @override
  String get bossFlavourDoomscrollWisp =>
      'Brilha mais forte a cada “só mais uma rolada”.';

  @override
  String get bossFlavourClutterGolem =>
      'Um monte simpático de coisas que nunca foram guardadas.';

  @override
  String get bossFlavourImpulseImp =>
      'Agarra moedas para coisas de que você não precisava.';

  @override
  String get bossSpriteSnoozeSlime =>
      'Geleca Soneca, uma gosma sonolenta de touca de dormir';

  @override
  String get bossSpriteDoomscrollWisp =>
      'Fogo-Fátuo do Feed, uma chaminha iluminada por um celular';

  @override
  String get bossSpriteClutterGolem =>
      'Golem Guarda-Tudo, uma pilha simpática de caixas e livros';

  @override
  String get bossSpriteImpulseImp =>
      'Capetinha Consumista, um diabinho abraçado a uma moeda';

  @override
  String get bossScreenLabel => 'Chefe semanal';

  @override
  String bossDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count dias',
      one: 'Último dia',
    );
    return '$_temp0';
  }

  @override
  String get bossHpLabel => 'HP';

  @override
  String bossHpValue(int hp, int max) {
    return '$hp / $max';
  }

  @override
  String bossHpSemantics(int hp, int max) {
    return 'Vida do chefe: $hp de $max';
  }

  @override
  String bossRule(int cap) {
    return 'Hábitos, refeições, treinos e finanças que você registrar nesta semana atingem o chefe, e missões concluídas e subidas de nível acertam com mais força. O chefe recebe no máximo $cap de dano por dia.';
  }

  @override
  String get bossLastHits => 'Últimos golpes';

  @override
  String get bossNoHits =>
      'Nenhum golpe ainda. Conclua um hábito ou registre uma refeição para acertar o primeiro.';

  @override
  String bossDamage(int damage) {
    return '−$damage';
  }

  @override
  String bossHitSemantics(String label, int damage) {
    return '$label, $damage de dano';
  }

  @override
  String get bossHitHabit => 'Hábito concluído';

  @override
  String get bossHitMeal => 'Refeição registrada';

  @override
  String get bossHitActivity => 'Atividade';

  @override
  String get bossHitMoney => 'Transação registrada';

  @override
  String get bossHitMilestone => 'Marco';

  @override
  String get bossHitLevelUp => 'Subida de nível';

  @override
  String get bossHitQuest => 'Missão cumprida';

  @override
  String get bossHitOther => 'Progresso';

  @override
  String get bossRewardTitle => 'Derrote-o até domingo';

  @override
  String bossRewardBody(int motes) {
    return '$motes cintilas. Seu primeiro chefe, e o quarto, também rendem um título.';
  }

  @override
  String bossDefeatedTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.EEEE(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Derrotado: $dateString';
  }

  @override
  String bossDefeatedBody(int motes) {
    return '+$motes cintilas para a Clareira do Pip. Um novo chefe chega na segunda-feira.';
  }

  @override
  String get bossDefeatedBadge => 'Derrotado';

  @override
  String get bossLastWeekLabel => 'Semana passada';

  @override
  String bossLastWeekBeaten(String name) {
    return 'Você derrotou $name.';
  }

  @override
  String bossLastWeekEscaped(String name, int hp) {
    return '$name escapou com $hp HP restantes. Esta semana é um novo começo.';
  }

  @override
  String get shopScreenLabel => 'Loja';

  @override
  String get shopTitle => 'Mimos para o Pip';

  @override
  String shopMotesSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cintilas',
      one: '$count cintila',
    );
    return '$_temp0';
  }

  @override
  String get shopTabAccessories => 'Acessórios';

  @override
  String get shopTabDecorations => 'Decorações';

  @override
  String get shopHint =>
      'Cintilas vêm de partidas premiadas na Clareira do Pip, de conquistas e do chefe semanal. Elas nunca mudam seu XP.';

  @override
  String get shopUnfundedTitle => 'Uma compra aguarda cintilas';

  @override
  String shopUnfundedBody(String items) {
    return 'A compra de $items foi feita em outro dispositivo quando não havia cintilas suficientes. Ela será liberada sozinha assim que você tiver o bastante.';
  }

  @override
  String get shopStateWearing => 'Usando';

  @override
  String get shopStateOwned => 'Na coleção';

  @override
  String get shopStateInGrove => 'Na clareira';

  @override
  String get shopStateHidden => 'Fora da clareira';

  @override
  String shopStateLocked(String letter) {
    return 'Libera no Rank $letter';
  }

  @override
  String shopStateNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count cintilas',
      one: 'Falta $count cintila',
    );
    return '$_temp0';
  }

  @override
  String get shopStateWaiting => 'Aguardando cintilas';

  @override
  String get shopItemBandana => 'Lenço';

  @override
  String get shopItemBell => 'Sininho';

  @override
  String get shopItemCape => 'Capa';

  @override
  String get shopItemLeafWings => 'Asas de folha';

  @override
  String get shopItemLantern => 'Lampião';

  @override
  String get shopItemBook => 'Livro';

  @override
  String get shopItemLanternPost => 'Poste de luz';

  @override
  String get shopItemFlowerBed => 'Canteiro de flores';

  @override
  String get shopItemBench => 'Banquinho';

  @override
  String get shopItemStonePath => 'Caminho de pedras';

  @override
  String get shopItemStarMobile => 'Móbile de estrelas';

  @override
  String get shopItemKoi => 'Carpa koi';

  @override
  String get shopDescBandana => 'Um lenço macio para pequenas aventuras.';

  @override
  String get shopDescBell => 'Um sininho que tilinta quando o Pip pula.';

  @override
  String get shopDescCape => 'Uma capa curta para dias de coragem.';

  @override
  String get shopDescLeafWings => 'Duas folhas que batem como asas.';

  @override
  String get shopDescLantern => 'Um lampião pequenino para passeios à noite.';

  @override
  String get shopDescBook => 'Um livro de bolso para momentos tranquilos.';

  @override
  String get shopDescLanternPost => 'Uma luz aconchegante ao lado do caminho.';

  @override
  String get shopDescFlowerBed => 'Um cantinho de flores serenas.';

  @override
  String get shopDescBench => 'Um lugar para sentar e descansar um pouco.';

  @override
  String get shopDescStonePath => 'Pedras para pisar pela grama.';

  @override
  String get shopDescStarMobile => 'Estrelinhas que giram com a brisa.';

  @override
  String get shopDescKoi => 'Uma carpa koi tranquila e feliz para o lago.';

  @override
  String get shopSlotNeck => 'Usado no pescoço';

  @override
  String get shopSlotBack => 'Usado nas costas';

  @override
  String get shopSlotHeld => 'Na mão do Pip';

  @override
  String get shopDecorationNote => 'Fica na Clareira do Pip';

  @override
  String shopPreviewAccessory(String item) {
    return 'Pip usando $item';
  }

  @override
  String shopBuyButton(int price) {
    return 'Comprar por $price cintilas';
  }

  @override
  String shopBuyConfirmTitle(String item) {
    return 'Comprar $item?';
  }

  @override
  String shopBuyConfirmBody(int price, int left) {
    return 'Custa $price cintilas. Vão sobrar $left.';
  }

  @override
  String get shopBuyConfirm => 'Comprar';

  @override
  String shopResultOk(String item) {
    return '$item já está com você!';
  }

  @override
  String get shopResultNotEnough => 'Ainda não há cintilas suficientes.';

  @override
  String shopResultRankLocked(String letter) {
    return 'Isto é liberado no Rank $letter.';
  }

  @override
  String get shopResultAlreadyOwned => 'Você já tem este item.';

  @override
  String get shopResultUnknown => 'Este item não está mais na loja.';

  @override
  String shopNotEnoughHint(int balance) {
    return 'Você tem $balance cintilas. Partidas premiadas na clareira e o chefe semanal rendem mais.';
  }

  @override
  String shopLockedHint(String letter, int level) {
    return 'Alcance o Rank $letter (nível $level) para comprar.';
  }

  @override
  String shopWaitingHint(int price) {
    return 'Comprado em outro dispositivo. Será liberado quando você tiver $price cintilas.';
  }

  @override
  String get shopLockedButton => 'Bloqueado';

  @override
  String get shopWear => 'Usar';

  @override
  String get shopTakeOff => 'Tirar';

  @override
  String shopWearReplaces(String item) {
    return 'Pip troca $item por este.';
  }

  @override
  String get shopShowInGrove => 'Mostrar na clareira';

  @override
  String get shopHideFromGrove => 'Esconder da clareira';

  @override
  String pipSemantics(String name, String mood, String form) {
    return '$name, $mood, forma $form';
  }

  @override
  String get pipMoodNeutral => 'em paz';

  @override
  String get pipMoodHappy => 'feliz';

  @override
  String get pipMoodCheer => 'comemorando';

  @override
  String get pipMoodThinking => 'pensando';

  @override
  String get pipMoodSleepy => 'com sono';

  @override
  String get pipFormSprout => 'Broto';

  @override
  String get pipFormTwoLeaves => 'Duas folhas';

  @override
  String get pipFormBud => 'Botão';

  @override
  String get pipFormBloom => 'Flor';

  @override
  String get pipFormLeafCrown => 'Coroa de folhas';

  @override
  String get pipFormCrown => 'Coroa';

  @override
  String pipNoticeHint(String name) {
    return 'Abre a clareira de $name';
  }

  @override
  String get pipLineAllDone => 'Tudo feito por hoje. Bom trabalho.';

  @override
  String pipLineStreakAtRisk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais $count hábitos hoje e as sequências deles continuam.',
      one: 'Mais um hábito hoje e a sequência dele continua.',
    );
    return '$_temp0';
  }

  @override
  String get pipLineLateNight =>
      'Já é tarde. O que falta pode esperar até amanhã.';

  @override
  String get pipLineMissedYesterday =>
      'Falhou ontem? Uma vez tudo bem. Só não falhe duas.';

  @override
  String get pipLineMealNotLogged =>
      'Nenhuma refeição registrada hoje. Quer adicionar uma?';

  @override
  String pipLineCloseToLevel(int xp, int level) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '$xpString XP para o nível $level. Falta pouco.';
  }

  @override
  String pipLineEvolutionSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais $count níveis até minha próxima forma.',
      one: 'Mais um nível até minha próxima forma.',
    );
    return '$_temp0';
  }

  @override
  String get pipLineRestDay =>
      'Nenhum hábito para hoje. Descansar também conta.';

  @override
  String get pipLineNewUser => 'Comece com uma coisa pequena. Eu acompanho.';

  @override
  String pipLineQuestsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count missões diárias. Pequenos passos contam.',
      one: 'Falta $count missão diária. Pequenos passos contam.',
    );
    return '$_temp0';
  }

  @override
  String todayDateLabel(String weekday, String date) {
    return '$weekday · $date';
  }

  @override
  String todayGreetingMorning(String name) {
    return 'Bom dia, $name';
  }

  @override
  String todayGreetingAfternoon(String name) {
    return 'Boa tarde, $name';
  }

  @override
  String todayGreetingEvening(String name) {
    return 'Boa noite, $name';
  }

  @override
  String get todayGreetingMorningPlain => 'Bom dia';

  @override
  String get todayGreetingAfternoonPlain => 'Boa tarde';

  @override
  String get todayGreetingEveningPlain => 'Boa noite';

  @override
  String get todayProfileTooltip => 'Perfil';

  @override
  String get todayStatusLabel => 'Seu status';

  @override
  String get todayLevelLabel => 'Nível';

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

    return '$xpString XP para o nível $level';
  }

  @override
  String todayXpBarLabel(int level) {
    return 'XP rumo ao nível $level';
  }

  @override
  String todayStatHabitsValue(int done, int total) {
    return '$done/$total';
  }

  @override
  String todayStatHabitsSemantics(int done, int total) {
    return 'Hábitos: $done de $total feitos hoje';
  }

  @override
  String todayStatHealthSemantics(int kcal) {
    final intl.NumberFormat kcalNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kcalString = kcalNumberFormat.format(kcal);

    return 'Saúde: $kcalString kcal registradas hoje';
  }

  @override
  String todayStatMoneySemantics(String amount) {
    return 'Finanças: saldo de $amount este mês';
  }

  @override
  String todayStatQuestsSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Missões: $count ativas',
      one: 'Missões: $count ativa',
    );
    return '$_temp0';
  }

  @override
  String get todayStatNone => '–';

  @override
  String todayStatNoneSemantics(String area) {
    return '$area: nada ainda';
  }

  @override
  String get todayDailyQuests => 'Missões diárias';

  @override
  String todayQuestsProgress(int done, int total) {
    return '$done de $total concluídas';
  }

  @override
  String get todayQuestsEmpty => 'Nada na lista de hoje. Aproveite a calma.';

  @override
  String get todayQuestMeal => 'Registrar uma refeição';

  @override
  String todayQuestMove(int minutes) {
    return '$minutes minutos de movimento';
  }

  @override
  String get todayQuestSpend => 'Registrar os gastos de hoje';

  @override
  String get todayQuestSetupHabit => 'Comece seu primeiro hábito';

  @override
  String get todayQuestSetupHabitSubtitle => 'Algo pequeno para fazer todo dia';

  @override
  String get todayQuestSetupQuest => 'Comece uma missão';

  @override
  String get todayQuestSetupQuestSubtitle =>
      'Uma grande meta, dividida em pequenos passos';

  @override
  String get todayQuestSetupMoney => 'Configure suas finanças';

  @override
  String get todayQuestSetupMoneySubtitle => 'Leva cerca de um minuto';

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
    return 'Concluir: $title';
  }

  @override
  String todayDoneStatus(String title) {
    return '$title, concluído';
  }

  @override
  String todayUndoAction(String title) {
    return 'Marcar como não feito: $title';
  }

  @override
  String todayQuestDoneSnack(String title) {
    return 'Concluído: $title';
  }

  @override
  String todayQuestDoneXpSnack(String title, int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return 'Concluído: $title · +$xpString XP';
  }

  @override
  String onboardingStep(int step, int total) {
    return 'Passo $step de $total';
  }

  @override
  String get onboardingSkip => 'Pular';

  @override
  String get onboardingBack => 'Voltar';

  @override
  String get onboardingContinue => 'Continuar';

  @override
  String onboardingMeetPip(String name) {
    return 'Oi, eu sou $name. Vou acompanhar seu progresso e dar um empurrãozinho, com carinho.';
  }

  @override
  String onboardingPipForm(String rank, String form) {
    return 'Rank $rank · $form';
  }

  @override
  String get onboardingNameQuestion => 'Como posso chamar você?';

  @override
  String get onboardingNameHint => 'Seu nome';

  @override
  String get onboardingNameNote => 'Você pode mudar isso depois no Perfil.';

  @override
  String onboardingFocusGreeting(String name) {
    return 'Muito prazer, $name.';
  }

  @override
  String get onboardingFocusQuestion => 'No que você quer trabalhar?';

  @override
  String get onboardingFocusNote =>
      'Escolha quantas quiser. Suas missões diárias seguem essas áreas; se não escolher nenhuma, valem todas.';

  @override
  String get onboardingHabitQuestion => 'Escolha um primeiro hábito';

  @override
  String get onboardingHabitNote =>
      'A ideia é começar pequeno. Você pode mudar quando quiser.';

  @override
  String get onboardingHabitStart => 'Começar com este hábito';

  @override
  String get onboardingFinish => 'Vamos lá';

  @override
  String get onboardingHabitRead => 'Ler 10 páginas';

  @override
  String get onboardingHabitWater => 'Beber um copo de água';

  @override
  String get onboardingHabitWalk => 'Caminhar por 10 minutos';

  @override
  String get onboardingHabitStretch => 'Alongar-se por 5 minutos';

  @override
  String get onboardingHabitMeditate => 'Meditar por 5 minutos';

  @override
  String get onboardingHabitPlan => 'Planejar o amanhã';

  @override
  String onboardingHabitMeta(String category, int minutes) {
    return '$category · $minutes min por dia';
  }

  @override
  String get onboardingHabitCreateError =>
      'Não foi possível adicionar o hábito. Você pode adicioná-lo depois em Hábitos.';

  @override
  String get groveHud => 'Clareira do Pip';

  @override
  String get groveTitle => 'Faça uma pausa';

  @override
  String get groveSceneLabel =>
      'Clareira do Pip: um lago, uma árvore brilhante e o mural semanal';

  @override
  String get groveHop => 'Pip Pula';

  @override
  String get groveHopHint => 'Jogar um jogo de pulos no lago';

  @override
  String get groveBreathe => 'Respirar';

  @override
  String get groveBreatheHint => 'Respire devagar com o Pip';

  @override
  String get groveBoss => 'Chefe semanal';

  @override
  String get groveBossHint => 'Veja o chefe desta semana';

  @override
  String get groveShop => 'Loja';

  @override
  String get groveGames => 'Jogos';

  @override
  String get groveShopHint => 'Use cintilas em decorações e acessórios';

  @override
  String get grovePlaysTitle => 'Partidas premiadas hoje';

  @override
  String grovePlaysCount(int left, int max) {
    return '$left de $max';
  }

  @override
  String grovePlaysSemantics(int left, int max, int used) {
    return 'Partidas premiadas restantes hoje: $left de $max. Usadas hoje: $used.';
  }

  @override
  String get grovePlaysBody =>
      'Cada missão diária concluída rende uma partida. Os jogos dão cintilas para a Clareira do Pip, nunca XP.';

  @override
  String groveMotesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cintilas',
      one: '$count cintila',
    );
    return '$_temp0';
  }

  @override
  String groveMotesUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cintilas',
      one: 'cintila',
    );
    return '$_temp0';
  }

  @override
  String get groveRewardSaving => 'Salvando sua partida…';

  @override
  String groveRewardEarned(int motes) {
    return '+$motes cintilas para a Clareira do Pip';
  }

  @override
  String get groveRewardPractice =>
      'Partida de treino. Conclua uma missão diária para ganhar uma partida premiada.';

  @override
  String groveRewardAllUsed(int max) {
    return 'Partida de treino. As $max partidas premiadas de hoje já foram usadas.';
  }

  @override
  String get groveBackToGrove => 'Voltar à clareira';

  @override
  String get grovePause => 'Pausar';

  @override
  String get grovePaused => 'Pausado';

  @override
  String get groveResume => 'Continuar';

  @override
  String get groveStartOver => 'Recomeçar';

  @override
  String get hopHint => 'Toque para pular · segure para ir mais alto';

  @override
  String get hopGameLabel =>
      'Pip Pula. Toque para pular, segure para um salto mais alto.';

  @override
  String hopTimeLeft(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Faltam $seconds segundos',
      one: 'Falta $seconds segundo',
    );
    return '$_temp0';
  }

  @override
  String hopHearts(int left, int total) {
    return '$left de $total corações restantes';
  }

  @override
  String get hopTimeUp => 'Acabou o tempo!';

  @override
  String get hopOutOfHearts => 'Sem corações';

  @override
  String get hopScore => 'Pontos';

  @override
  String get hopMotes => 'Cintilas';

  @override
  String get hopPads => 'Pousos';

  @override
  String get hopBest => 'Recorde';

  @override
  String get hopNewBest => 'Novo recorde!';

  @override
  String get hopPlayAgain => 'Jogar de novo';

  @override
  String get breatheHud => 'Respire com o Pip';

  @override
  String get breathePattern => 'Quadrada · 4-4-4-4';

  @override
  String get breathePatternLabel =>
      'Respiração quadrada: inspire, segure, expire e segure, 4 segundos cada';

  @override
  String get breatheGetReady => 'Prepare-se';

  @override
  String get breatheIn => 'Inspire';

  @override
  String get breatheHold => 'Segure';

  @override
  String get breatheOut => 'Expire';

  @override
  String breatheCycle(int current, int total) {
    return 'Respiração $current de $total';
  }

  @override
  String get breatheHint =>
      'Toque e segure enquanto inspira.\nSolte para expirar.';

  @override
  String breatheCountsToward(String habit) {
    return 'Concluir conta para $habit';
  }

  @override
  String get breatheFinishedTitle => 'Muito bem';

  @override
  String breatheFinishedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count respirações lentas com o Pip.',
      one: '$count respiração lenta com o Pip.',
    );
    return '$_temp0';
  }

  @override
  String breatheMarkDone(String habit) {
    return 'Marcar $habit como feito';
  }

  @override
  String breatheMarkedDone(String habit) {
    return '$habit: feito por hoje';
  }

  @override
  String get breatheAgain => 'Respirar de novo';

  @override
  String get celebrateLevelUp => 'Subiu de nível';

  @override
  String get celebrateLevel => 'Nível';

  @override
  String celebrateLevelShort(int level) {
    return 'Nv $level';
  }

  @override
  String celebratePipGrewLabel(String name, int from, int to) {
    return '$name passou do nível $from para o nível $to';
  }

  @override
  String get celebrateMarkSpot => 'Pintinha';

  @override
  String get celebrateMarkSash => 'Faixa';

  @override
  String get celebrateMarkSpark => 'Faísca';

  @override
  String get celebrateMarkArms => 'Bracinhos';

  @override
  String get celebrateMarkTassel => 'Pompom';

  @override
  String get celebrateMarkEyeGlint => 'Brilho no olhar';

  @override
  String get celebrateMarkBlush => 'Rubor';

  @override
  String get celebrateMarkRankPin => 'Broche de rank';

  @override
  String get celebrateMarkAura => 'Aura';

  @override
  String get celebrateMarkGoldRim => 'Borda dourada';

  @override
  String celebrateMarkGained(String mark) {
    return '+ $mark';
  }

  @override
  String celebrateFoundSpot(String name) {
    return '$name ganhou uma pintinha nova';
  }

  @override
  String celebrateFoundSash(String name) {
    return '$name ganhou uma faixa';
  }

  @override
  String celebrateFoundSpark(String name) {
    return '$name ganhou uma faísca';
  }

  @override
  String celebrateFoundArms(String name) {
    return '$name ganhou bracinhos';
  }

  @override
  String celebrateFoundTassel(String name) {
    return '$name ganhou um pompom';
  }

  @override
  String celebrateFoundEyeGlint(String name) {
    return 'Os olhos de $name ganharam brilho';
  }

  @override
  String celebrateFoundBlush(String name) {
    return '$name ganhou um leve rubor';
  }

  @override
  String celebrateFoundRankPin(String name) {
    return '$name conquistou um broche de rank';
  }

  @override
  String celebrateFoundAura(String name) {
    return '$name ganhou uma aura suave';
  }

  @override
  String celebrateFoundGoldRim(String name) {
    return '$name conquistou uma borda dourada';
  }

  @override
  String celebrateFoundMarks(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name ganhou $count marcas novas',
      one: '$name ganhou uma marca nova',
    );
    return '$_temp0';
  }

  @override
  String celebrateFullyGrown(String name) {
    return '$name cresceu por completo e tem orgulho de você';
  }

  @override
  String get celebrateMarkPerLevel =>
      'Uma nova marca de crescimento por nível.';

  @override
  String celebrateUntilTwoLeaves(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais $count níveis até $name ganhar duas folhas no Rank $letter.',
      one: 'Mais $count nível até $name ganhar duas folhas no Rank $letter.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilBud(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais $count níveis até $name ganhar um botão no Rank $letter.',
      one: 'Mais $count nível até $name ganhar um botão no Rank $letter.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilBloom(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais $count níveis até $name florescer no Rank $letter.',
      one: 'Mais $count nível até $name florescer no Rank $letter.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilLeafCrown(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Mais $count níveis até $name ganhar uma coroa de folhas no Rank $letter.',
      one:
          'Mais $count nível até $name ganhar uma coroa de folhas no Rank $letter.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilCrown(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Mais $count níveis até $name conquistar sua coroa no Rank $letter.',
      one: 'Mais $count nível até $name conquistar sua coroa no Rank $letter.',
    );
    return '$_temp0';
  }

  @override
  String celebrateFinalForm(String name) {
    return '$name está na forma final. Cada nível ainda traz uma marca.';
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
    return 'para o nível $level';
  }

  @override
  String get celebrateNice => 'Legal';

  @override
  String get celebrateSystemNotice => 'Aviso do sistema';

  @override
  String get celebrateRankUp => 'Subiu de rank';

  @override
  String celebrateRankReached(int level) {
    return 'Você chegou ao nível $level. Cada hábito, refeição, gasto e marco que você registrou trouxe você até aqui.';
  }

  @override
  String celebrateGrewTwoLeaves(String name) {
    return '$name ganhou duas folhas';
  }

  @override
  String celebrateGrewBud(String name) {
    return '$name ganhou um botão';
  }

  @override
  String celebrateGrewBloom(String name) {
    return '$name floresceu';
  }

  @override
  String celebrateGrewLeafCrown(String name) {
    return '$name ganhou uma coroa de folhas';
  }

  @override
  String celebrateGrewCrown(String name) {
    return '$name ganhou uma coroa';
  }

  @override
  String get celebrateGrowthRule =>
      'Uma nova forma a cada rank, uma nova marca a cada nível.';

  @override
  String get celebrateTotalXp => 'XP total';

  @override
  String get celebrateNextRank => 'Próximo rank';

  @override
  String get celebrateTopRank => 'Rank máximo alcançado';

  @override
  String get celebrateContinue => 'Continuar';

  @override
  String get celebrateSkip => 'Pular';

  @override
  String celebrateLevelUpAnnouncement(int level) {
    return 'Subiu de nível! Você chegou ao nível $level.';
  }

  @override
  String celebrateRankUpAnnouncement(String rank) {
    return 'Subiu de rank! Agora você é $rank.';
  }

  @override
  String get todayQuestMealHint => 'Qualquer refeição ou lanche';

  @override
  String get todayQuestMoveHint => 'Uma caminhada conta';

  @override
  String get todayQuestSpendHint => 'Tudo que você gastou ou recebeu';

  @override
  String get todayAttrSetUp => 'Configurar';

  @override
  String get todayAttrStartOne => 'Começar';

  @override
  String get fireflyTitle => 'Caça aos Vaga-lumes';

  @override
  String get fireflyHotspotHint => 'Pegue vaga-lumes num pote na clareira';

  @override
  String get fireflyGameLabel =>
      'Caça aos Vaga-lumes. Arraste para mover o Pip e pegue os vaga-lumes no pote.';

  @override
  String get fireflyHint => 'Arraste para mover o Pip · pegue os vaga-lumes';

  @override
  String fireflyJarLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vaga-lumes no pote',
      one: '$count vaga-lume no pote',
    );
    return '$_temp0';
  }

  @override
  String get fireflyGlow => 'Brilho';

  @override
  String fireflyGlowAt(int count) {
    return '×2 com $count';
  }

  @override
  String get fireflyDouble => '×2';

  @override
  String fireflyGlowStreak(int count, int total) {
    return 'Sequência de brilho: $count de $total';
  }

  @override
  String fireflyGlowActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pote brilhando: as próximas $count capturas valem dobrado',
      one: 'Pote brilhando: a próxima captura vale dobrado',
    );
    return '$_temp0';
  }

  @override
  String fireflyPoints(int points) {
    return '+$points';
  }

  @override
  String get fireflyFireflies => 'Vaga-lumes';

  @override
  String get fireflyGolden => 'Douradas';

  @override
  String fireflyResultAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Acabou o tempo! Você fez $score pontos.',
      one: 'Acabou o tempo! Você fez $score ponto.',
    );
    return '$_temp0';
  }

  @override
  String get glideTitle => 'Voo da Folha';

  @override
  String get glideHotspotHint => 'Voe numa folha caindo entre os galhos';

  @override
  String get glideGameLabel =>
      'Voo da Folha. Toque para subir e passe pelos espaços entre os galhos.';

  @override
  String get glideHint => 'Toque para subir · passe entre os galhos';

  @override
  String glideScoreLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pontos: $count pontos',
      one: 'Pontos: $count ponto',
    );
    return '$_temp0';
  }

  @override
  String get glideGaps => 'Passagens';

  @override
  String get glideDew => 'Orvalho';

  @override
  String glideOutOfHeartsAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Sem corações. Você fez $score pontos.',
      one: 'Sem corações. Você fez $score ponto.',
    );
    return '$_temp0';
  }

  @override
  String get lanternTitle => 'Eco das Lanternas';

  @override
  String get lanternHotspotHint =>
      'Veja as lanternas acenderem e repita na mesma ordem';

  @override
  String get lanternGameLabel =>
      'Eco das Lanternas. Veja as lanternas acenderem e toque nelas na mesma ordem.';

  @override
  String get lanternHint => 'Veja as lanternas · depois toque na mesma ordem';

  @override
  String get lanternRound => 'Rodada';

  @override
  String lanternRoundLabel(int round) {
    return 'Rodada $round';
  }

  @override
  String get lanternWatch => 'Observe';

  @override
  String get lanternYourTurn => 'Sua vez';

  @override
  String lanternProgress(int step, int total) {
    return '$step/$total';
  }

  @override
  String lanternWatchStatus(int step, int total) {
    return 'Observe: passo $step de $total';
  }

  @override
  String lanternTurnStatus(int step, int total) {
    return 'Sua vez: passo $step de $total';
  }

  @override
  String get lanternLeaf => 'Folha';

  @override
  String get lanternMoon => 'Lua';

  @override
  String get lanternStar => 'Estrela';

  @override
  String get lanternDrop => 'Gota';

  @override
  String lanternButton(String name) {
    return 'Lanterna $name';
  }

  @override
  String lanternButtonLit(String name) {
    return 'Lanterna $name, acesa';
  }

  @override
  String get lanternMistakeAnnounce => 'Essa não. Veja de novo.';

  @override
  String get lanternLanterns => 'Lanternas';

  @override
  String get lanternPerfect => 'Eco perfeito!';

  @override
  String lanternOutOfHeartsAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Sem corações. Você repetiu $score rodadas.',
      one: 'Sem corações. Você repetiu $score rodada.',
    );
    return '$_temp0';
  }

  @override
  String lanternPerfectAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Eco perfeito! Você repetiu todas as $score rodadas.',
      one: 'Eco perfeito! Você repetiu $score rodada.',
    );
    return '$_temp0';
  }

  @override
  String get grovePipGreetMorning => 'Bom dia! O lago ainda está acordando.';

  @override
  String get grovePipGreetAfternoon =>
      'Boa tarde. A grama está quentinha hoje.';

  @override
  String get grovePipGreetEvening =>
      'Boa noite. A clareira está tão quieta agora.';

  @override
  String grovePipGreetName(String name) {
    return 'Oi, $name. Que bom que você passou por aqui.';
  }

  @override
  String grovePipNudge(int count, String game) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restam $count partidas premiadas. $game?',
      one: 'Resta $count partida premiada. $game?',
    );
    return '$_temp0';
  }

  @override
  String grovePipMotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cintilas guardadas até agora. Vai somando.',
      one: '$count cintila guardada até agora. Vai somando.',
    );
    return '$_temp0';
  }

  @override
  String get grovePipMotesNone =>
      'Nenhuma cintila ainda. As partidas premiadas trazem algumas.';

  @override
  String get grovePipIdleFireflies => 'Os vaga-lumes saíram esta noite.';

  @override
  String get grovePipIdlePollen => 'Olha, o pólen está dançando.';

  @override
  String get grovePipIdleHere => 'Eu gosto daqui.';

  @override
  String get grovePipIdlePond => 'O lago está tão calmo. Bonito, né?';

  @override
  String get grovePipIdleTree =>
      'A árvore velha cantarola quando o vento sopra.';

  @override
  String get grovePipTickles => 'Faz cócegas!';

  @override
  String get grovePipWake => 'Ah! Só estava descansando os olhos.';

  @override
  String grovePipLabel(String name) {
    return '$name. Toque para conversar, toque e segure para ver o cartão de $name';
  }

  @override
  String grovePipPetAction(String name) {
    return 'Fazer carinho em $name';
  }

  @override
  String grovePipCardForm(String form) {
    return 'Forma: $form';
  }

  @override
  String grovePipCardMarks(int count, int total) {
    return '$count de $total marcas de crescimento';
  }

  @override
  String get grovePipCardWearingNone =>
      'Nada ainda. A loja tem algumas coisinhas.';

  @override
  String grovePipRenameTitle(String name) {
    return 'Renomear $name';
  }

  @override
  String get foodCategoryBreakfast => 'Café da manhã';

  @override
  String get foodCategoryBreadsRice => 'Arroz e pães';

  @override
  String get foodCategoryDals => 'Dals e leguminosas';

  @override
  String get foodCategoryCurries => 'Curries';

  @override
  String get foodCategorySouthIndian => 'Sul da Índia';

  @override
  String get foodCategorySnacks => 'Salgados';

  @override
  String get foodCategorySweets => 'Doces';

  @override
  String get foodCategoryDrinks => 'Bebidas';

  @override
  String get foodCategoryFruitsVeg => 'Frutas e vegetais';

  @override
  String get foodCategoryProtein => 'Laticínios, ovos e castanhas';

  @override
  String get foodCategoryGlobal => 'Básicos e internacionais';

  @override
  String get foodCategoryMine => 'Meu alimento';

  @override
  String get foodFilterAll => 'Todos';

  @override
  String get foodFilterMine => 'Meus alimentos';

  @override
  String get foodUnitGram => 'g';

  @override
  String get foodUnitMl => 'ml';

  @override
  String foodUnitSmall(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'unidades pequenas',
      one: 'unidade pequena',
    );
    return '$_temp0';
  }

  @override
  String foodUnitMedium(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'unidades médias',
      one: 'unidade média',
    );
    return '$_temp0';
  }

  @override
  String foodUnitLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'unidades grandes',
      one: 'unidade grande',
    );
    return '$_temp0';
  }

  @override
  String foodUnitPiece(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'unidades',
      one: 'unidade',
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
      other: 'tigelas',
      one: 'tigela',
    );
    return '$_temp0';
  }

  @override
  String foodUnitPlate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pratos',
      one: 'prato',
    );
    return '$_temp0';
  }

  @override
  String foodUnitCup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'xícaras',
      one: 'xícara',
    );
    return '$_temp0';
  }

  @override
  String foodUnitGlass(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'copos',
      one: 'copo',
    );
    return '$_temp0';
  }

  @override
  String foodUnitTbsp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'colheres de sopa',
      one: 'colher de sopa',
    );
    return '$_temp0';
  }

  @override
  String foodUnitTsp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'colheres de chá',
      one: 'colher de chá',
    );
    return '$_temp0';
  }

  @override
  String foodUnitSlice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fatias',
      one: 'fatia',
    );
    return '$_temp0';
  }

  @override
  String foodUnitScoop(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'scoops',
      one: 'scoop',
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
    return '$value g de proteína';
  }

  @override
  String foodFibreAmount(String value) {
    return '$value g de fibra';
  }

  @override
  String foodTotalsSummary(String kcal, String protein, String fibre) {
    return '$kcal kcal · $protein g de proteína · $fibre g de fibra';
  }

  @override
  String foodPer100g(String values) {
    return 'Por 100 g: $values';
  }

  @override
  String foodPer100ml(String values) {
    return 'Por 100 ml: $values';
  }

  @override
  String get foodFibre => 'Fibra';

  @override
  String get foodKcalUnit => 'kcal';

  @override
  String foodMealToday(String meal) {
    return '$meal · Hoje';
  }

  @override
  String get foodChangeMeal => 'Trocar refeição';

  @override
  String get foodQuickAdd => 'Adição rápida';

  @override
  String get foodSearchHint => 'Buscar alimentos: poha, dal, chawal…';

  @override
  String get foodSearchClear => 'Limpar busca';

  @override
  String get foodMyMeals => 'Minhas refeições';

  @override
  String foodSavedMealSummary(int count, String kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens · $kcal kcal',
      one: '1 item · $kcal kcal',
    );
    return '$_temp0';
  }

  @override
  String get foodAddAll => 'Adicionar tudo';

  @override
  String foodAddAllOf(String name) {
    return 'Adicionar tudo de $name ao prato';
  }

  @override
  String foodOptionsFor(String name) {
    return 'Opções de $name';
  }

  @override
  String get foodDeleteSavedMeal => 'Excluir refeição salva';

  @override
  String foodDeleted(String name) {
    return 'Excluído: $name';
  }

  @override
  String get foodSavePlateTitle => 'Salve um prato';

  @override
  String get foodSavePlateBody => 'Registre de novo com um toque';

  @override
  String foodLibraryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Biblioteca · $countString alimentos',
      one: 'Biblioteca · 1 alimento',
    );
    return '$_temp0';
  }

  @override
  String foodMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resultados',
      one: '1 resultado',
    );
    return '$_temp0';
  }

  @override
  String foodAddTooltip(String name) {
    return 'Adicionar $name';
  }

  @override
  String foodAdded(String name) {
    return 'Adicionado: $name';
  }

  @override
  String get foodYours => 'Seu';

  @override
  String get foodCantFind => 'Não encontrou?';

  @override
  String get foodCreateFood => 'Criar alimento';

  @override
  String foodNoMatches(String query) {
    return 'Nenhum resultado para “$query”';
  }

  @override
  String get foodNoMatchesBody =>
      'Crie uma vez e ele estará aqui da próxima vez, ou informe os valores na adição rápida.';

  @override
  String foodPlateItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Prato · $count itens',
      one: 'Prato · 1 item',
    );
    return '$_temp0';
  }

  @override
  String get foodReview => 'Revisar';

  @override
  String get foodDiscardTitle => 'Descartar este prato?';

  @override
  String get foodDiscardBody => 'Os alimentos nele não serão registrados.';

  @override
  String get foodDiscard => 'Descartar';

  @override
  String get foodLoading => 'Carregando alimentos';

  @override
  String get foodSize => 'Tamanho';

  @override
  String get foodMeasure => 'Medida';

  @override
  String get foodGramsChip => 'Gramas';

  @override
  String get foodMlChip => 'ml';

  @override
  String get foodTotalWeight => 'Peso total';

  @override
  String get foodAddToPlate => 'Adicionar ao prato';

  @override
  String get foodLogJustThis => 'Registrar só este';

  @override
  String get foodUpdate => 'Atualizar';

  @override
  String get foodRemove => 'Remover';

  @override
  String get foodEditFood => 'Editar alimento';

  @override
  String get foodYourPlate => 'Seu prato';

  @override
  String get foodBackToSearch => 'Voltar à busca';

  @override
  String foodChangeAmountOf(String name) {
    return 'Alterar quantidade de $name';
  }

  @override
  String foodRemoveItem(String name) {
    return 'Remover $name';
  }

  @override
  String get foodAddMore => 'Adicionar mais alimentos';

  @override
  String get foodPlateEmpty => 'Seu prato está vazio.';

  @override
  String get foodOnThisPlate => 'kcal neste prato';

  @override
  String get foodAfterThisMeal => 'Depois desta refeição';

  @override
  String get foodEstimates => 'Valores estimados';

  @override
  String get foodSaveAsMeal => 'Salvar como minha refeição';

  @override
  String get foodSaveAsMealBody => 'Registre este prato de novo com um toque';

  @override
  String get foodMealName => 'Nome da refeição';

  @override
  String foodDefaultMealName(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Meu café da manhã',
      'lunch': 'Meu almoço',
      'dinner': 'Meu jantar',
      'other': 'Meu lanche',
    });
    return '$_temp0';
  }

  @override
  String foodLogMeal(String kcal) {
    return 'Registrar refeição · $kcal kcal';
  }

  @override
  String foodMealLogged(String meal, String kcal) {
    return '$meal registrado · $kcal kcal';
  }

  @override
  String foodMealSaved(String name) {
    return 'Refeição salva como $name';
  }

  @override
  String get foodQuickAddBody =>
      'Digite os valores de um rótulo ou de um cardápio.';

  @override
  String get foodKcalLabel => 'Calorias (kcal)';

  @override
  String get foodKcalRequired => 'Informe as calorias';

  @override
  String get foodFibreGrams => 'Fibra (g)';

  @override
  String foodValueTooHigh(String max) {
    return 'No máximo $max';
  }

  @override
  String get foodEditorPer100 => 'Valores por 100 g';

  @override
  String get foodEditorPer100Hint =>
      'Copie da embalagem ou de uma receita. Você pode alterá-los depois.';

  @override
  String get foodPieceWeight => 'Peso de uma unidade (opcional)';

  @override
  String get foodPieceWeightHelp => 'Permite registrar por unidade.';

  @override
  String get foodSaveFood => 'Salvar alimento';

  @override
  String get foodNotFound => 'Este alimento não existe mais.';

  @override
  String foodEditItem(String name) {
    return 'Editar $name';
  }

  @override
  String foodMoveTo(String meal) {
    return 'Mover para $meal';
  }

  @override
  String get foodDeleteMeal => 'Excluir refeição';

  @override
  String get healthDailyFibre => 'Fibra diária';

  @override
  String get foodEnterNumber => 'Insira um número';

  @override
  String get notifyChannelMealsName => 'Lembretes de refeições';

  @override
  String get notifyChannelMealsDescription =>
      'Um aviso na hora da refeição, quando a refeição planejada ainda não foi registrada';

  @override
  String get mealReminderTitleBreakfast => 'Hora do café da manhã';

  @override
  String get mealReminderTitleLunch => 'Hora do almoço';

  @override
  String get mealReminderTitleDinner => 'Hora do jantar';

  @override
  String get mealReminderTitleSnack => 'Hora do lanche';

  @override
  String mealReminderBody(String foods) {
    return 'Planejado: $foods';
  }

  @override
  String planQuestMealLogged(String meal, int kcal) {
    return '$meal registrado · $kcal kcal';
  }

  @override
  String get dietVeg => 'Vegetariano';

  @override
  String get dietEgg => 'Contém ovo';

  @override
  String get dietNonVeg => 'Não vegetariano';

  @override
  String dietHidden(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ocultos pela sua dieta',
      one: '1 oculto pela sua dieta',
    );
    return '$_temp0';
  }

  @override
  String get dietShowAll => 'Mostrar todos';

  @override
  String get dietShowingAll => 'Mostrando todos os alimentos';

  @override
  String get dietHideAgain => 'Ocultar de novo';

  @override
  String get dietNoMatchesTitle => 'Nada aqui combina com sua dieta';

  @override
  String dietNoMatchesBody(int count, String query) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countString alimentos correspondem a “$query”, mas não à sua dieta.',
      one: '1 alimento corresponde a “$query”, mas não à sua dieta.',
    );
    return '$_temp0';
  }

  @override
  String foodPlanTitle(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Planejar café da manhã',
      'lunch': 'Planejar almoço',
      'dinner': 'Planejar jantar',
      'other': 'Planejar um lanche',
    });
    return '$_temp0';
  }

  @override
  String foodPlanHud(String meal, String date) {
    return '$meal · $date';
  }

  @override
  String get foodPlanForDay => 'Planejado para o dia';

  @override
  String get foodPlanRepeat => 'Planejar para';

  @override
  String foodPlanEveryWeekday(String weekday) {
    return 'A cada $weekday';
  }

  @override
  String foodPlanOnlyDate(String date) {
    return 'Só $date';
  }

  @override
  String foodPlanSave(String kcal) {
    return 'Salvar no plano · $kcal kcal';
  }

  @override
  String get foodPlanTooBig =>
      'Este prato está grande demais para o plano. Tire alguns alimentos.';

  @override
  String get foodPlanPastDay => 'Dias passados não podem ser alterados.';

  @override
  String get foodPlanDiscardTitle => 'Descartar estas alterações?';

  @override
  String get foodPlanDiscardBody => 'O plano fica como estava.';

  @override
  String get planTitle => 'Plano de refeições';

  @override
  String planWeekLabel(int week, String range) {
    return 'Semana $week · $range';
  }

  @override
  String planDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get planPreviousWeek => 'Semana anterior';

  @override
  String get planNextWeek => 'Próxima semana';

  @override
  String get planMoreOptions => 'Mais opções';

  @override
  String get planCopyDay => 'Copiar dia';

  @override
  String get planTemplates => 'Modelos';

  @override
  String get planClearDay => 'Limpar dia';

  @override
  String get planUseWeekly => 'Usar plano semanal';

  @override
  String planDayTotals(
    String kcal,
    String kcalTarget,
    String fibre,
    String fibreTarget,
  ) {
    return '$kcal / $kcalTarget kcal · $fibre / $fibreTarget g de fibra';
  }

  @override
  String get planChangedToday => 'Alterado para hoje';

  @override
  String get planChangedThisDay => 'Alterado para este dia';

  @override
  String planAddMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Planejar café da manhã',
      'lunch': 'Planejar almoço',
      'dinner': 'Planejar jantar',
      'other': 'Planejar um lanche',
    });
    return '$_temp0';
  }

  @override
  String get planNothingPlanned => 'Nada planejado';

  @override
  String get planCopyToDays => 'Copiar para outros dias';

  @override
  String get planClearThisDay => 'Remover só neste dia';

  @override
  String planClearEveryWeek(String weekday) {
    return 'Remover a cada $weekday';
  }

  @override
  String planMealCleared(String meal) {
    return '$meal removido';
  }

  @override
  String planDayCleared(String day) {
    return 'Refeições de $day removidas';
  }

  @override
  String planBackToWeekly(String day) {
    return 'O plano semanal vale de novo para $day';
  }

  @override
  String get planRepeatsNote =>
      'Seu plano se repete toda semana. Toque em uma refeição para alterá-la.';

  @override
  String planItemCounted(String qty, String food) {
    return '$qty $food';
  }

  @override
  String get planEmptyTitle => 'Planeje suas refeições uma vez';

  @override
  String get planEmptyBody =>
      'O plano se repete toda semana, e qualquer dia pode ser alterado à parte.';

  @override
  String get planEmptyStart => 'Planejar as refeições de hoje';

  @override
  String get planEmptyTemplate => 'Começar com um modelo';

  @override
  String get planEmptyMyMeals =>
      'Você pode escolher entre suas refeições salvas (Minhas refeições).';

  @override
  String planClearDayTitle(String day) {
    return 'Limpar o plano de $day?';
  }

  @override
  String planClearDayBody(String weekday) {
    return 'Limpar só esta data ou a cada $weekday no seu plano semanal?';
  }

  @override
  String get planClearOnlyThisDate => 'Só esta data';

  @override
  String planCopyDayTitle(String day) {
    return 'Copiar $day';
  }

  @override
  String planCopyMealTitle(String meal, String day) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Copiar o café da manhã de $day',
      'lunch': 'Copiar o almoço de $day',
      'dinner': 'Copiar o jantar de $day',
      'other': 'Copiar o lanche de $day',
    });
    return '$_temp0';
  }

  @override
  String get planCopyTo => 'Copiar para';

  @override
  String get planCopyRepeat => 'Repetir';

  @override
  String get planCopyEveryWeek => 'Toda semana';

  @override
  String get planCopyOnlyDates => 'Só nestas datas';

  @override
  String get planCopyReplaces =>
      'Isso substitui o que está planejado nesses dias.';

  @override
  String planCopyConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copiar para $count dias',
      one: 'Copiar para 1 dia',
      zero: 'Copiar',
    );
    return '$_temp0';
  }

  @override
  String planCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copiado para $count dias',
      one: 'Copiado para 1 dia',
    );
    return '$_temp0';
  }

  @override
  String get planCopyNothing => 'Ainda não há nada planejado neste dia.';

  @override
  String planDayPast(String day) {
    return '$day, já passou';
  }

  @override
  String get planTemplatesEmpty =>
      'Salve uma semana de que você gosta e aplique-a de novo quando quiser.';

  @override
  String planTemplateMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count refeições',
      one: '1 refeição',
    );
    return '$_temp0';
  }

  @override
  String get planTemplateApply => 'Aplicar';

  @override
  String get planTemplateRename => 'Renomear';

  @override
  String get planTemplateSaveWeek => 'Salvar esta semana como modelo';

  @override
  String planTemplateDefaultName(String date) {
    return 'Semana de $date';
  }

  @override
  String get planTemplateName => 'Nome do modelo';

  @override
  String get planTemplateNameRequired => 'Dê um nome a ele';

  @override
  String planTemplateLimit(int count) {
    return 'Você pode manter até $count modelos. Exclua um para salvar outro.';
  }

  @override
  String get planTemplateEmptyWeek =>
      'Planeje algumas refeições nesta semana para salvá-la.';

  @override
  String planTemplateApplyTitle(String name) {
    return 'Aplicar “$name”?';
  }

  @override
  String get planTemplateApplyBody =>
      'Isso substitui seu plano semanal. Os dias passados ficam como estavam.';

  @override
  String get planTemplateResetChanged => 'Redefinir também os dias alterados';

  @override
  String planTemplateApplied(String name) {
    return 'Aplicado: “$name”';
  }

  @override
  String planTemplateDeleted(String name) {
    return 'Excluído: “$name”';
  }

  @override
  String get planPlannedTag => 'Planejado';

  @override
  String get planAteThis => 'Comi isso';

  @override
  String get planChange => 'Alterar';

  @override
  String planLogMeal(String meal) {
    return 'Registrar $meal como planejado';
  }

  @override
  String get planInvite =>
      'Planeje as refeições uma vez; elas se repetem toda semana';

  @override
  String get planInviteAction => 'Abrir plano de refeições';

  @override
  String todayQuestPlanTitle(int done, int total) {
    return 'Comer como planejado · $done de $total';
  }

  @override
  String todayQuestPlanNext(String meal, String foods) {
    return '$meal a seguir: $foods';
  }

  @override
  String get todayQuestPlanDone => 'Todas as refeições planejadas registradas';

  @override
  String todayQuestPlanLog(String meal) {
    return 'Registrar $meal como planejado';
  }

  @override
  String get groceryTitle => 'Lista de compras';

  @override
  String get groceryThisWeek => 'Esta semana';

  @override
  String get groceryNextWeek => 'Próxima semana';

  @override
  String get groceryToBuy => 'Para comprar';

  @override
  String get groceryToCook => 'Para cozinhar';

  @override
  String get groceryMine => 'Meus itens';

  @override
  String groceryTicked(int done, int total) {
    return '$done de $total marcados';
  }

  @override
  String groceryMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count refeições',
      one: '1 refeição',
    );
    return '$_temp0';
  }

  @override
  String groceryTimes(String count) {
    return '× $count';
  }

  @override
  String groceryKg(String value) {
    return '$value kg';
  }

  @override
  String groceryLitres(String value) {
    return '$value L';
  }

  @override
  String get groceryAddHint => 'Adicionar um item';

  @override
  String get groceryAmountHint => 'Quantidade';

  @override
  String get groceryAdd => 'Adicionar à lista';

  @override
  String groceryRemove(String name) {
    return 'Remover $name';
  }

  @override
  String get groceryEmpty => 'Ainda não há nada planejado para esta semana.';

  @override
  String groceryNoteToday(String sunday) {
    return 'Do seu plano de refeições, de hoje até $sunday. As quantidades são arredondadas para cima.';
  }

  @override
  String groceryNoteWeek(String monday, String sunday) {
    return 'Do seu plano de refeições, de $monday a $sunday. As quantidades são arredondadas para cima.';
  }

  @override
  String get groceryCopy => 'Copiar';

  @override
  String get groceryCopied => 'Lista de compras copiada';

  @override
  String get groceryLoading => 'Preparando sua lista';

  @override
  String get healthDietTitle => 'Dieta';

  @override
  String get healthDietEverything => 'Tudo';

  @override
  String get healthDietEgg => 'Vegetariano com ovo';

  @override
  String get healthDietVeg => 'Vegetariano';

  @override
  String get healthDietNote =>
      'Oculta os alimentos da biblioteca que não combinam. Na busca, você ainda pode mostrar todos.';

  @override
  String get healthDietAppliesNow => 'Vale na hora';

  @override
  String get healthReminderTitle => 'Lembretes de refeições';

  @override
  String get healthReminderSwitch => 'Lembrar nos horários das refeições';

  @override
  String get healthReminderNote =>
      'Só quando a refeição estiver planejada e ainda não registrada.';

  @override
  String get healthReminderOff => 'Desativado';

  @override
  String healthReminderTimeFor(String meal) {
    return 'Horário do lembrete: $meal';
  }

  @override
  String healthReminderFor(String meal) {
    return 'Lembrete: $meal';
  }

  @override
  String get healthSettingsTitle => 'Configurações de saúde';
}
