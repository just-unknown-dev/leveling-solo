import 'package:flutter/services.dart';
import 'dart:convert';

import '../domain/finance_rules.dart';

/// Service for loading and managing finance rules from JSON config.
class FinanceRulesService {
  FinanceRulesService() : _isLoaded = false;

  late FinanceRuleEngine _engine;
  bool _isLoaded;

  bool get isLoaded => _isLoaded;

  /// Load rules from assets/data/finances/finance_rules.json
  Future<void> load() async {
    try {
      final jsonString = await rootBundle.loadString(
        'assets/data/finances/finance_rules.json',
      );
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      _engine = FinanceRuleEngine.fromJson(json);
      _isLoaded = true;
    } catch (e) {
      // Graceful fallback: empty rule set
      _engine = FinanceRuleEngine(rules: []);
      _isLoaded = true;
    }
  }

  /// Evaluate rules for the current level and context.
  List<RuleViolation> checkLevel(int level, FinanceRuleContext context) {
    if (!isLoaded) return [];
    return _engine.evaluateLevel(level, context);
  }

  /// Evaluate all rules regardless of level.
  List<RuleViolation> checkAll(FinanceRuleContext context) {
    if (!isLoaded) return [];
    return _engine.evaluateAll(context);
  }

  /// Filter violations by enforcement type.
  List<RuleViolation> filterByEnforcement(
    List<RuleViolation> violations,
    String enforcement,
  ) {
    return violations.where((v) => v.enforcement == enforcement).toList();
  }

  /// Filter violations by severity.
  List<RuleViolation> filterBySeverity(
    List<RuleViolation> violations,
    String severity,
  ) {
    return violations.where((v) => v.severity == severity).toList();
  }

  /// Get rules for a specific finance level.
  List<FinanceRule> getRulesForLevel(int level) {
    return _engine.rules.where((r) => r.level == level).toList();
  }

  /// Get a rule by ID.
  FinanceRule? getRuleById(String id) {
    try {
      return _engine.rules.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }
}
