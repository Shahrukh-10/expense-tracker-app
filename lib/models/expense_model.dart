// Local storage model with multi-account support
enum TransactionType { credit, debit }

class BankAccount {
  final String bankName;
  final String accountNumber;
  
  BankAccount({required String bankName, required String accountNumber})
      : bankName = bankName.trim().toUpperCase(),
        accountNumber = accountNumber.trim().toUpperCase();
  
  // Unique identifier for grouping
  String get id => '${bankName}_$accountNumber';
  
  // Display name (e.g., "ICICI XX891")
  String get displayName => '$bankName $accountNumber';
  
  Map<String, dynamic> toJson() => {
    'bankName': bankName,
    'accountNumber': accountNumber,
  };
  
  factory BankAccount.fromJson(Map<String, dynamic> json) => BankAccount(
    bankName: (json['bankName'] as String? ?? 'Unknown').trim().toUpperCase(),
    accountNumber: (json['accountNumber'] as String? ?? 'XXXX').trim().toUpperCase(),
  );
  
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BankAccount &&
          runtimeType == other.runtimeType &&
          bankName == other.bankName &&
          accountNumber == other.accountNumber;
  
  @override
  int get hashCode => bankName.hashCode ^ accountNumber.hashCode;
}

class Expense {
  String id;
  String description;
  double amount;
  String category;
  DateTime date;
  String paymentMethod; // UPI, Card, Cash, etc.
  String status; // Completed, Pending, Reversed
  String source; // SMS, Manual, Auto-detected
  Map<String, dynamic> aiAnalysis; // AI categorization, insights, etc.
  String rawMessage; // Original SMS/message text
  bool isBillable; // AI-suggested billable expense
  String? transactionId;
  String? senderName;
  
  // Multi-account support
  String bankName; // ICICI, HDFC, SBI, etc.
  String accountNumber; // XX891, XX1234, etc.
  TransactionType transactionType; // credit or debit
  
  // Inactive/Excluded support
  bool isInactive; // If true, excluded from totals
  String? inactiveReason; // Optional reason for marking inactive
  
  // User notes and comments
  String? note; // User's note about the expense (e.g., "Birthday gift for mom")
  String? comment; // Additional comment or reason
  
  // Tags for organization
  List<String> tags; // Custom tags (e.g., "reimbursable", "shared", "personal")
  
  // Receipt image
  String? receiptPath; // Path to receipt image
  
  // Pinned/favorite
  bool isPinned; // If true, shown at top of lists
  
  // Incognito mode
  bool isIncognito; // If true, hidden from main list (privacy)

  Expense({
    required this.id,
    required this.description,
    required this.amount,
    required this.category,
    required this.date,
    required this.paymentMethod,
    this.status = 'Completed',
    this.source = 'Manual',
    this.aiAnalysis = const {},
    this.rawMessage = '',
    this.isBillable = false,
    this.transactionId,
    this.senderName,
    String bankName = 'Unknown',
    String accountNumber = 'XXXX',
    this.transactionType = TransactionType.debit,
    this.isInactive = false,
    this.inactiveReason,
    this.note,
    this.comment,
    this.tags = const [],
    this.receiptPath,
    this.isPinned = false,
    this.isIncognito = false,
  }) : bankName = bankName.trim().toUpperCase(),
       accountNumber = accountNumber.trim().toUpperCase();

  // Get bank account
  BankAccount get bankAccount => BankAccount(
    bankName: bankName,
    accountNumber: accountNumber,
  );
  
  // Is this a credit?
  bool get isCredit => transactionType == TransactionType.credit;
  
  // Is this a debit?
  bool get isDebit => transactionType == TransactionType.debit;

  // Convert to JSON for API calls
  Map<String, dynamic> toJson() => {
    'id': id,
    'description': description,
    'amount': amount,
    'category': category,
    'date': date.toIso8601String(),
    'paymentMethod': paymentMethod,
    'status': status,
    'source': source,
    'aiAnalysis': aiAnalysis,
    'rawMessage': rawMessage,
    'isBillable': isBillable,
    'transactionId': transactionId,
    'senderName': senderName,
    'bankName': bankName,
    'accountNumber': accountNumber,
    'transactionType': transactionType == TransactionType.credit ? 'credit' : 'debit',
    'isInactive': isInactive,
    'inactiveReason': inactiveReason,
    'note': note,
    'comment': comment,
    'tags': tags,
    'receiptPath': receiptPath,
    'isPinned': isPinned,
    'isIncognito': isIncognito,
  };

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
    id: json['id'] as String,
    description: json['description'] as String,
    amount: (json['amount'] as num).toDouble(),
    category: json['category'] as String,
    date: DateTime.parse(json['date'] as String),
    paymentMethod: json['paymentMethod'] as String,
    status: json['status'] as String? ?? 'Completed',
    source: json['source'] as String? ?? 'Manual',
    aiAnalysis: json['aiAnalysis'] as Map<String, dynamic>? ?? {},
    rawMessage: json['rawMessage'] as String? ?? '',
    isBillable: json['isBillable'] as bool? ?? false,
    transactionId: json['transactionId'] as String?,
    senderName: json['senderName'] as String?,
    bankName: json['bankName'] as String? ?? 'Unknown',
    accountNumber: json['accountNumber'] as String? ?? 'XXXX',
    transactionType: json['transactionType'] == 'credit' 
        ? TransactionType.credit 
        : TransactionType.debit,
    isInactive: json['isInactive'] as bool? ?? false,
    inactiveReason: json['inactiveReason'] as String?,
    note: json['note'] as String?,
    comment: json['comment'] as String?,
    tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
    receiptPath: json['receiptPath'] as String?,
    isPinned: json['isPinned'] as bool? ?? false,
    isIncognito: json['isIncognito'] as bool? ?? false,
  );
  
  /// Mark this expense as inactive with optional reason
  void markInactive({String? reason}) {
    isInactive = true;
    inactiveReason = reason;
  }
  
  /// Mark this expense as active again
  void markActive() {
    isInactive = false;
    inactiveReason = null;
  }
}
