import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense_model.dart';

/// Service to manage quick amount buttons and templates
class QuickAmountsService {
  static const String _quickAmountsKey = 'quick_amounts';
  static const String _templatesKey = 'expense_templates';
  static const String _recentMerchantsKey = 'recent_merchants';
  late SharedPreferences _prefs;

  // Default quick amounts
  static const List<double> defaultQuickAmounts = [50, 100, 200, 500, 1000, 2000];

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ==================== QUICK AMOUNTS ====================

  /// Get quick amounts (customizable)
  List<double> getQuickAmounts() {
    final data = _prefs.getString(_quickAmountsKey);
    if (data == null) return defaultQuickAmounts;
    
    try {
      final list = jsonDecode(data) as List;
      return list.map((e) => (e as num).toDouble()).toList();
    } catch (e) {
      return defaultQuickAmounts;
    }
  }

  /// Save custom quick amounts
  Future<void> setQuickAmounts(List<double> amounts) async {
    await _prefs.setString(_quickAmountsKey, jsonEncode(amounts));
  }

  /// Add a quick amount
  Future<void> addQuickAmount(double amount) async {
    final current = getQuickAmounts();
    if (!current.contains(amount)) {
      current.add(amount);
      current.sort();
      await setQuickAmounts(current);
    }
  }

  /// Remove a quick amount
  Future<void> removeQuickAmount(double amount) async {
    final current = getQuickAmounts();
    current.remove(amount);
    await setQuickAmounts(current);
  }

  // ==================== EXPENSE TEMPLATES ====================

  /// Get saved expense templates
  List<ExpenseTemplate> getTemplates() {
    final data = _prefs.getString(_templatesKey);
    if (data == null) return [];
    
    try {
      final list = jsonDecode(data) as List;
      return list.map((e) => ExpenseTemplate.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Save a new template
  Future<void> saveTemplate(ExpenseTemplate template) async {
    final templates = getTemplates();
    
    // Check if template with same name exists
    final existingIndex = templates.indexWhere((t) => t.name == template.name);
    if (existingIndex >= 0) {
      templates[existingIndex] = template;
    } else {
      templates.add(template);
    }
    
    await _prefs.setString(_templatesKey, jsonEncode(
      templates.map((t) => t.toJson()).toList()
    ));
  }

  /// Delete a template
  Future<void> deleteTemplate(String name) async {
    final templates = getTemplates();
    templates.removeWhere((t) => t.name == name);
    await _prefs.setString(_templatesKey, jsonEncode(
      templates.map((t) => t.toJson()).toList()
    ));
  }

  /// Create expense from template
  Expense createFromTemplate(ExpenseTemplate template) {
    return Expense(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      description: template.description,
      amount: template.amount ?? 0,
      category: template.category,
      date: DateTime.now(),
      paymentMethod: template.paymentMethod,
      source: 'Template',
    );
  }

  // ==================== RECENT MERCHANTS ====================

  /// Get recent merchants (for auto-suggest)
  List<String> getRecentMerchants() {
    final data = _prefs.getString(_recentMerchantsKey);
    if (data == null) return [];
    
    try {
      final list = jsonDecode(data) as List;
      return list.cast<String>();
    } catch (e) {
      return [];
    }
  }

  /// Add a merchant to recent list
  Future<void> addRecentMerchant(String merchant) async {
    if (merchant.trim().isEmpty) return;
    
    final merchants = getRecentMerchants();
    
    // Remove if exists, add to front
    merchants.remove(merchant);
    merchants.insert(0, merchant);
    
    // Keep only last 20
    final trimmed = merchants.take(20).toList();
    
    await _prefs.setString(_recentMerchantsKey, jsonEncode(trimmed));
  }

  /// Search merchants
  List<String> searchMerchants(String query) {
    if (query.length < 2) return [];
    
    final merchants = getRecentMerchants();
    final lowerQuery = query.toLowerCase();
    
    return merchants
        .where((m) => m.toLowerCase().contains(lowerQuery))
        .take(5)
        .toList();
  }

  /// Get suggested merchants based on category
  List<String> getSuggestedMerchants(String category, List<Expense> expenses) {
    // Get merchants used for this category
    final categoryMerchants = expenses
        .where((e) => e.category.toLowerCase() == category.toLowerCase())
        .map((e) => e.description)
        .toSet()
        .take(10)
        .toList();
    
    return categoryMerchants;
  }
}

/// Expense template model
class ExpenseTemplate {
  final String name;
  final String description;
  final double? amount;
  final String category;
  final String paymentMethod;
  final String? icon;
  final int usageCount;

  ExpenseTemplate({
    required this.name,
    required this.description,
    this.amount,
    required this.category,
    this.paymentMethod = 'UPI',
    this.icon,
    this.usageCount = 0,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'amount': amount,
    'category': category,
    'paymentMethod': paymentMethod,
    'icon': icon,
    'usageCount': usageCount,
  };

  factory ExpenseTemplate.fromJson(Map<String, dynamic> json) => ExpenseTemplate(
    name: json['name'] as String,
    description: json['description'] as String,
    amount: (json['amount'] as num?)?.toDouble(),
    category: json['category'] as String,
    paymentMethod: json['paymentMethod'] as String? ?? 'UPI',
    icon: json['icon'] as String?,
    usageCount: json['usageCount'] as int? ?? 0,
  );

  ExpenseTemplate copyWith({
    String? name,
    String? description,
    double? amount,
    String? category,
    String? paymentMethod,
    String? icon,
    int? usageCount,
  }) => ExpenseTemplate(
    name: name ?? this.name,
    description: description ?? this.description,
    amount: amount ?? this.amount,
    category: category ?? this.category,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    icon: icon ?? this.icon,
    usageCount: usageCount ?? this.usageCount,
  );
}

/// Pre-defined template suggestions
class TemplateSuggestions {
  static List<ExpenseTemplate> get defaults => [
    ExpenseTemplate(
      name: '☕ Morning Coffee',
      description: 'Coffee',
      amount: 150,
      category: 'Food',
      paymentMethod: 'UPI',
    ),
    ExpenseTemplate(
      name: '🚗 Auto/Cab',
      description: 'Auto ride',
      amount: 100,
      category: 'Transport',
      paymentMethod: 'UPI',
    ),
    ExpenseTemplate(
      name: '🍽️ Lunch',
      description: 'Lunch',
      amount: 200,
      category: 'Food',
      paymentMethod: 'UPI',
    ),
    ExpenseTemplate(
      name: '⛽ Petrol',
      description: 'Petrol',
      amount: 500,
      category: 'Transport',
      paymentMethod: 'Card',
    ),
    ExpenseTemplate(
      name: '🛒 Groceries',
      description: 'Groceries',
      category: 'Groceries',
      paymentMethod: 'UPI',
    ),
    ExpenseTemplate(
      name: '💊 Medicine',
      description: 'Medicine',
      category: 'Medical',
      paymentMethod: 'UPI',
    ),
  ];
}
