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
  String get commonDone => 'Concluído';

  @override
  String get commonClose => 'Fechar';

  @override
  String get commonRetry => 'Tentar de novo';

  @override
  String get commonConfirm => 'Confirmar';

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
  String commonLevelShort(int level) {
    return 'Nv$level';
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
  String get dashboardFocusLanesTitle => 'Áreas de foco';

  @override
  String get dashboardFocusLanesSubtitle =>
      'Escolha a área que precisa de atenção hoje e mantenha as outras avançando em paralelo.';

  @override
  String dashboardWelcomeBack(String name) {
    return 'Que bom te ver, $name';
  }

  @override
  String get dashboardDefaultName => 'Herói';

  @override
  String get dashboardHeaderTagline =>
      'Um espaço mais leve para ganhar ritmo em todas as áreas.';

  @override
  String dashboardNarrativeNearLevelUp(String name, int xpLeft, int nextLevel) {
    return '$name está a $xpLeft XP do nível $nextLevel. Um bom avanço em qualquer área leva você lá agora mesmo.';
  }

  @override
  String dashboardNarrativeAllGreen(String name, int level, int xpLeft) {
    return 'Todas as áreas no verde, $name. Nível $level a todo vapor — faltam $xpLeft XP para o próximo nível. Use a folga para ir mais fundo.';
  }

  @override
  String dashboardNarrativeHabitsDoneHealthOpen(
    String name,
    int kcalLeft,
    int xpLeft,
    int level,
  ) {
    return 'Hábitos do dia concluídos, $name. Registre mais $kcalLeft kcal para fechar a área de saúde — $xpLeft XP ainda esperam por você no nível $level.';
  }

  @override
  String dashboardNarrativeHabitsDoneFinanceNegative(
    String name,
    int xpLeft,
    int nextLevel,
  ) {
    return 'Hábitos garantidos, $name. Deixe a área financeira no positivo e embolse o XP — faltam $xpLeft para o nível $nextLevel.';
  }

  @override
  String dashboardNarrativeHabitsDoneNoQuests(String name, int xpLeft) {
    return 'Hábitos em dia, $name. Crie uma missão personalizada para impulsionar a quarta área e acelerar a escalada de $xpLeft XP.';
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
      other: 'Faltam $remaining hábitos',
      one: 'Falta $remaining hábito',
    );
    return '$_temp0, $name. O nível $level está a $xpLeft XP do próximo — conclua a lista e deixe o embalo levar as outras áreas.';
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
      other: '$remaining hábitos pendentes',
      one: '$remaining hábito pendente',
    );
    return '$name ainda tem $_temp0 hoje. No nível $level, cada repetição consistente faz o XP subir — faltam $xpLeft.';
  }

  @override
  String dashboardNarrativeFinanceGap(String name, int xpLeft, int nextLevel) {
    return 'Recupere o mês, $name — cobrir o déficit financeiro é a vitória mais clara agora. Faltam $xpLeft XP para o nível $nextLevel, e as métricas da área crescem rápido quando a tendência vira positiva.';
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
      other: '$count marcos concluídos',
      one: '$count marco concluído',
    );
    return '$_temp0, $name. Continue avançando nas missões junto com seus hábitos — faltam $xpLeft XP no nível $level.';
  }

  @override
  String dashboardNarrativeDefault(String name, int level, int xpLeft) {
    return '$name está no nível $level. Faltam $xpLeft XP para o próximo — hoje o foco é execução limpa em todas as áreas. Uma de cada vez.';
  }

  @override
  String get dashboardSnapshotTitle => 'Resumo';

  @override
  String get dashboardSnapshotSubtitle =>
      'Uma visão rápida das áreas em movimento.';

  @override
  String dashboardHabitsCompletedToday(int completed, int total) {
    return '$completed/$total concluídos hoje';
  }

  @override
  String dashboardKcalTracked(int consumed, int target) {
    return '$consumed/$target kcal registradas';
  }

  @override
  String dashboardNetThisMonth(String amount) {
    return '$amount de saldo este mês';
  }

  @override
  String dashboardSnapshotQuests(int quests, int milestones) {
    String _temp0 = intl.Intl.pluralLogic(
      quests,
      locale: localeName,
      other: '$quests missões ativas',
      one: '$quests missão ativa',
    );
    String _temp1 = intl.Intl.pluralLogic(
      milestones,
      locale: localeName,
      other: '$milestones marcos concluídos',
      one: '$milestones marco concluído',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String dashboardNet(String amount) {
    return '$amount de saldo';
  }

  @override
  String dashboardQuestsActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missões ativas',
      one: '$count missão ativa',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskAllHabitsCompleted => 'Todos os hábitos concluídos';

  @override
  String dashboardTaskFinishHabit(String habit) {
    return 'Concluir: $habit';
  }

  @override
  String dashboardTaskDoneToday(int completed, int total) {
    return '$completed/$total feitos hoje';
  }

  @override
  String dashboardTaskHabitsRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count hábitos hoje',
      one: 'Falta $count hábito hoje',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskPlanTomorrow => 'Planejar os hábitos de amanhã';

  @override
  String get dashboardTaskCompleteRemainingHabits =>
      'Concluir os hábitos restantes';

  @override
  String get dashboardTaskCalorieTargetReached => 'Meta de calorias atingida';

  @override
  String dashboardTaskLogMoreKcal(int kcal) {
    return 'Registrar cerca de $kcal kcal a mais';
  }

  @override
  String get dashboardTaskNoFoodYet => 'Nenhum alimento registrado hoje';

  @override
  String dashboardTaskFoodEntriesToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alimentos registrados hoje',
      one: '$count alimento registrado hoje',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskLogFirstActivity =>
      'Registrar a primeira atividade de hoje';

  @override
  String dashboardTaskActivityStreak(int count) {
    return 'Sequência de atividades: $count hoje';
  }

  @override
  String get dashboardTaskMovementSubtitle =>
      'Registrar seus movimentos mantém o XP de saúde crescendo';

  @override
  String get dashboardTaskLogFirstTransaction =>
      'Registrar a primeira transação de hoje';

  @override
  String dashboardTaskTransactionsToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hoje: $count transações registradas',
      one: 'Hoje: $count transação registrada',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskDailyCaptureSubtitle =>
      'Registrar todo dia mantém seu orçamento preciso';

  @override
  String dashboardTaskTransactionSummary(String kind, String label) {
    return '$kind: $label';
  }

  @override
  String get dashboardTaskStayInSurplus => 'Manter o saldo positivo este mês';

  @override
  String dashboardTaskRecoverToBreakEven(String amount) {
    return 'Recuperar $amount para equilibrar as contas';
  }

  @override
  String get dashboardTaskCreateQuest => 'Criar uma missão para hoje';

  @override
  String dashboardTaskAdvanceQuest(String quest) {
    return 'Avançar: $quest';
  }

  @override
  String dashboardTaskActiveQuests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missões ativas',
      one: '$count missão ativa',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskCompleteOpenMilestone => 'Concluir um marco pendente';

  @override
  String get dashboardTaskAllMilestonesComplete => 'Todos os marcos concluídos';

  @override
  String get dashboardTaskAddMilestones => 'Adicionar marcos à sua missão';

  @override
  String dashboardTaskMilestonesCompletedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count marcos concluídos no total',
      one: '$count marco concluído no total',
    );
    return '$_temp0';
  }

  @override
  String dashboardTasksComplete(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed/$total tarefas concluídas',
      one: '$completed/$total tarefa concluída',
    );
    return '$_temp0';
  }

  @override
  String get dashboardOpenLane => 'Abrir área';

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
  String get financeTitle => 'Finanças';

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
  String financeAlertLockedCategory(String category, int level) {
    return 'Gastos em $category pertencem ao Nível $level — podem atrasar as metas deste nível.';
  }

  @override
  String financeLevelCardTitle(int level) {
    return 'Trilha financeira · Nível $level';
  }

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
  String financeCreditStatus(String status) {
    return 'Crédito — $status';
  }

  @override
  String financeDebitStatus(String status) {
    return 'Débito — $status';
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
  String financeSummaryTitle(String month) {
    return '$month · não gasto';
  }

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
  String get financeDeleteTransactionTitle => 'Excluir transação?';

  @override
  String financeDeleteTransactionBody(String label, String amount) {
    return '$label · $amount. O XP que ela gerou também será removido.';
  }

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
  String financeCategoryLockedTooltip(int level) {
    return 'Parte do Nível $level';
  }

  @override
  String financeLockedCategoryTitle(String category, int level) {
    return '$category é uma categoria do Nível $level';
  }

  @override
  String get financeCapReachedTitle => 'Limite mensal atingido';

  @override
  String financeLockedCategoryBody(int level) {
    return 'No Nível $level, a trilha foca no essencial. Pode registrar sem problema — só conta contra as metas deste nível.';
  }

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
  String get financeOnboardingLabel => 'Configuração financeira';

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
  String get habitsTodaysMomentum => 'Ritmo de hoje';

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
  String get habitsCompleteForToday => 'Concluir por hoje';

  @override
  String get habitsCompletedToday => 'Concluído hoje ✓';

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
    return 'Nv$level · $title · $schedule';
  }

  @override
  String habitsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sequência de $count dias',
      one: 'Sequência de $count dia',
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
    );
    return '$_temp0';
  }

  @override
  String habitsStreakRestDay(String streak) {
    return '$streak · dia de descanso';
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
  String get healthDailyTargets => 'Metas diárias';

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
  String healthFoodEntrySummary(int calories, int protein) {
    return '$calories kcal · ${protein}g de proteína';
  }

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
  String get healthFoodFromLibrary => 'Da biblioteca';

  @override
  String get healthFoodManual => 'Manual';

  @override
  String get healthMeal => 'Refeição';

  @override
  String get healthAddToLog => 'Adicionar ao registro';

  @override
  String get healthSearchFoods => 'Buscar alimentos';

  @override
  String get healthRegionAll => 'Todas';

  @override
  String get healthFoodNoMatches =>
      'Nenhum resultado. Mude para Manual para adicionar um item personalizado.';

  @override
  String get healthFoodPickRequired =>
      'Escolha um alimento ou use a entrada Manual';

  @override
  String healthFoodItemSummary(int calories, int protein, String serving) {
    return '$calories kcal · ${protein}g de proteína · $serving';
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
  String get healthRegionGlobal => 'Internacional';

  @override
  String get healthRegionSouthAsian => 'Sul-asiática';

  @override
  String get healthRegionEastAsian => 'Leste-asiática';

  @override
  String get healthRegionMediterranean => 'Mediterrânea';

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
  String get categoryCustom => 'Personalizado';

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
  String get sharedBackToDashboard => 'Voltar ao painel';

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
  String sharedLevelUpBanner(int level) {
    return 'SUBIU DE NÍVEL! Você chegou ao Nível $level.';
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
  String get profileGuest => 'Convidado';

  @override
  String get profileXpByCategory => 'XP por categoria';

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
  String get questsScreenTitle => 'Personalizado';

  @override
  String get questsEmptyHint =>
      'Nenhuma missão personalizada ainda. Crie uma para começar a ganhar XP.';

  @override
  String get questsArchivedHeader => 'Arquivadas';

  @override
  String get questsNewQuestButton => 'Nova missão';

  @override
  String get questsSummaryTitle => 'Monte sua própria cadeia de missões';

  @override
  String get questsSummaryBody =>
      'Crie um objetivo pessoal, divida cada nível em marcos e suba de nível ao concluí-los. Cinco níveis completam uma missão.';

  @override
  String get questsActiveQuestsStat => 'Missões ativas';

  @override
  String get questsCompletedMilestonesStat => 'Marcos concluídos';

  @override
  String questsCardStatusCompleted(int level) {
    return 'Concluída · Nível $level';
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
      other: '$completed/$total marcos',
      one: '$completed/$total marco',
    );
    return 'Nível $level/$maxLevel · $_temp0';
  }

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
  String get questsNoMilestonesHint =>
      'Ainda não há marcos para este nível. Adicione um acima.';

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
  String get questsRestoreQuestButton => 'Restaurar missão';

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
  String get questsOptionalHint => 'Opcional';

  @override
  String get questsSaveChangesButton => 'Salvar alterações';

  @override
  String get questsCreateQuestButton => 'Criar missão';
}
