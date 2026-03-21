import 'package:flutter/material.dart';
import '../models/expense_model.dart';
import '../services/storage_service.dart';
import '../services/ai_service.dart';
import '../services/sms_service.dart';
import '../services/category_learning_service.dart';
import 'package:uuid/uuid.dart';

// Filter options for transaction type
enum TransactionFilter { all, credits, debits }

class ExpenseProvider extends ChangeNotifier {
  final StorageService _storageService;
  final AIService _aiService;
  final CategoryLearningService _categoryLearning;
  final uuid = Uuid();

  List<Expense> _expenses = [];
  List<Expense> _filteredExpenses = [];
  bool _isLoading = false;
  String? _error;
  
  // Multi-account support
  List<BankAccount> _accounts = [];
  BankAccount? _selectedAccount;
  TransactionFilter _transactionFilter = TransactionFilter.all;
  
  // Date range filter (persisted)
  DateTime? _dateRangeStart;
  DateTime? _dateRangeEnd;

  ExpenseProvider(this._storageService, this._aiService, this._categoryLearning) {
    _loadExpenses();
  }
  
  // Getter for category learning service
  CategoryLearningService get categoryLearning => _categoryLearning;

  // Getters
  List<Expense> get expenses => _filteredExpenses.isEmpty ? _expenses : _filteredExpenses;
  List<Expense> get allExpenses => _expenses;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  // Multi-account getters
  List<BankAccount> get accounts => _accounts;
  BankAccount? get selectedAccount => _selectedAccount;
  TransactionFilter get transactionFilter => _transactionFilter;
  
  // Date range getters
  DateTime? get dateRangeStart => _dateRangeStart;
  DateTime? get dateRangeEnd => _dateRangeEnd;
  bool get hasDateRangeFilter => _dateRangeStart != null && _dateRangeEnd != null;
  
  // Get expenses for currently selected account with filter AND date range
  List<Expense> get accountExpenses {
    List<Expense> result = _expenses;
    
    // Apply date range filter first
    if (_dateRangeStart != null && _dateRangeEnd != null) {
      final start = DateTime(_dateRangeStart!.year, _dateRangeStart!.month, _dateRangeStart!.day);
      final end = DateTime(_dateRangeEnd!.year, _dateRangeEnd!.month, _dateRangeEnd!.day, 23, 59, 59);
      result = result.where((e) => !e.date.isBefore(start) && !e.date.isAfter(end)).toList();
    }
    
    // Apply account filter
    if (_selectedAccount != null) {
      result = result.where((e) => 
        e.bankName == _selectedAccount!.bankName && 
        e.accountNumber == _selectedAccount!.accountNumber
      ).toList();
    }
    
    // Apply transaction type filter
    switch (_transactionFilter) {
      case TransactionFilter.credits:
        result = result.where((e) => e.isCredit).toList();
        break;
      case TransactionFilter.debits:
        result = result.where((e) => e.isDebit).toList();
        break;
      case TransactionFilter.all:
        break;
    }
    
    return result;
  }
  
  // Get account summary (total credits, debits, net) - respects date range filter
  Map<String, dynamic> getAccountSummary([BankAccount? account]) {
    List<Expense> expensesToSum = _expenses;
    
    // Apply date range filter first
    if (_dateRangeStart != null && _dateRangeEnd != null) {
      final start = DateTime(_dateRangeStart!.year, _dateRangeStart!.month, _dateRangeStart!.day);
      final end = DateTime(_dateRangeEnd!.year, _dateRangeEnd!.month, _dateRangeEnd!.day, 23, 59, 59);
      expensesToSum = expensesToSum.where((e) => !e.date.isBefore(start) && !e.date.isAfter(end)).toList();
    }
    
    // Apply account filter
    if (account != null) {
      expensesToSum = expensesToSum.where((e) => 
            e.bankName == account.bankName && 
            e.accountNumber == account.accountNumber
          ).toList();
    }
    
    double totalCredits = 0;
    double totalDebits = 0;
    int creditCount = 0;
    int debitCount = 0;
    
    for (var e in expensesToSum) {
      // Skip inactive expenses from totals
      if (e.isInactive) continue;
      
      if (e.isCredit) {
        totalCredits += e.amount;
        creditCount++;
      } else {
        totalDebits += e.amount;
        debitCount++;
      }
    }
    
    return {
      'totalCredits': totalCredits,
      'totalDebits': totalDebits,
      'netChange': totalCredits - totalDebits,
      'creditCount': creditCount,
      'debitCount': debitCount,
      'totalCount': creditCount + debitCount,
    };
  }
  
  // Set date range filter AND persist it
  Future<void> setDateRange(DateTime? start, DateTime? end) async {
    _dateRangeStart = start;
    _dateRangeEnd = end;
    await _storageService.saveDateRange(start, end);
    notifyListeners();
  }
  
  // Clear date range (show all)
  Future<void> clearDateRange() async {
    _dateRangeStart = null;
    _dateRangeEnd = null;
    await _storageService.saveDateRange(null, null);
    notifyListeners();
  }
  
  // Select account
  void selectAccount(BankAccount? account) {
    _selectedAccount = account;
    notifyListeners();
  }
  
  // Set transaction filter
  void setTransactionFilter(TransactionFilter filter) {
    _transactionFilter = filter;
    notifyListeners();
  }
  
  // Refresh accounts list from expenses
  void _refreshAccounts() {
    final accountSet = <String, BankAccount>{};
    
    print('_refreshAccounts: Processing ${_expenses.length} expenses');
    
    for (var expense in _expenses) {
      final account = expense.bankAccount;
      print('  Expense: bank=${expense.bankName}, account=${expense.accountNumber}');
      // Only include if we have BOTH valid bank name AND valid account number
      // Skip entries with XXXX account (incomplete data)
      if (account.bankName != 'UNKNOWN' && 
          account.accountNumber != 'XXXX' &&
          account.accountNumber.length > 2) {
        accountSet[account.id] = account;
      }
    }
    
    print('_refreshAccounts: Found ${accountSet.length} unique accounts: ${accountSet.keys.join(", ")}');
    
    _accounts = accountSet.values.toList();
    
    // Sort by bank name then account number
    _accounts.sort((a, b) {
      final bankCompare = a.bankName.compareTo(b.bankName);
      if (bankCompare != 0) return bankCompare;
      return a.accountNumber.compareTo(b.accountNumber);
    });
    
    // If selected account no longer exists, reset to null (show all)
    if (_selectedAccount != null && !_accounts.contains(_selectedAccount)) {
      _selectedAccount = null;
    }
  }

  // Load all expenses from storage
  Future<void> _loadExpenses() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Invalidate cache to force fresh read from SharedPreferences
      _storageService.invalidateCache();
      _expenses = _storageService.getAllExpenses();
      _expenses.sort((a, b) => b.date.compareTo(a.date));
      _refreshAccounts();

      // Restore saved date range
      final savedRange = _storageService.getSavedDateRange();
      if (savedRange != null) {
        _dateRangeStart = savedRange['startDate'];
        _dateRangeEnd = savedRange['endDate'];
        print('Restored date range: $_dateRangeStart to $_dateRangeEnd');
      }

      _error = null;
    } catch (e) {
      _error = 'Failed to load expenses: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Add expense with AI analysis
  Future<void> addExpenseWithAI(String description, double amount, String paymentMethod, {String? rawSMS}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Get AI analysis
      final aiAnalysis = await _aiService.analyzeExpense(
        rawSMS ?? description,
        amount,
      );

      // Create expense object
      final expense = Expense(
        id: uuid.v4(),
        description: description,
        amount: amount,
        category: aiAnalysis['category'] ?? 'Other',
        date: DateTime.now(),
        paymentMethod: paymentMethod,
        status: 'Completed',
        source: 'Manual',
        aiAnalysis: aiAnalysis,
        rawMessage: rawSMS ?? '',
        isBillable: aiAnalysis['isBillable'] ?? false,
        transactionType: TransactionType.debit, // Manual entries default to debit
      );

      // Save to storage
      await _storageService.addExpense(expense);
      _expenses.add(expense);
      _expenses.sort((a, b) => b.date.compareTo(a.date));
      _refreshAccounts();

      _error = null;
    } catch (e) {
      _error = 'Failed to add expense: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Add expense directly (for undo restore)
  Future<void> addExpense(Expense expense) async {
    try {
      await _storageService.addExpense(expense);
      _expenses.add(expense);
      _expenses.sort((a, b) => b.date.compareTo(a.date));
      _refreshAccounts();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to add expense: $e';
      notifyListeners();
    }
  }

  // Add expense manually without AI
  Future<void> addExpenseManual({
    required String description,
    required double amount,
    required String category,
    required String paymentMethod,
    TransactionType transactionType = TransactionType.debit,
    String bankName = 'Unknown',
    String accountNumber = 'XXXX',
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final expense = Expense(
        id: uuid.v4(),
        description: description,
        amount: amount,
        category: category,
        date: DateTime.now(),
        paymentMethod: paymentMethod,
        status: 'Completed',
        source: 'Manual',
        transactionType: transactionType,
        bankName: bankName,
        accountNumber: accountNumber,
      );

      await _storageService.addExpense(expense);
      _expenses.add(expense);
      _expenses.sort((a, b) => b.date.compareTo(a.date));
      _refreshAccounts();

      _error = null;
    } catch (e) {
      _error = 'Failed to add expense: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Update expense
  Future<void> updateExpense(Expense expense) async {
    try {
      await _storageService.updateExpense(expense.id, expense);
      final index = _expenses.indexWhere((e) => e.id == expense.id);
      if (index != -1) {
        _expenses[index] = expense;
      }
      _refreshAccounts();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to update expense: $e';
      notifyListeners();
    }
  }

  // Delete expense
  Future<void> deleteExpense(String id) async {
    try {
      await _storageService.deleteExpense(id);
      _expenses.removeWhere((e) => e.id == id);
      _refreshAccounts();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to delete expense: $e';
      notifyListeners();
    }
  }
  
  /// Mark an expense as inactive (excluded from totals)
  Future<void> markExpenseInactive(String id, {String? reason}) async {
    try {
      final index = _expenses.indexWhere((e) => e.id == id);
      if (index != -1) {
        _expenses[index].markInactive(reason: reason);
        await _storageService.updateExpense(id, _expenses[index]);
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to mark expense inactive: $e';
      notifyListeners();
    }
  }
  
  /// Mark an expense as active again
  Future<void> markExpenseActive(String id) async {
    try {
      final index = _expenses.indexWhere((e) => e.id == id);
      if (index != -1) {
        _expenses[index].markActive();
        await _storageService.updateExpense(id, _expenses[index]);
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to mark expense active: $e';
      notifyListeners();
    }
  }
  
  /// Update the category of an expense and learn from the correction
  Future<void> updateExpenseCategory(String id, String newCategory) async {
    try {
      final index = _expenses.indexWhere((e) => e.id == id);
      if (index != -1) {
        final expense = _expenses[index];
        final oldCategory = expense.category;
        
        // Learn from this correction if the category actually changed
        if (oldCategory != newCategory && expense.description.isNotEmpty) {
          await _categoryLearning.learnMapping(expense.description, newCategory);
          print('CategoryLearning: Learned "${expense.description}" → "$newCategory"');
        }
        
        expense.category = newCategory;
        await _storageService.updateExpense(id, expense);
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to update category: $e';
      notifyListeners();
    }
  }
  
  /// Update the note/reason for an expense
  Future<void> updateExpenseNote(String id, String? note, {String? comment}) async {
    try {
      final index = _expenses.indexWhere((e) => e.id == id);
      if (index != -1) {
        _expenses[index].note = note;
        if (comment != null) {
          _expenses[index].comment = comment;
        }
        await _storageService.updateExpense(id, _expenses[index]);
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to update note: $e';
      notifyListeners();
    }
  }

  // Get today's expenses
  List<Expense> getTodayExpenses() {
    return _storageService.getExpensesByDate(DateTime.now());
  }

  // Get daily total
  double getDailyTotal(DateTime date) {
    return _storageService.getDailyTotal(date);
  }

  // Get monthly total
  double getMonthlyTotal(DateTime date) {
    return _storageService.getMonthlyTotal(date);
  }

  // Get monthly breakdown
  Map<String, double> getMonthlySummary(DateTime date) {
    return _storageService.getMonthlySummary(date);
  }

  // Get recent expenses
  List<Expense> getRecentExpenses({int limit = 5}) {
    return _storageService.getRecentExpenses(limit: limit);
  }

  // Search expenses
  void searchExpenses(String query) {
    if (query.isEmpty) {
      _filteredExpenses = [];
    } else {
      _filteredExpenses = _storageService.searchExpenses(query);
    }
    notifyListeners();
  }

  // Filter by date range (deprecated - use setDateRange instead)
  void filterByDateRange(DateTime startDate, DateTime endDate) {
    _filteredExpenses = _storageService.getExpensesByDateRange(startDate, endDate);
    notifyListeners();
  }

  // Filter by category
  void filterByCategory(String category) {
    _filteredExpenses = _storageService.getExpensesByCategory(category);
    notifyListeners();
  }

  // Clear filters
  void clearFilters() {
    _filteredExpenses = [];
    _transactionFilter = TransactionFilter.all;
    notifyListeners();
  }

  // Clear all expenses
  Future<void> clearAllExpenses() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      await _storageService.clearAllExpenses();
      _expenses = [];
      _filteredExpenses = [];
      _accounts = [];
      _selectedAccount = null;
      _transactionFilter = TransactionFilter.all;
      _error = null;
    } catch (e) {
      _error = 'Failed to clear expenses: $e';
    }
    
    _isLoading = false;
    notifyListeners();
  }

  // Generate report with AI
  Future<Map<String, dynamic>> generateReport(String period) async {
    try {
      final expensesData = _expenses.map((e) => e.toJson()).toList();
      return await _aiService.generateReport(expensesData, period);
    } catch (e) {
      _error = 'Failed to generate report: $e';
      notifyListeners();
      return {};
    }
  }

  /// Build a set of dedup keys from existing expenses.
  /// Uses transactionId when available, otherwise falls back to a
  /// composite key of (amount, date-to-minute, rawMessage-hash) so that
  /// SMS without UPI references are still caught as duplicates.
  Set<String> _buildDedupKeys(List<Expense> expenses) {
    final keys = <String>{};
    for (var e in expenses) {
      // Primary key: transactionId
      if (e.transactionId != null && e.transactionId!.isNotEmpty) {
        keys.add('txn:${e.transactionId}');
      }
      // Secondary key: rawMessage content (catches same SMS re-parsed)
      if (e.rawMessage.isNotEmpty) {
        keys.add('raw:${e.rawMessage.hashCode}');
      }
      // Tertiary key: amount + date-to-minute + bank (catches near-exact dupes)
      if (e.source == 'SMS') {
        final dateKey = '${e.date.year}-${e.date.month}-${e.date.day}-${e.date.hour}-${e.date.minute}';
        keys.add('composite:${e.amount}|$dateKey|${e.bankName}');
      }
    }
    return keys;
  }

  /// Check if a new expense is a duplicate against the dedup key set
  bool _isDuplicate(Expense expense, Set<String> dedupKeys) {
    if (expense.transactionId != null && expense.transactionId!.isNotEmpty) {
      if (dedupKeys.contains('txn:${expense.transactionId}')) return true;
    }
    if (expense.rawMessage.isNotEmpty) {
      if (dedupKeys.contains('raw:${expense.rawMessage.hashCode}')) return true;
    }
    if (expense.source == 'SMS') {
      final dateKey = '${expense.date.year}-${expense.date.month}-${expense.date.day}-${expense.date.hour}-${expense.date.minute}';
      if (dedupKeys.contains('composite:${expense.amount}|$dateKey|${expense.bankName}')) return true;
    }
    return false;
  }

  /// Register a new expense into the dedup key set
  void _addToDedupKeys(Expense expense, Set<String> dedupKeys) {
    if (expense.transactionId != null && expense.transactionId!.isNotEmpty) {
      dedupKeys.add('txn:${expense.transactionId}');
    }
    if (expense.rawMessage.isNotEmpty) {
      dedupKeys.add('raw:${expense.rawMessage.hashCode}');
    }
    if (expense.source == 'SMS') {
      final dateKey = '${expense.date.year}-${expense.date.month}-${expense.date.day}-${expense.date.hour}-${expense.date.minute}';
      dedupKeys.add('composite:${expense.amount}|$dateKey|${expense.bankName}');
    }
  }

  // Auto-detect SMS from date range
  Future<void> autoDetectSMSFromDateRange(DateTime startDate, DateTime endDate, SMSService smsService) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Ensure we capture full days - start at 00:00:00 and end at 23:59:59
      final adjustedStartDate = DateTime(startDate.year, startDate.month, startDate.day, 0, 0, 0);
      final adjustedEndDate = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);

      print('autoDetectSMSFromDateRange: Starting fetch from $adjustedStartDate to $adjustedEndDate');

      // Fetch SMS messages
      final smsList = await smsService.fetchSMSFromDateRange(adjustedStartDate, adjustedEndDate);

      print('autoDetectSMSFromDateRange: Fetched ${smsList.length} SMS messages');

      if (smsList.isEmpty) {
        _error = 'No transaction SMS found in this date range';
        print('autoDetectSMSFromDateRange: No SMS found');
        _isLoading = false;
        notifyListeners();
        return;
      }

      int addedCount = 0;
      int skippedCount = 0;

      // Build comprehensive dedup keys from existing expenses
      final dedupKeys = _buildDedupKeys(_expenses);

      print('autoDetectSMSFromDateRange: Existing dedup keys count: ${dedupKeys.length}');

      // Collect new expenses first, then batch-save
      final newExpenses = <Expense>[];

      // Process each SMS with AI
      for (var sms in smsList) {
        final smsBody = sms['body'] as String;
        final sender = sms['address'] as String;
        // Date comes as milliseconds timestamp from platform channel
        final dateValue = sms['date'];
        final DateTime date = dateValue is int
            ? DateTime.fromMillisecondsSinceEpoch(dateValue)
            : (dateValue is DateTime ? dateValue : DateTime.now());

        // Get AI analysis
        final aiAnalysis = await _aiService.analyzeExpense(smsBody, 0); // Amount will be in SMS body

        // Convert SMS to Expense
        final expense = smsService.smsToExpense(smsBody, sender, date, aiAnalysis);

        if (expense.amount > 0) {
          // Check for duplicates using comprehensive dedup
          if (_isDuplicate(expense, dedupKeys)) {
            print('autoDetectSMSFromDateRange: Skipping duplicate: ${expense.description} ₹${expense.amount}');
            skippedCount++;
            continue;
          }

          // Apply learned category if available
          final learnedCategory = _categoryLearning.predictCategory(expense.description);
          if (learnedCategory != null) {
            expense.category = learnedCategory;
            print('autoDetectSMSFromDateRange: Applied learned category "$learnedCategory" for "${expense.description}"');
          }

          // Register in dedup keys to prevent duplicates within this batch
          _addToDedupKeys(expense, dedupKeys);

          newExpenses.add(expense);
          addedCount++;
        }
      }

      // Batch save all new expenses in a single write
      if (newExpenses.isNotEmpty) {
        await _storageService.addExpensesBatch(newExpenses);
        _expenses.addAll(newExpenses);
      }

      print('autoDetectSMSFromDateRange: Added $addedCount, skipped $skippedCount duplicates');

      _expenses.sort((a, b) => b.date.compareTo(a.date));
      _refreshAccounts();

      // Auto-set date range to the imported range for immediate visibility
      _dateRangeStart = startDate;
      _dateRangeEnd = endDate;
      await _storageService.saveDateRange(startDate, endDate);

      _error = '$addedCount new transactions imported${skippedCount > 0 ? ' ($skippedCount duplicates skipped)' : ''}';
    } catch (e) {
      _error = 'Failed to auto-detect SMS: $e';
      print('SMS Error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Quick auto-detect SMS - fetches last 7 days of SMS and adds new transactions
  /// Returns a map with 'added' and 'skipped' counts
  Future<Map<String, int>> autoDetectSMS() async {
    int addedCount = 0;
    int skippedCount = 0;

    try {
      final smsService = SMSService();
      final now = DateTime.now();
      // Get SMS from last 7 days
      final startDate = now.subtract(const Duration(days: 7));

      final adjustedStartDate = DateTime(startDate.year, startDate.month, startDate.day, 0, 0, 0);
      final adjustedEndDate = DateTime(now.year, now.month, now.day, 23, 59, 59);

      print('autoDetectSMS: Fetching from $adjustedStartDate to $adjustedEndDate');

      final smsList = await smsService.fetchSMSFromDateRange(adjustedStartDate, adjustedEndDate);

      if (smsList.isEmpty) {
        print('autoDetectSMS: No SMS found');
        return {'added': 0, 'skipped': 0};
      }

      print('autoDetectSMS: Found ${smsList.length} SMS messages');

      // Build comprehensive dedup keys from existing expenses
      final dedupKeys = _buildDedupKeys(_expenses);

      // Collect new expenses first, then batch-save
      final newExpenses = <Expense>[];

      for (var sms in smsList) {
        final smsBody = sms['body'] as String;
        final sender = sms['address'] as String;
        final dateValue = sms['date'];
        final DateTime date = dateValue is int
            ? DateTime.fromMillisecondsSinceEpoch(dateValue)
            : (dateValue is DateTime ? dateValue : DateTime.now());

        final aiAnalysis = await _aiService.analyzeExpense(smsBody, 0);
        final expense = smsService.smsToExpense(smsBody, sender, date, aiAnalysis);

        if (expense.amount > 0) {
          // Skip duplicates using comprehensive dedup
          if (_isDuplicate(expense, dedupKeys)) {
            skippedCount++;
            continue;
          }

          // Apply learned category if available
          final learnedCategory = _categoryLearning.predictCategory(expense.description);
          if (learnedCategory != null) {
            expense.category = learnedCategory;
          }

          _addToDedupKeys(expense, dedupKeys);
          newExpenses.add(expense);
          addedCount++;
        }
      }

      // Batch save all new expenses in a single write
      if (newExpenses.isNotEmpty) {
        await _storageService.addExpensesBatch(newExpenses);
        _expenses.addAll(newExpenses);
        _expenses.sort((a, b) => b.date.compareTo(a.date));
        _refreshAccounts();
        notifyListeners();
      }

      print('autoDetectSMS: Added $addedCount, skipped $skippedCount');

    } catch (e) {
      print('autoDetectSMS error: $e');
    }

    return {'added': addedCount, 'skipped': skippedCount};
  }
  
  /// Get spending insights for AI analytics
  Map<String, dynamic> getSpendingInsights() {
    final now = DateTime.now();
    final thisMonth = _expenses.where((e) => 
      e.date.year == now.year && e.date.month == now.month && e.isDebit && !e.isInactive
    ).toList();
    
    final lastMonth = _expenses.where((e) {
      final lastMonthDate = DateTime(now.year, now.month - 1, 1);
      return e.date.year == lastMonthDate.year && 
             e.date.month == lastMonthDate.month && 
             e.isDebit && !e.isInactive;
    }).toList();
    
    // Calculate totals
    final thisMonthTotal = thisMonth.fold<double>(0, (sum, e) => sum + e.amount);
    final lastMonthTotal = lastMonth.fold<double>(0, (sum, e) => sum + e.amount);
    
    // Category breakdown
    final categorySpending = <String, double>{};
    for (var e in thisMonth) {
      categorySpending[e.category] = (categorySpending[e.category] ?? 0) + e.amount;
    }
    
    // Sort categories by amount
    final sortedCategories = categorySpending.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    // Find top spending category
    final topCategory = sortedCategories.isNotEmpty ? sortedCategories.first : null;
    
    // Daily average
    final daysInMonth = now.day;
    final dailyAverage = daysInMonth > 0 ? thisMonthTotal / daysInMonth : 0.0;
    
    // Spending trend
    final trend = lastMonthTotal > 0 
        ? ((thisMonthTotal - lastMonthTotal) / lastMonthTotal * 100)
        : 0.0;
    
    // Find unusual transactions (outliers)
    final amounts = thisMonth.map((e) => e.amount).toList();
    double avgAmount = 0;
    if (amounts.isNotEmpty) {
      avgAmount = amounts.reduce((a, b) => a + b) / amounts.length;
    }
    final unusualTransactions = thisMonth.where((e) => e.amount > avgAmount * 2).toList();
    
    return {
      'thisMonthTotal': thisMonthTotal,
      'lastMonthTotal': lastMonthTotal,
      'trend': trend,
      'dailyAverage': dailyAverage,
      'topCategory': topCategory?.key,
      'topCategoryAmount': topCategory?.value ?? 0,
      'categoryBreakdown': sortedCategories.map((e) => {'category': e.key, 'amount': e.value}).toList(),
      'unusualTransactions': unusualTransactions,
      'transactionCount': thisMonth.length,
    };
  }
}
