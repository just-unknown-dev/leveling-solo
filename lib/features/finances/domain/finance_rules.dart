/// Rule definitions for finance level progression.
class FinanceRule {
  const FinanceRule({
    required this.id,
    required this.level,
    required this.name,
    required this.condition,
    required this.action,
    required this.appliesToCategories,
    required this.enforcement,
  });

  final String id;
  final int level;
  final String name;
  final RuleCondition condition;
  final RuleAction action;
  final List<String> appliesToCategories;
  final String enforcement;

  factory FinanceRule.fromJson(Map<String, dynamic> json) {
    return FinanceRule(
      id: json['id'] as String,
      level: json['level'] as int,
      name: json['name'] as String,
      condition: RuleCondition.fromJson(
        json['condition'] as Map<String, dynamic>,
      ),
      action: RuleAction.fromJson(json['action'] as Map<String, dynamic>),
      appliesToCategories: List<String>.from(
        (json['applies_to_categories'] as List<dynamic>?)?.cast<String>() ?? [],
      ),
      enforcement: json['enforcement'] as String? ?? 'warn_only',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'level': level,
    'name': name,
    'condition': condition.toJson(),
    'action': action.toJson(),
    'applies_to_categories': appliesToCategories,
    'enforcement': enforcement,
  };
}

class RuleCondition {
  const RuleCondition({required this.type, required this.params});

  final String type;
  final Map<String, dynamic> params;

  factory RuleCondition.fromJson(Map<String, dynamic> json) {
    return RuleCondition(
      type: json['type'] as String,
      params: Map<String, dynamic>.from(json..remove('type')),
    );
  }

  Map<String, dynamic> toJson() => {'type': type, ...params};

  /// Check if the condition applies based on the condition type and parameters.
  bool evaluate(FinanceRuleContext context) {
    return switch (type) {
      'spending_velocity' => _evaluateSpendingVelocity(context),
      'income_ratio' => _evaluateIncomeRatio(context),
      'category_locked' => _evaluateCategoryLocked(context),
      'category_unlocked' => _evaluateCategoryUnlocked(context),
      'rolling_budget' => _evaluateRollingBudget(context),
      'transaction_pattern' => _evaluateTransactionPattern(context),
      'debt_avalanche' => _evaluateDebtAvalanche(context),
      'automation_check' => _evaluateAutomationCheck(context),
      'category_spending' => _evaluateCategorySpending(context),
      'investment_check' => _evaluateInvestmentCheck(context),
      'passive_income_check' => _evaluatePassiveIncomeCheck(context),
      'approaching_cap' => _evaluateApproachingCap(context),
      'recurring_transaction' => _evaluateRecurringTransaction(context),
      'emergency_fund_check' => _evaluateEmergencyFundCheck(context),
      'transaction_frequency' => _evaluateTransactionFrequency(context),
      'credit_check' => _evaluateCreditCheck(context),
      'employer_benefit_check' => _evaluateEmployerBenefitCheck(context),
      'level_reached' => _evaluateLevelReached(context),
      _ => false,
    };
  }

  bool _evaluateSpendingVelocity(FinanceRuleContext context) {
    // Stub for now; actual implementation depends on transaction history
    return false;
  }

  bool _evaluateIncomeRatio(FinanceRuleContext context) {
    final threshold = params['threshold'] as double?;
    if (threshold == null || context.monthlyIncome == null) return false;
    return context.monthlyExpense / context.monthlyIncome! >= threshold;
  }

  bool _evaluateCategoryLocked(FinanceRuleContext context) {
    final category = params['category'] as String?;
    if (category == null) return false;
    return !context.isUnlockedCategory(category);
  }

  bool _evaluateCategoryUnlocked(FinanceRuleContext context) {
    final category = params['category'] as String?;
    if (category == null) return false;
    return context.isUnlockedCategory(category);
  }

  bool _evaluateRollingBudget(FinanceRuleContext context) {
    // Stub implementation
    return false;
  }

  bool _evaluateTransactionPattern(FinanceRuleContext context) {
    // Stub implementation
    return false;
  }

  bool _evaluateDebtAvalanche(FinanceRuleContext context) {
    // Stub implementation
    return false;
  }

  bool _evaluateAutomationCheck(FinanceRuleContext context) {
    final automatedPayments = params['automated_payments'] as bool?;
    return automatedPayments == false;
  }

  bool _evaluateCategorySpending(FinanceRuleContext context) {
    final category = params['category'] as String?;
    final thresholdPercent = params['threshold_percent'] as int?;
    if (category == null || thresholdPercent == null) return false;
    // Stub implementation
    return false;
  }

  bool _evaluateInvestmentCheck(FinanceRuleContext context) {
    final monthlyInvestmentBelowTarget =
        params['monthly_investment_below_target'] as bool?;
    return monthlyInvestmentBelowTarget == true;
  }

  bool _evaluatePassiveIncomeCheck(FinanceRuleContext context) {
    final passiveIncomeCoverExpenses =
        params['passive_income_covers_expenses'] as bool?;
    return passiveIncomeCoverExpenses == false;
  }

  bool _evaluateApproachingCap(FinanceRuleContext context) {
    final category = params['category'] as String?;
    final thresholdPercent = params['threshold_percent'] as int?;
    if (category == null || thresholdPercent == null) return false;
    // Stub implementation
    return false;
  }

  bool _evaluateRecurringTransaction(FinanceRuleContext context) {
    final daysSinceAudit = params['days_since_audit'] as int?;
    if (daysSinceAudit == null) return false;
    // Stub implementation
    return true; // Always show subscription audit reminder
  }

  bool _evaluateEmergencyFundCheck(FinanceRuleContext context) {
    final targetMonths = params['target_months'] as int?;
    final funded = params['funded'] as bool?;
    return funded == false && targetMonths != null;
  }

  bool _evaluateTransactionFrequency(FinanceRuleContext context) {
    final thresholdCount = params['threshold_count'] as int?;
    return thresholdCount != null;
  }

  bool _evaluateCreditCheck(FinanceRuleContext context) {
    final creditCardsNotAutoPaid =
        params['credit_cards_not_auto_paid'] as bool?;
    return creditCardsNotAutoPaid == true;
  }

  bool _evaluateEmployerBenefitCheck(FinanceRuleContext context) {
    final retirementMatchUtilized =
        params['retirement_match_utilized'] as bool?;
    return retirementMatchUtilized == false;
  }

  bool _evaluateLevelReached(FinanceRuleContext context) {
    final requiredLevel = params['level'] as int?;
    if (requiredLevel == null) return false;
    return context.level >= requiredLevel;
  }
}

class RuleAction {
  const RuleAction({
    required this.type,
    required this.severity,
    required this.message,
  });

  final String type;
  final String severity;
  final String message;

  factory RuleAction.fromJson(Map<String, dynamic> json) {
    return RuleAction(
      type: json['type'] as String,
      severity: json['severity'] as String? ?? 'info',
      message: json['message'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type,
    'severity': severity,
    'message': message,
  };
}

/// Context passed to rule evaluation containing current finance state.
class FinanceRuleContext {
  const FinanceRuleContext({
    required this.level,
    required this.monthlyIncome,
    required this.monthlyExpense,
    required this.monthlyBudget,
    required this.categorySpending,
    required this.unlockedCategories,
    required this.bankBalance,
    required this.recentTransactions,
  });

  final int level;
  final double? monthlyIncome;
  final double monthlyExpense;
  final double monthlyBudget;
  final Map<String, double> categorySpending;
  final List<String> unlockedCategories;
  final double bankBalance;
  final List<({String category, double amount, DateTime date})>
  recentTransactions;

  bool isUnlockedCategory(String category) =>
      unlockedCategories.contains(category);
}

/// Applies rules based on current finance level and state, yielding rule violations/alerts.
class FinanceRuleEngine {
  final List<FinanceRule> rules;

  FinanceRuleEngine({required this.rules});

  factory FinanceRuleEngine.fromJson(Map<String, dynamic> json) {
    final rulesList =
        (json['rules'] as List<dynamic>?)
            ?.map((r) => FinanceRule.fromJson(r as Map<String, dynamic>))
            .toList() ??
        [];
    return FinanceRuleEngine(rules: rulesList);
  }

  /// Evaluate all rules for the current level and return triggered rules.
  List<RuleViolation> evaluateLevel(int level, FinanceRuleContext context) {
    final violations = <RuleViolation>[];
    for (final rule in rules) {
      if (rule.level != level) continue;
      if (rule.condition.evaluate(context)) {
        violations.add(
          RuleViolation(
            rule: rule,
            triggered: true,
            message: rule.action.message,
          ),
        );
      }
    }
    return violations;
  }

  /// Evaluate all rules regardless of level (useful for cross-level checks).
  List<RuleViolation> evaluateAll(FinanceRuleContext context) {
    final violations = <RuleViolation>[];
    for (final rule in rules) {
      if (rule.condition.evaluate(context)) {
        violations.add(
          RuleViolation(
            rule: rule,
            triggered: true,
            message: rule.action.message,
          ),
        );
      }
    }
    return violations;
  }
}

/// A rule violation or alert triggered by the engine.
class RuleViolation {
  const RuleViolation({
    required this.rule,
    required this.triggered,
    required this.message,
  });

  final FinanceRule rule;
  final bool triggered;
  final String message;

  String get title => rule.name;
  String get severity => rule.action.severity;
  String get enforcement => rule.enforcement;

  bool get isBlocking => enforcement == 'hard_block';
  bool get isWarning =>
      enforcement == 'soft_warning' || enforcement == 'soft_block';
  bool get isCritical => severity == 'critical';
}
