import '../models/expense_model.dart';

/// Service to detect potential duplicate expenses
class DuplicateDetectionService {
  /// Check if a new expense might be a duplicate
  DuplicateCheckResult checkForDuplicate(Expense newExpense, List<Expense> existingExpenses) {
    // Look for expenses within 24 hours with same amount
    final timeWindow = const Duration(hours: 24);
    final newDate = newExpense.date;
    
    final potentialDuplicates = existingExpenses.where((e) {
      // Skip if same ID (editing same expense)
      if (e.id == newExpense.id) return false;
      
      // Check if within time window
      final timeDiff = newDate.difference(e.date).abs();
      if (timeDiff > timeWindow) return false;
      
      // Check amount match (exact or very close)
      final amountDiff = (e.amount - newExpense.amount).abs();
      if (amountDiff > 1) return false; // Allow ₹1 difference for rounding
      
      return true;
    }).toList();

    if (potentialDuplicates.isEmpty) {
      return DuplicateCheckResult(
        isDuplicate: false,
        confidence: 0,
        message: null,
        potentialMatches: [],
      );
    }

    // Score each potential duplicate
    final matches = potentialDuplicates.map((e) {
      double score = 0;
      
      // Same amount = high score
      if (e.amount == newExpense.amount) score += 40;
      
      // Same category = medium score
      if (e.category.toLowerCase() == newExpense.category.toLowerCase()) score += 20;
      
      // Similar description = high score
      if (_similarDescription(e.description, newExpense.description)) score += 30;
      
      // Same bank = medium score
      if (e.bankName == newExpense.bankName) score += 10;
      
      // Very close time = high score
      final timeDiff = newDate.difference(e.date).abs();
      if (timeDiff.inMinutes < 5) score += 20;
      else if (timeDiff.inMinutes < 30) score += 15;
      else if (timeDiff.inHours < 1) score += 10;
      else if (timeDiff.inHours < 6) score += 5;
      
      // Same transaction ID = definite duplicate
      if (e.transactionId != null && 
          newExpense.transactionId != null &&
          e.transactionId == newExpense.transactionId) {
        score = 100;
      }

      return DuplicateMatch(
        expense: e,
        score: score.clamp(0, 100),
      );
    }).toList();

    // Sort by score descending
    matches.sort((a, b) => b.score.compareTo(a.score));

    final highestScore = matches.first.score;
    
    String? message;
    if (highestScore >= 80) {
      message = 'Very likely duplicate! Same amount on ${_formatDate(matches.first.expense.date)}';
    } else if (highestScore >= 60) {
      message = 'Possible duplicate found with similar details';
    } else if (highestScore >= 40) {
      message = 'Similar expense exists - please verify';
    }

    return DuplicateCheckResult(
      isDuplicate: highestScore >= 60,
      confidence: highestScore,
      message: message,
      potentialMatches: matches.where((m) => m.score >= 40).toList(),
    );
  }

  /// Check if two descriptions are similar
  bool _similarDescription(String a, String b) {
    final aLower = a.toLowerCase().trim();
    final bLower = b.toLowerCase().trim();
    
    // Exact match
    if (aLower == bLower) return true;
    
    // One contains the other
    if (aLower.contains(bLower) || bLower.contains(aLower)) return true;
    
    // Check word overlap
    final aWords = aLower.split(RegExp(r'\s+')).where((w) => w.length > 2).toSet();
    final bWords = bLower.split(RegExp(r'\s+')).where((w) => w.length > 2).toSet();
    
    if (aWords.isEmpty || bWords.isEmpty) return false;
    
    final overlap = aWords.intersection(bWords).length;
    final minWords = aWords.length < bWords.length ? aWords.length : bWords.length;
    
    return overlap >= minWords * 0.5; // 50% word overlap
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 
                    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}';
  }

  /// Check bulk expenses for duplicates (SMS import)
  List<BulkDuplicateResult> checkBulkForDuplicates(
    List<Expense> newExpenses, 
    List<Expense> existingExpenses
  ) {
    final results = <BulkDuplicateResult>[];
    
    for (final expense in newExpenses) {
      final check = checkForDuplicate(expense, existingExpenses);
      results.add(BulkDuplicateResult(
        expense: expense,
        checkResult: check,
      ));
    }
    
    return results;
  }
}

/// Result of duplicate check
class DuplicateCheckResult {
  final bool isDuplicate;
  final double confidence;
  final String? message;
  final List<DuplicateMatch> potentialMatches;

  DuplicateCheckResult({
    required this.isDuplicate,
    required this.confidence,
    this.message,
    required this.potentialMatches,
  });
}

/// A potential duplicate match
class DuplicateMatch {
  final Expense expense;
  final double score;

  DuplicateMatch({
    required this.expense,
    required this.score,
  });
}

/// Bulk duplicate check result
class BulkDuplicateResult {
  final Expense expense;
  final DuplicateCheckResult checkResult;

  BulkDuplicateResult({
    required this.expense,
    required this.checkResult,
  });

  bool get isDuplicate => checkResult.isDuplicate;
}
