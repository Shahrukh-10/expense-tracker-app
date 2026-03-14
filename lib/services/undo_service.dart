import 'dart:async';
import '../models/expense_model.dart';
import '../models/spending_streak.dart';

/// Service to handle undo delete functionality
class UndoService {
  DeletedExpense? _lastDeleted;
  Timer? _undoTimer;
  Function()? _onUndoExpired;

  /// Store deleted expense for potential undo
  void storeDeletedExpense(Expense expense, {Function()? onExpired}) {
    _undoTimer?.cancel();
    
    _lastDeleted = DeletedExpense(
      expenseJson: expense.toJson(),
      deletedAt: DateTime.now(),
    );
    _onUndoExpired = onExpired;

    // Auto-clear after 30 seconds
    _undoTimer = Timer(const Duration(seconds: 30), () {
      _lastDeleted = null;
      _onUndoExpired?.call();
      _onUndoExpired = null;
    });
  }

  /// Check if undo is available
  bool get canUndo => _lastDeleted?.canUndo ?? false;

  /// Get seconds remaining for undo
  int get secondsRemaining => _lastDeleted?.secondsRemaining ?? 0;

  /// Get the deleted expense for restoration
  Expense? getDeletedExpense() {
    if (_lastDeleted == null || !_lastDeleted!.canUndo) return null;
    return Expense.fromJson(_lastDeleted!.expenseJson);
  }

  /// Restore the deleted expense
  Expense? restoreExpense() {
    if (_lastDeleted == null || !_lastDeleted!.canUndo) return null;
    
    final expense = Expense.fromJson(_lastDeleted!.expenseJson);
    clearUndo();
    return expense;
  }

  /// Clear undo state
  void clearUndo() {
    _undoTimer?.cancel();
    _lastDeleted = null;
    _onUndoExpired = null;
  }

  /// Dispose
  void dispose() {
    _undoTimer?.cancel();
  }
}
