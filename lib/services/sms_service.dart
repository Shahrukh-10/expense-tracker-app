import 'package:flutter/services.dart';
import '../models/expense_model.dart';
import 'package:uuid/uuid.dart';

/// Comprehensive SMS parsing service for Indian banks
/// Supports: HDFC, ICICI, SBI, Axis, Kotak, PNB, BOB, Yes Bank, IndusInd, IDFC First
class SMSService {
  final uuid = Uuid();
  static const platform = MethodChannel('com.expense_tracker_ai/sms');

  // ============================================================
  // BANK DETECTION
  // ============================================================
  
  /// Bank sender ID patterns (from SMS sender address)
  static final Map<String, String> _bankSenderPatterns = {
    // Major Banks
    'hdfc': 'HDFC',
    'icici': 'ICICI', 
    'sbi': 'SBI',
    'axis': 'Axis',
    'kotak': 'Kotak',
    'pnb': 'PNB',
    'bob': 'BOB',
    'baroda': 'BOB',
    'canara': 'Canara',
    'union': 'Union',
    'idbi': 'IDBI',
    'indus': 'IndusInd',
    'yes': 'Yes Bank',
    'rbl': 'RBL',
    'federal': 'Federal',
    'bandhan': 'Bandhan',
    'idfc': 'IDFC First',
    // International Banks
    'citi': 'Citi',
    'stan': 'Standard Chartered',
    'hsbc': 'HSBC',
    'dbs': 'DBS',
    // Payment Banks
    'paytm': 'Paytm Payments Bank',
    'airtel': 'Airtel Payments Bank',
    'fino': 'Fino Payments Bank',
  };

  // ============================================================
  // BANK-SPECIFIC SMS PATTERNS
  // ============================================================
  
  /// Bank-specific parsing configurations
  /// Each bank has unique SMS formats - these patterns are based on real-world examples
  static final Map<String, BankParsingConfig> _bankConfigs = {
    'HDFC': BankParsingConfig(
      // HDFC Debit (multiline): "Sent Rs.160.00\nFrom HDFC Bank A/C *0347\nTo ANAS ANWAR\nOn 13/03/26"
      // HDFC Debit: "Rs 2,500.00 debited from HDFC Bank a/c **0347 on 13-03-26. Avl bal: Rs 50,000.00"
      // HDFC Credit: "Rs 5000.00 credited to HDFC Bank A/c *0347 from VPA user@bank on 13/03/26"
      debitPatterns: [
        // Multiline format: "Sent Rs.160.00\nFrom HDFC Bank A/C *0347\nTo ANAS ANWAR\nOn 13/03/26"
        RegExp(r'Sent\s+Rs\.?\s*([\d,]+\.?\d*)[\s\S]*?To\s+(.+?)[\s\n]+On\s+(\d{1,2}/\d{1,2}/\d{2,4})', caseSensitive: false),
        // Single line format
        RegExp(r'Sent\s+Rs\.?\s*([\d,]+\.?\d*)\s+To\s+(.+?)\s+On\s+(\d{1,2}/\d{1,2}/\d{2,4})', caseSensitive: false),
        // Simple "Sent Rs.X" at start of message
        RegExp(r'^Sent\s+Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false, multiLine: true),
        RegExp(r'Rs\.?\s*([\d,]+\.?\d*)\s+debited\s+from.*?a/c\s*\*+(\d+)', caseSensitive: false),
        RegExp(r'withdrawn.*?Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
        RegExp(r'purchase.*?Rs\.?\s*([\d,]+\.?\d*)\s+at\s+(.+?)(?:\s+on|\.|$)', caseSensitive: false),
        RegExp(r'paid\s+Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
      ],
      creditPatterns: [
        RegExp(r'Rs\.?\s*([\d,]+\.?\d*)\s+credited\s+to.*?a/c\s*\*+(\d+)', caseSensitive: false),
        RegExp(r'received\s+Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
        RegExp(r'credited.*?Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
        RegExp(r'Rs\.?\s*([\d,]+\.?\d*)\s+deposited', caseSensitive: false),
      ],
      accountPattern: RegExp(r'A/c\s*\*+(\d+)|a/c\s*\*+(\d+)|A/c\s*XX(\d+)|ending\s+(\d{4})', caseSensitive: false),
      datePatterns: [
        RegExp(r'On\s+(\d{1,2}/\d{1,2}/\d{2,4})', caseSensitive: false),
        RegExp(r'on\s+(\d{1,2}-\d{1,2}-\d{2,4})', caseSensitive: false),
        RegExp(r'dated\s+(\d{1,2}[-/][A-Za-z]{3}[-/]\d{2,4})', caseSensitive: false),
      ],
      balancePattern: RegExp(r'(?:Avl\s+bal|bal|balance)[:\s]*Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
    ),
    
    'ICICI': BankParsingConfig(
      // ICICI Debit: "Your A/c XX891 is debited for Rs.1000 on 13-Mar-26. VPA: merchant@icici"
      // ICICI Debit: "ICICI Bank Acct XX891 debited Rs 500.00 on 13-03-26; to IRANI DUM TEA"
      // ICICI Credit: "Dear Customer, Rs.5000 is credited to your Acct XX891 on 13-Mar-26"
      debitPatterns: [
        // Account number first, then amount - use non-capturing group for account
        RegExp(r'(?:A/c|Acct?)\s*XX?\d+\s+is\s+debited\s+for\s+Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
        RegExp(r'(?:Acct?|A/c)\s*XX?\d+\s+debited\s+Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
        RegExp(r'debited.*?Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
        RegExp(r'txn\s+of\s+Rs\.?\s*([\d,]+\.?\d*)\s+done', caseSensitive: false),
        RegExp(r'payment\s+of\s+Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
      ],
      creditPatterns: [
        RegExp(r'Rs\.?\s*([\d,]+\.?\d*)\s+is\s+credited', caseSensitive: false),
        RegExp(r'credited.*?Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
        RegExp(r'received\s+Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
        RegExp(r'deposit.*?Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
      ],
      accountPattern: RegExp(r'A/c\s*XX?(\d+)|Acct?\s*XX?(\d+)|linked\s+to\s*(\d{4})', caseSensitive: false),
      datePatterns: [
        RegExp(r'on\s+(\d{1,2}[-/][A-Za-z]{3}[-/]\d{2,4})', caseSensitive: false),
        RegExp(r'on\s+(\d{1,2}[-/]\d{1,2}[-/]\d{2,4})', caseSensitive: false),
      ],
      balancePattern: RegExp(r'(?:Avl\s+)?[Bb]al[:\s]*Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
    ),
    
    'SBI': BankParsingConfig(
      // SBI Debit: "SBI: Your A/c X1234 Debited Rs.500 on 13Mar26 Ref No 123456"
      // SBI Debit: "Your SBI Debit Card ending 9876 used at AMAZON for Rs.1500 on 13-03-26"
      // SBI Credit: "SBI: Rs.10000 credited to your A/c X1234 on 13Mar26 by NEFT"
      debitPatterns: [
        // Use non-capturing group for account number, capture only amount
        RegExp(r'(?:A/c\s*X?\d+)\s+Debited\s+Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
        // Debit card: card number and merchant are non-capturing, amount is captured
        RegExp(r'Debit\s+Card.*?(?:ending\s*)?\d{4}\s+used\s+at\s+.+?\s+for\s+Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
        RegExp(r'debited.*?Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
        RegExp(r'withdrawn\s+Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
        RegExp(r'used\s+at.*?for\s+Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
      ],
      creditPatterns: [
        RegExp(r'Rs\.?\s*([\d,]+\.?\d*)\s+credited', caseSensitive: false),
        RegExp(r'credited.*?Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
        RegExp(r'NEFT.*?Rs\.?\s*([\d,]+\.?\d*).*?credited', caseSensitive: false),
        RegExp(r'IMPS.*?Rs\.?\s*([\d,]+\.?\d*).*?credited', caseSensitive: false),
      ],
      accountPattern: RegExp(r'A/c\s*X?(\d+)|Card.*?(\d{4})|ending\s+(\d{4})', caseSensitive: false),
      datePatterns: [
        RegExp(r'on\s+(\d{1,2}[A-Za-z]{3}\d{2,4})', caseSensitive: false),
        RegExp(r'on\s+(\d{1,2}[-/]\d{1,2}[-/]\d{2,4})', caseSensitive: false),
      ],
      balancePattern: RegExp(r'(?:Avl\s+)?[Bb]al[:\s]*Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
    ),
    
    'Axis': BankParsingConfig(
      // Axis Debit: "Rs.1200 debited from A/c no. XX7890 on 13-03-26. Info: UPI/123456/User@axis"
      // Axis Credit: "Rs.5000 credited to A/c no. XX7890. Avl Bal: Rs.25000"
      debitPatterns: [
        RegExp(r'Rs\.?\s*([\d,]+\.?\d*)\s+debited\s+from\s+A/c.*?XX?(\d+)', caseSensitive: false),
        RegExp(r'debited.*?Rs\.?\s*([\d,]+\.?\d*).*?A/c\s*(?:no\.?)?\s*XX?(\d+)', caseSensitive: false),
        RegExp(r'spent\s+Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
        RegExp(r'paid\s+Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
      ],
      creditPatterns: [
        RegExp(r'Rs\.?\s*([\d,]+\.?\d*)\s+credited\s+to\s+A/c.*?XX?(\d+)', caseSensitive: false),
        RegExp(r'credited.*?Rs\.?\s*([\d,]+\.?\d*).*?A/c\s*(?:no\.?)?\s*XX?(\d+)', caseSensitive: false),
        RegExp(r'received\s+Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
      ],
      accountPattern: RegExp(r'A/c\s*(?:no\.?)?\s*XX?(\d+)|ending\s+(\d{4})', caseSensitive: false),
      datePatterns: [
        RegExp(r'on\s+(\d{1,2}[-/]\d{1,2}[-/]\d{2,4})', caseSensitive: false),
        RegExp(r'dated\s+(\d{1,2}[-/][A-Za-z]{3}[-/]\d{2,4})', caseSensitive: false),
      ],
      balancePattern: RegExp(r'(?:Avl\s+)?[Bb]al[:\s]*Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
    ),
    
    'Kotak': BankParsingConfig(
      // Kotak Debit: "INR 1,500 debited from Kotak Bank A/C XX5678 on 13-Mar-26. UPI Ref: 123456"
      // Kotak Credit: "INR 10,000 credited to Kotak Bank A/C XX5678 from VPA xyz@kotak"
      debitPatterns: [
        RegExp(r'(?:INR|Rs\.?)\s*([\d,]+\.?\d*)\s+debited\s+from.*?A/C\s*XX?(\d+)', caseSensitive: false),
        RegExp(r'debited.*?(?:INR|Rs\.?)\s*([\d,]+\.?\d*).*?A/C\s*XX?(\d+)', caseSensitive: false),
        RegExp(r'payment\s+of\s+(?:INR|Rs\.?)\s*([\d,]+\.?\d*)', caseSensitive: false),
        RegExp(r'txn.*?(?:INR|Rs\.?)\s*([\d,]+\.?\d*)', caseSensitive: false),
      ],
      creditPatterns: [
        RegExp(r'(?:INR|Rs\.?)\s*([\d,]+\.?\d*)\s+credited\s+to.*?A/C\s*XX?(\d+)', caseSensitive: false),
        RegExp(r'credited.*?(?:INR|Rs\.?)\s*([\d,]+\.?\d*).*?A/C\s*XX?(\d+)', caseSensitive: false),
        RegExp(r'received\s+(?:INR|Rs\.?)\s*([\d,]+\.?\d*)', caseSensitive: false),
      ],
      accountPattern: RegExp(r'A/C\s*XX?(\d+)|card.*?(\d{4})', caseSensitive: false),
      datePatterns: [
        RegExp(r'on\s+(\d{1,2}[-/][A-Za-z]{3}[-/]\d{2,4})', caseSensitive: false),
        RegExp(r'on\s+(\d{1,2}[-/]\d{1,2}[-/]\d{2,4})', caseSensitive: false),
      ],
      balancePattern: RegExp(r'(?:Avl\s+)?[Bb]al[:\s]*(?:INR|Rs\.?)\s*([\d,]+\.?\d*)', caseSensitive: false),
    ),
    
    'PNB': BankParsingConfig(
      // PNB Debit: "Your PNB A/c XX2001 debited by Rs.800 on 13Mar26. Bal Rs.5000"
      // PNB Debit: "Dear Customer, Rs.500 has been debited from your PNB Account XX2001"
      // PNB Credit: "Rs.15000 credited to your PNB A/c XX2001 by NEFT/RTGS"
      debitPatterns: [
        // Use non-capturing group for account, capture only amount
        RegExp(r'(?:A/c\s*XX?\d+)\s+debited\s+by\s+Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
        RegExp(r'Rs\.?\s*([\d,]+\.?\d*)\s+has\s+been\s+debited', caseSensitive: false),
        RegExp(r'debited.*?Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
        RegExp(r'paid\s+Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
      ],
      creditPatterns: [
        RegExp(r'Rs\.?\s*([\d,]+\.?\d*)\s+credited', caseSensitive: false),
        RegExp(r'credited.*?Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
        RegExp(r'NEFT.*?Rs\.?\s*([\d,]+\.?\d*)\s+credited', caseSensitive: false),
      ],
      accountPattern: RegExp(r'A/c\s*XX?(\d+)|Account\s*XX?(\d+)', caseSensitive: false),
      datePatterns: [
        RegExp(r'on\s+(\d{1,2}[A-Za-z]{3}\d{2,4})', caseSensitive: false),
        RegExp(r'on\s+(\d{1,2}[-/]\d{1,2}[-/]\d{2,4})', caseSensitive: false),
      ],
      balancePattern: RegExp(r'[Bb]al\s*Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
    ),
    
    'BOB': BankParsingConfig(
      // BOB Debit: "Dear Customer, Rs.1500 debited from your BOB A/c XX4567 on 13/03/26"
      // BOB Credit: "Rs.25000 credited to your BOB A/c XX4567. Avl bal Rs.50000"
      debitPatterns: [
        RegExp(r'Rs\.?\s*([\d,]+\.?\d*)\s+debited\s+from.*?A/c\s*XX?(\d+)', caseSensitive: false),
        RegExp(r'debited.*?Rs\.?\s*([\d,]+\.?\d*).*?A/c\s*XX?(\d+)', caseSensitive: false),
        RegExp(r'withdrawn\s+Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
      ],
      creditPatterns: [
        RegExp(r'Rs\.?\s*([\d,]+\.?\d*)\s+credited\s+to.*?A/c\s*XX?(\d+)', caseSensitive: false),
        RegExp(r'credited.*?Rs\.?\s*([\d,]+\.?\d*).*?A/c\s*XX?(\d+)', caseSensitive: false),
      ],
      accountPattern: RegExp(r'A/c\s*XX?(\d+)', caseSensitive: false),
      datePatterns: [
        RegExp(r'on\s+(\d{1,2}/\d{1,2}/\d{2,4})', caseSensitive: false),
        RegExp(r'on\s+(\d{1,2}[-/][A-Za-z]{3}[-/]\d{2,4})', caseSensitive: false),
      ],
      balancePattern: RegExp(r'(?:Avl\s+)?[Bb]al\s*Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
    ),
    
    'Yes Bank': BankParsingConfig(
      // Yes Bank Debit: "Rs.2000 debited from YES BANK A/c ending 3456 on 13-03-26"
      // Yes Bank Credit: "Rs.50000 credited to YES BANK A/c ending 3456"
      debitPatterns: [
        RegExp(r'Rs\.?\s*([\d,]+\.?\d*)\s+debited\s+from.*?ending\s*(\d{4})', caseSensitive: false),
        RegExp(r'debited.*?Rs\.?\s*([\d,]+\.?\d*).*?ending\s*(\d{4})', caseSensitive: false),
        RegExp(r'spent\s+Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
      ],
      creditPatterns: [
        RegExp(r'Rs\.?\s*([\d,]+\.?\d*)\s+credited\s+to.*?ending\s*(\d{4})', caseSensitive: false),
        RegExp(r'credited.*?Rs\.?\s*([\d,]+\.?\d*).*?ending\s*(\d{4})', caseSensitive: false),
      ],
      accountPattern: RegExp(r'ending\s*(\d{4})|A/c\s*XX?(\d+)', caseSensitive: false),
      datePatterns: [
        RegExp(r'on\s+(\d{1,2}[-/]\d{1,2}[-/]\d{2,4})', caseSensitive: false),
      ],
      balancePattern: RegExp(r'[Bb]al[:\s]*Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
    ),
    
    'IndusInd': BankParsingConfig(
      // IndusInd Debit: "IndusInd Bank: Rs.3500 debited from A/c XX8901 on 13/03/26"
      // IndusInd Credit: "Rs.100000 credited to your IndusInd A/c XX8901"
      debitPatterns: [
        RegExp(r'Rs\.?\s*([\d,]+\.?\d*)\s+debited\s+from\s+A/c\s*XX?(\d+)', caseSensitive: false),
        RegExp(r'debited.*?Rs\.?\s*([\d,]+\.?\d*).*?A/c\s*XX?(\d+)', caseSensitive: false),
        RegExp(r'paid\s+Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
      ],
      creditPatterns: [
        RegExp(r'Rs\.?\s*([\d,]+\.?\d*)\s+credited\s+to.*?A/c\s*XX?(\d+)', caseSensitive: false),
        RegExp(r'credited.*?Rs\.?\s*([\d,]+\.?\d*).*?A/c\s*XX?(\d+)', caseSensitive: false),
      ],
      accountPattern: RegExp(r'A/c\s*XX?(\d+)', caseSensitive: false),
      datePatterns: [
        RegExp(r'on\s+(\d{1,2}/\d{1,2}/\d{2,4})', caseSensitive: false),
        RegExp(r'on\s+(\d{1,2}[-/]\d{1,2}[-/]\d{2,4})', caseSensitive: false),
      ],
      balancePattern: RegExp(r'[Bb]al[:\s]*Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
    ),
    
    'IDFC First': BankParsingConfig(
      // IDFC First Debit: "Rs.1800 debited from IDFC FIRST Bank A/c XX2345 on 13-Mar-26"
      // IDFC First Credit: "Rs.75000 credited to IDFC FIRST Bank A/c XX2345"
      debitPatterns: [
        RegExp(r'Rs\.?\s*([\d,]+\.?\d*)\s+debited\s+from.*?A/c\s*XX?(\d+)', caseSensitive: false),
        RegExp(r'debited.*?Rs\.?\s*([\d,]+\.?\d*).*?A/c\s*XX?(\d+)', caseSensitive: false),
        RegExp(r'spent\s+Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
      ],
      creditPatterns: [
        RegExp(r'Rs\.?\s*([\d,]+\.?\d*)\s+credited\s+to.*?A/c\s*XX?(\d+)', caseSensitive: false),
        RegExp(r'credited.*?Rs\.?\s*([\d,]+\.?\d*).*?A/c\s*XX?(\d+)', caseSensitive: false),
      ],
      accountPattern: RegExp(r'A/c\s*XX?(\d+)', caseSensitive: false),
      datePatterns: [
        RegExp(r'on\s+(\d{1,2}[-/][A-Za-z]{3}[-/]\d{2,4})', caseSensitive: false),
        RegExp(r'on\s+(\d{1,2}[-/]\d{1,2}[-/]\d{2,4})', caseSensitive: false),
      ],
      balancePattern: RegExp(r'[Bb]al[:\s]*Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false),
    ),
  };

  // ============================================================
  // PERMISSION HANDLING
  // ============================================================

  /// Request SMS permission
  Future<bool> requestSmsPermission() async {
    try {
      final bool result = await platform.invokeMethod('requestSmsPermission');
      return result;
    } on PlatformException catch (e) {
      print('Error requesting SMS permission: ${e.message}');
      return false;
    }
  }

  /// Check if SMS permission is granted
  Future<bool> hasSmsPermission() async {
    try {
      final bool result = await platform.invokeMethod('hasSmsPermission');
      return result;
    } on PlatformException catch (e) {
      print('Error checking SMS permission: ${e.message}');
      return false;
    }
  }

  // ============================================================
  // SMS FETCHING
  // ============================================================

  /// Fetch SMS from date range using platform channel
  Future<List<Map<String, dynamic>>> fetchSMSFromDateRange(DateTime startDate, DateTime endDate) async {
    try {
      print('fetchSMSFromDateRange: Checking permission...');
      
      final hasPermission = await hasSmsPermission();
      print('fetchSMSFromDateRange: hasPermission = $hasPermission');
      
      if (!hasPermission) {
        print('fetchSMSFromDateRange: Requesting permission...');
        final granted = await requestSmsPermission();
        print('fetchSMSFromDateRange: Permission granted = $granted');
        if (!granted) {
          print('SMS permission not granted by user');
          return [];
        }
      }

      print('fetchSMSFromDateRange: Invoking getSmsMessages for ${startDate.millisecondsSinceEpoch} to ${endDate.millisecondsSinceEpoch}');
      
      final List<dynamic> result = await platform.invokeMethod('getSmsMessages', {
        'startDate': startDate.millisecondsSinceEpoch,
        'endDate': endDate.millisecondsSinceEpoch,
      });

      print('Fetched ${result.length} SMS messages');
      
      // Debug: print first few messages
      for (var i = 0; i < result.length && i < 3; i++) {
        print('SMS $i: ${result[i]}');
      }
      
      return result.map((item) => Map<String, dynamic>.from(item as Map)).toList();
    } on PlatformException catch (e) {
      print('Error fetching SMS: ${e.message}');
      print('Error details: ${e.details}');
      return [];
    }
  }

  // ============================================================
  // BANK DETECTION
  // ============================================================

  /// Extract bank name from SMS sender ID
  String extractBankFromSender(String sender) {
    final lowerSender = sender.toLowerCase();
    
    for (var entry in _bankSenderPatterns.entries) {
      if (lowerSender.contains(entry.key)) {
        return entry.value;
      }
    }
    
    return 'Unknown';
  }
  
  /// Extract bank name from SMS body as fallback
  String extractBankFromBody(String body) {
    final lowerBody = body.toLowerCase();
    
    // Direct bank name matching - ordered by priority
    if (lowerBody.contains('idfc first')) return 'IDFC First';
    if (lowerBody.contains('idfc')) return 'IDFC First';
    if (lowerBody.contains('icici bank') || lowerBody.contains('icici')) return 'ICICI';
    if (lowerBody.contains('hdfc bank') || lowerBody.contains('hdfc')) return 'HDFC';
    if (lowerBody.contains('state bank') || lowerBody.contains('sbi ') || lowerBody.contains('sbi:')) return 'SBI';
    if (lowerBody.contains('axis bank') || lowerBody.contains('axis')) return 'Axis';
    if (lowerBody.contains('kotak mahindra') || lowerBody.contains('kotak')) return 'Kotak';
    if (lowerBody.contains('punjab national') || lowerBody.contains('pnb')) return 'PNB';
    if (lowerBody.contains('bank of baroda') || lowerBody.contains('bob ') || lowerBody.contains('bob:')) return 'BOB';
    if (lowerBody.contains('yes bank')) return 'Yes Bank';
    if (lowerBody.contains('indusind')) return 'IndusInd';
    if (lowerBody.contains('canara')) return 'Canara';
    if (lowerBody.contains('union bank')) return 'Union';
    if (lowerBody.contains('idbi')) return 'IDBI';
    if (lowerBody.contains('rbl')) return 'RBL';
    if (lowerBody.contains('federal bank')) return 'Federal';
    if (lowerBody.contains('bandhan')) return 'Bandhan';
    if (lowerBody.contains('citi')) return 'Citi';
    if (lowerBody.contains('standard chartered')) return 'Standard Chartered';
    if (lowerBody.contains('hsbc')) return 'HSBC';
    if (lowerBody.contains('dbs')) return 'DBS';
    if (lowerBody.contains('paytm payments')) return 'Paytm Payments Bank';
    if (lowerBody.contains('airtel payments')) return 'Airtel Payments Bank';
    
    return 'Unknown';
  }
  
  // ============================================================
  // ACCOUNT NUMBER EXTRACTION
  // ============================================================

  /// Extract account number from SMS body
  String extractAccountNumber(String body) {
    // Common patterns for different banks
    final patterns = [
      // HDFC format: "A/C *0347" or "A/c *1234"
      RegExp(r'A/[Cc]\s*\*+(\d+)', caseSensitive: false),
      // ICICI format: "Acct XX891", "A/c XX1234"
      RegExp(r'(?:Acct|Ac|A/c|A/C|Account)\s*XX?(\d+)', caseSensitive: false),
      // Standard XX format
      RegExp(r'(?:Acct|Ac|A/c|Account)\s*[:\s]*(X+\d+)', caseSensitive: false),
      // SBI format: "A/c X1234"
      RegExp(r'A/c\s+X(\d+)', caseSensitive: false),
      // Ending format: "ending 1234", "ending with 3597"
      RegExp(r'(?:ending|linked)\s*(?:with)?\s*(\d{4})', caseSensitive: false),
      // Card format: "Card 9076", "card ending 5678"
      RegExp(r'[Cc]ard.*?(\d{4})', caseSensitive: false),
      // Generic account number in brackets
      RegExp(r'\*{2,}(\d{3,4})', caseSensitive: false),
    ];
    
    for (var pattern in patterns) {
      final match = pattern.firstMatch(body);
      if (match != null) {
        var accountNum = match.group(1)!;
        // Normalize: ensure it starts with XX
        if (!accountNum.toUpperCase().startsWith('X')) {
          accountNum = 'XX$accountNum';
        }
        return accountNum.toUpperCase();
      }
    }
    
    return 'XXXX';
  }

  // ============================================================
  // MAIN TRANSACTION PARSER
  // ============================================================

  /// Parse transaction from SMS - uses bank-specific patterns when available
  Map<String, dynamic>? parseTransaction(String body, String sender) {
    final lowerBody = body.toLowerCase();
    
    // Skip promotional/non-transactional messages
    if (_isPromotionalMessage(lowerBody)) {
      return null;
    }
    
    // Detect bank
    String bankName = extractBankFromSender(sender);
    if (bankName == 'Unknown') {
      bankName = extractBankFromBody(body);
    }
    
    // Try bank-specific parsing first
    final bankConfig = _bankConfigs[bankName];
    if (bankConfig != null) {
      final result = _parseBankSpecific(body, bankConfig, bankName);
      if (result != null) {
        return result;
      }
    }
    
    // Fallback to generic parsing
    return _parseGeneric(body, sender, bankName);
  }
  
  /// Check if message is promotional/non-transactional
  bool _isPromotionalMessage(String lowerBody) {
    final skipKeywords = [
      'offer', 'recharge', 'congratulations', 'claim', 'otp', 'apply now',
      'pre-approved', 'loan approved', 'upgrade', 'cashback offer', 'emi',
      'your otp', 'one time password', 'verification code', 'apply for',
      'get up to', 'hurry', 'limited time', 'special offer', 'win', 'reward points',
      'activate now', 'click here', 'update kyc', 'link aadhaar', 'mandate',
    ];
    
    return skipKeywords.any((keyword) => lowerBody.contains(keyword));
  }
  
  /// Parse using bank-specific configuration
  Map<String, dynamic>? _parseBankSpecific(String body, BankParsingConfig config, String bankName) {
    TransactionType? txnType;
    double? amount;
    String? accountNumber;
    String? counterparty;
    String? dateStr;
    double? balance;
    
    // Try debit patterns first
    for (var i = 0; i < config.debitPatterns.length; i++) {
      final pattern = config.debitPatterns[i];
      final match = pattern.firstMatch(body);
      print('DEBUG: Bank=$bankName, Pattern[$i], Match=${match != null}');
      if (match != null) {
        txnType = TransactionType.debit;
        print('DEBUG: DEBIT MATCH FOUND! Groups=${match.groupCount}');
        // Try to extract amount from different group positions
        for (var j = 1; j <= match.groupCount; j++) {
          final group = match.group(j);
          print('DEBUG: Group[$j] = $group');
          if (group != null) {
            // Check if this looks like an amount
            if (RegExp(r'^[\d,]+\.?\d*$').hasMatch(group)) {
              final parsed = double.tryParse(group.replaceAll(',', ''));
              if (parsed != null && parsed > 0) {
                amount = parsed;
                print('DEBUG: Amount extracted = $amount');
                break;
              }
            }
          }
        }
        if (amount != null) break;
      }
    }
    
    // Try credit patterns if no debit found
    if (txnType == null) {
      for (var pattern in config.creditPatterns) {
        final match = pattern.firstMatch(body);
        if (match != null) {
          txnType = TransactionType.credit;
          for (var i = 1; i <= match.groupCount; i++) {
            final group = match.group(i);
            if (group != null) {
              if (RegExp(r'^[\d,]+\.?\d*$').hasMatch(group)) {
                final parsed = double.tryParse(group.replaceAll(',', ''));
                if (parsed != null && parsed > 0) {
                  amount = parsed;
                  break;
                }
              }
            }
          }
          if (amount != null) break;
        }
      }
    }
    
    // If still no amount found, try generic amount extraction
    if (amount == null) {
      final amountRegex = RegExp(r'(?:Rs\.?|INR)\s*([\d,]+\.?\d*)', caseSensitive: false);
      final amountMatch = amountRegex.firstMatch(body);
      if (amountMatch != null) {
        amount = double.tryParse(amountMatch.group(1)!.replaceAll(',', ''));
      }
    }
    
    if (txnType == null || amount == null || amount <= 0) {
      return null;
    }
    
    // Extract account number
    final accMatch = config.accountPattern.firstMatch(body);
    if (accMatch != null) {
      for (var i = 1; i <= accMatch.groupCount; i++) {
        if (accMatch.group(i) != null) {
          accountNumber = 'XX${accMatch.group(i)}';
          break;
        }
      }
    }
    accountNumber ??= extractAccountNumber(body);
    
    // Extract date
    for (var pattern in config.datePatterns) {
      final match = pattern.firstMatch(body);
      if (match != null) {
        dateStr = match.group(1);
        break;
      }
    }
    
    // Extract balance
    final balMatch = config.balancePattern.firstMatch(body);
    if (balMatch != null) {
      balance = double.tryParse(balMatch.group(1)!.replaceAll(',', ''));
    }
    
    // Extract counterparty (recipient/sender)
    counterparty = _extractCounterparty(body, txnType);
    
    // Extract reference ID
    final refId = _extractReferenceId(body);
    
    return {
      'type': txnType == TransactionType.credit ? 'credit' : 'debit',
      'transactionType': txnType,
      'bank': bankName,
      'bankName': bankName,
      'account': accountNumber,
      'accountNumber': accountNumber,
      'amount': amount,
      'date': dateStr,
      'balance': balance,
      'counterparty': counterparty ?? 'Unknown',
      'recipient': txnType == TransactionType.debit ? counterparty : null,
      'sender': txnType == TransactionType.credit ? counterparty : null,
      'refId': refId,
      'upiId': refId,
      'rawMessage': body,
    };
  }
  
  /// Generic transaction parser (fallback)
  Map<String, dynamic>? _parseGeneric(String body, String sender, String bankName) {
    final lowerBody = body.toLowerCase();
    final normalizedBody = body.replaceAll('\n', ' ').replaceAll('\r', ' ');
    
    // Extract amount
    final amountRegex = RegExp(r'(?:Rs\.?|INR)\s*([\d,]+\.?\d*)', caseSensitive: false);
    final amountMatch = amountRegex.firstMatch(body);
    if (amountMatch == null) {
      return null;
    }
    
    final amount = double.tryParse(amountMatch.group(1)!.replaceAll(',', '')) ?? 0;
    if (amount <= 0) return null;
    
    // Determine transaction type
    TransactionType? txnType;
    
    // DEBIT indicators
    final debitIndicators = [
      'debited', 'paid', 'spent', 'withdrawn', 'purchase', 'sent rs',
      'sent inr', 'payment of rs', 'txn of rs', 'used at',
    ];
    
    // CREDIT indicators
    final creditIndicators = [
      'credited', 'received', 'deposited', 'added to', 'refund', 'reversal',
      'neft credit', 'imps credit',
    ];
    
    // Check for "Sent" at start (common in HDFC)
    if (body.startsWith('Sent Rs') || body.startsWith('Sent ') || 
        RegExp(r'^sent\s+(?:rs\.?|inr)\s*\d', caseSensitive: false).hasMatch(body)) {
      txnType = TransactionType.debit;
    }
    
    if (txnType == null) {
      for (var indicator in debitIndicators) {
        if (lowerBody.contains(indicator)) {
          txnType = TransactionType.debit;
          break;
        }
      }
    }
    
    if (txnType == null) {
      for (var indicator in creditIndicators) {
        if (lowerBody.contains(indicator)) {
          txnType = TransactionType.credit;
          break;
        }
      }
    }
    
    if (txnType == null) {
      return null;
    }
    
    // Extract account number
    final accountNumber = extractAccountNumber(body);
    
    // Extract date
    String? dateStr;
    final datePatterns = [
      RegExp(r'On\s+(\d{1,2}/\d{1,2}/\d{2,4})', caseSensitive: false),
      RegExp(r'on\s+(\d{1,2}[-/][A-Za-z]{3}[-/]\d{2,4})', caseSensitive: false),
      RegExp(r'on\s+(\d{1,2}[-/]\d{1,2}[-/]\d{2,4})', caseSensitive: false),
      RegExp(r'on\s+(\d{1,2}[A-Za-z]{3}\d{2,4})', caseSensitive: false),
      RegExp(r'dated\s+(\d{1,2}[-/]\d{1,2}[-/]\d{2,4})', caseSensitive: false),
    ];
    
    for (var pattern in datePatterns) {
      final match = pattern.firstMatch(body);
      if (match != null) {
        dateStr = match.group(1);
        break;
      }
    }
    
    // Extract counterparty
    final counterparty = _extractCounterparty(body, txnType);
    
    // Extract reference ID
    final refId = _extractReferenceId(body);
    
    return {
      'type': txnType == TransactionType.credit ? 'credit' : 'debit',
      'transactionType': txnType,
      'bank': bankName,
      'bankName': bankName,
      'account': accountNumber,
      'accountNumber': accountNumber,
      'amount': amount,
      'date': dateStr,
      'counterparty': counterparty ?? 'Unknown',
      'recipient': txnType == TransactionType.debit ? counterparty : null,
      'sender': txnType == TransactionType.credit ? counterparty : null,
      'refId': refId,
      'upiId': refId,
      'rawMessage': body,
    };
  }
  
  /// Extract counterparty name from SMS
  String? _extractCounterparty(String body, TransactionType txnType) {
    String? counterparty;
    
    if (txnType == TransactionType.debit) {
      // For debits, look for recipient
      final recipientPatterns = [
        // "To MERCHANT NAME" pattern
        RegExp(r'To\s+([A-Z][A-Za-z0-9\s]+?)(?:\s+On\s|\s+on\s|\n|$)', caseSensitive: true),
        // "to merchant" pattern
        RegExp(r'(?:to|;)\s+([A-Za-z][A-Za-z0-9\s]+?)(?:\s+credited|\.|\s+UPI|\s+on\s)', caseSensitive: false),
        // "paid to" pattern
        RegExp(r'paid\s+to\s+([A-Za-z][A-Za-z0-9\s]+)', caseSensitive: false),
        // "At MERCHANT" pattern for card transactions
        RegExp(r'At\s+([A-Z][A-Za-z0-9\s]+?)(?:\s+On|\s+on|\n|$)', caseSensitive: true),
        // "at merchant" pattern
        RegExp(r'at\s+([A-Za-z][A-Za-z0-9\s]+?)(?:\s+on|\s+for|\.|$)', caseSensitive: false),
        // "Info:" pattern from Axis
        RegExp(r'Info[:\s]+(?:UPI/\d+/)?([A-Za-z][A-Za-z0-9@\s]+)', caseSensitive: false),
        // VPA pattern
        RegExp(r'VPA[:\s]+([A-Za-z0-9@._]+)', caseSensitive: false),
      ];
      
      for (var pattern in recipientPatterns) {
        final match = pattern.firstMatch(body);
        if (match != null) {
          counterparty = match.group(1)?.trim();
          // Clean up VPA format
          if (counterparty != null && counterparty.contains('@')) {
            // Extract name part from VPA
            final vpaParts = counterparty.split('@');
            if (vpaParts.isNotEmpty && vpaParts[0].length > 2) {
              counterparty = vpaParts[0];
            }
          }
          if (counterparty != null && counterparty.length > 2) break;
        }
      }
    } else {
      // For credits, look for sender
      final senderPatterns = [
        // "from VPA" pattern
        RegExp(r'from\s+VPA\s+([^\s(]+)', caseSensitive: false),
        // "from SENDER" pattern
        RegExp(r'from\s+([A-Za-z][A-Za-z0-9\s]+?)(?:\s*\(|\.|UPI|\s+Ref)', caseSensitive: false),
        // "by SENDER" pattern
        RegExp(r'by\s+([A-Za-z][A-Za-z0-9\s]+?)(?:\.|IMPS|NEFT|UPI)', caseSensitive: false),
      ];
      
      for (var pattern in senderPatterns) {
        final match = pattern.firstMatch(body);
        if (match != null) {
          counterparty = match.group(1)?.trim();
          // Clean up VPA format
          if (counterparty != null && counterparty.contains('@')) {
            final vpaParts = counterparty.split('@');
            if (vpaParts.isNotEmpty && vpaParts[0].length > 2) {
              counterparty = vpaParts[0];
            }
          }
          if (counterparty != null && counterparty.length > 2) break;
        }
      }
    }
    
    // Clean up the counterparty name
    if (counterparty != null) {
      counterparty = counterparty.trim();
      // Remove trailing punctuation
      counterparty = counterparty.replaceAll(RegExp(r'[.,;:\s]+$'), '');
      // Remove "Ref" if it appears
      counterparty = counterparty.replaceAll(RegExp(r'\s+Ref.*$', caseSensitive: false), '');
      if (counterparty.length < 2) counterparty = null;
    }
    
    return counterparty;
  }
  
  /// Extract reference ID (UPI/IMPS/NEFT ref)
  String? _extractReferenceId(String body) {
    final refPatterns = [
      RegExp(r'UPI[:\s]*(?:Ref[:\s]*)?(\d{10,})', caseSensitive: false),
      RegExp(r'IMPS[:\s]*(?:Ref\.?\s*(?:no\.?)?\s*)?(\d{10,})', caseSensitive: false),
      RegExp(r'NEFT[:\s]*(?:Ref\.?\s*(?:no\.?)?\s*)?([A-Z0-9]+)', caseSensitive: false),
      RegExp(r'Ref[:\s]*(?:no\.?\s*)?(\d{10,})', caseSensitive: false),
      RegExp(r'(?:Txn|Transaction)\s*(?:ID|No)?[:\s]*(\d{10,})', caseSensitive: false),
    ];
    
    for (var pattern in refPatterns) {
      final match = pattern.firstMatch(body);
      if (match != null) {
        return match.group(1);
      }
    }
    
    return null;
  }

  // ============================================================
  // DATE PARSING
  // ============================================================

  /// Convert date string to DateTime
  DateTime parseDate(String dateStr) {
    final months = {
      'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6,
      'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
    };
    
    try {
      // Try DD-MMM-YY format (e.g., 10-Mar-26, 10Mar26)
      final dmyAlpha = RegExp(r'(\d{1,2})[-/]?([A-Za-z]{3})[-/]?(\d{2,4})');
      final match = dmyAlpha.firstMatch(dateStr);
      if (match != null) {
        final day = int.parse(match.group(1)!);
        final month = months[match.group(2)!.toLowerCase()] ?? 1;
        var year = int.parse(match.group(3)!);
        if (year < 100) year += 2000;
        return DateTime(year, month, day);
      }
      
      // Try DD/MM/YY format (e.g., 13/03/26, 13-03-2026)
      final numeric = RegExp(r'(\d{1,2})[-/](\d{1,2})[-/](\d{2,4})');
      final numMatch = numeric.firstMatch(dateStr);
      if (numMatch != null) {
        final day = int.parse(numMatch.group(1)!);
        final month = int.parse(numMatch.group(2)!);
        var year = int.parse(numMatch.group(3)!);
        if (year < 100) year += 2000;
        return DateTime(year, month, day);
      }
      
      // Try YYYY-MM-DD format
      final iso = RegExp(r'(\d{4})-(\d{2})-(\d{2})');
      final isoMatch = iso.firstMatch(dateStr);
      if (isoMatch != null) {
        return DateTime(
          int.parse(isoMatch.group(1)!),
          int.parse(isoMatch.group(2)!),
          int.parse(isoMatch.group(3)!),
        );
      }
    } catch (e) {
      print('Error parsing date: $e');
    }
    
    return DateTime.now();
  }

  // ============================================================
  // EXPENSE CONVERSION
  // ============================================================

  /// Convert parsed transaction to Expense
  Expense transactionToExpense(Map<String, dynamic> transaction, Map<String, dynamic> aiAnalysis) {
    final txnType = transaction['transactionType'] as TransactionType? ?? 
        (transaction['type'] == 'credit' ? TransactionType.credit : TransactionType.debit);
    final isDebit = txnType == TransactionType.debit;
    final amount = transaction['amount'] as double;
    final counterparty = transaction['counterparty'] ?? transaction['recipient'] ?? transaction['sender'] ?? 'Unknown';
    
    // Use actual SMS timestamp (with time) instead of parsed date string (date only)
    DateTime date;
    final smsTs = transaction['smsTimestamp'];
    print('DEBUG transactionToExpense: smsTimestamp=$smsTs, type=${smsTs?.runtimeType}');
    
    if (smsTs != null && smsTs is DateTime) {
      date = smsTs;
      print('DEBUG: Using DateTime smsTimestamp: $date');
    } else if (smsTs != null && smsTs is int) {
      date = DateTime.fromMillisecondsSinceEpoch(smsTs);
      print('DEBUG: Using int smsTimestamp: $date');
    } else {
      // Fallback to parsed date (will have 00:00:00 time)
      try {
        if (transaction['date'] != null) {
          date = parseDate(transaction['date'] as String);
          print('DEBUG: Using parsed date: $date');
        } else {
          date = DateTime.now();
          print('DEBUG: Using DateTime.now(): $date');
        }
      } catch (e) {
        date = DateTime.now();
        print('DEBUG: Error parsing date, using now(): $date');
      }
    }

    final bankName = transaction['bankName'] ?? transaction['bank'] ?? 'Unknown';
    final accountNumber = transaction['accountNumber'] ?? transaction['account'] ?? 'XXXX';
    
    // Smart category detection based on counterparty name
    String category = aiAnalysis['category'] ?? 'Other';
    if (category == 'Other') {
      category = _detectCategoryFromName(counterparty, amount);
    }
    
    print('transactionToExpense: bank=$bankName, account=$accountNumber, amount=$amount, type=${txnType.name}, category=$category');

    return Expense(
      id: uuid.v4(),
      description: counterparty,
      amount: amount,
      category: category,
      date: date,
      paymentMethod: transaction['upiId'] != null ? 'UPI' : 'Bank Transfer',
      status: 'Completed',
      source: 'SMS',
      aiAnalysis: aiAnalysis,
      rawMessage: transaction['rawMessage'] ?? '',
      isBillable: aiAnalysis['isBillable'] ?? false,
      transactionId: transaction['upiId'] ?? transaction['refId'],
      senderName: isDebit ? counterparty : (transaction['sender'] ?? 'Unknown'),
      bankName: bankName,
      accountNumber: accountNumber,
      transactionType: txnType,
    );
  }
  
  /// Detect category from merchant/person name
  String _detectCategoryFromName(String name, double amount) {
    final lowerName = name.toLowerCase();
    
    // Food & Dining patterns
    final foodPatterns = [
      'tea', 'chai', 'coffee', 'cafe', 'irani', 'dum', 'restaurant', 'hotel',
      'food', 'kitchen', 'biryani', 'pizza', 'burger', 'chicken', 'swiggy',
      'zomato', 'domino', 'mcdonald', 'kfc', 'subway', 'starbucks', 'dhaba',
      'mess', 'canteen', 'tiffin', 'bakery', 'sweet', 'juice', 'snack',
      'meals', 'thali', 'paratha', 'dosa', 'idli', 'momos', 'noodles',
    ];
    for (var p in foodPatterns) {
      if (lowerName.contains(p)) return 'Food';
    }
    
    // Transport patterns
    final transportPatterns = [
      'uber', 'ola', 'rapido', 'auto', 'taxi', 'cab', 'petrol', 'fuel',
      'diesel', 'parking', 'fastag', 'toll', 'metro', 'irctc', 'railway',
      'bus', 'flight', 'travel', 'transport',
    ];
    for (var p in transportPatterns) {
      if (lowerName.contains(p)) return 'Transport';
    }
    
    // Shopping patterns
    final shoppingPatterns = [
      'amazon', 'flipkart', 'myntra', 'shop', 'store', 'mart', 'bazaar',
      'mall', 'retail', 'traders', 'enterprises', 'solutions', 'pvt', 'ltd',
      'fashion', 'clothes', 'mobile', 'electronics', 'grocery', 'kirana',
      'supermarket', 'bigbasket', 'blinkit', 'zepto',
    ];
    for (var p in shoppingPatterns) {
      if (lowerName.contains(p)) return 'Shopping';
    }
    
    // Medical patterns
    final medicalPatterns = [
      'pharmacy', 'medical', 'medicine', 'hospital', 'clinic', 'doctor',
      'apollo', 'fortis', 'lab', 'diagnostic', 'health', 'dental', 'optical',
    ];
    for (var p in medicalPatterns) {
      if (lowerName.contains(p)) return 'Medical';
    }
    
    // Bills patterns
    final billPatterns = [
      'electricity', 'electric', 'power', 'gas', 'water', 'airtel', 'jio',
      'vodafone', 'bsnl', 'broadband', 'wifi', 'internet', 'insurance',
      'lic', 'rent', 'maintenance', 'society',
    ];
    for (var p in billPatterns) {
      if (lowerName.contains(p)) return 'Bills';
    }
    
    // Entertainment patterns
    final entertainmentPatterns = [
      'netflix', 'prime', 'hotstar', 'spotify', 'movie', 'cinema', 'pvr',
      'inox', 'game', 'gaming', 'gym', 'fitness', 'club', 'party',
    ];
    for (var p in entertainmentPatterns) {
      if (lowerName.contains(p)) return 'Entertainment';
    }
    
    // Education patterns  
    final educationPatterns = [
      'school', 'college', 'university', 'tuition', 'coaching', 'course',
      'udemy', 'coursera', 'book', 'education', 'learn',
    ];
    for (var p in educationPatterns) {
      if (lowerName.contains(p)) return 'Education';
    }
    
    // If small amount and looks like person name, it's likely a transfer
    if (amount < 500 && _looksLikePersonName(name)) {
      return 'Transfer';
    }
    
    return 'Other';
  }
  
  /// Check if name looks like a person name
  bool _looksLikePersonName(String name) {
    final words = name.trim().split(' ');
    // Person names are usually 2-3 words
    if (words.length < 2 || words.length > 4) return false;
    
    // No business keywords
    final businessWords = ['pvt', 'ltd', 'llp', 'inc', 'corp', 'store', 'shop', 'mart', 'enterprise', 'solution', 'service', 'trader'];
    for (var bw in businessWords) {
      if (name.toLowerCase().contains(bw)) return false;
    }
    
    return true;
  }

  /// Convert SMS to Expense
  Expense smsToExpense(String smsBody, String sender, DateTime date, Map<String, dynamic> aiAnalysis) {
    final transaction = parseTransaction(smsBody, sender);
    if (transaction != null) {
      // Pass the actual SMS timestamp (with time) for accurate time display
      transaction['smsTimestamp'] = date;
      // Use SMS date if transaction date parsing fails
      if (transaction['date'] == null) {
        transaction['date'] = '${date.day.toString().padLeft(2, '0')}-${_getMonthName(date.month)}-${date.year.toString().substring(2)}';
      }
      return transactionToExpense(transaction, aiAnalysis);
    }
    
    // Fallback for unparseable SMS
    return Expense(
      id: uuid.v4(),
      description: 'Transaction',
      amount: 0,
      category: aiAnalysis['category'] ?? 'Other',
      date: date,
      paymentMethod: 'Unknown',
      status: 'Completed',
      source: 'SMS',
      aiAnalysis: aiAnalysis,
      rawMessage: smsBody,
      isBillable: false,
      senderName: sender,
      bankName: extractBankFromSender(sender),
      accountNumber: extractAccountNumber(smsBody),
      transactionType: TransactionType.debit,
    );
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  /// Parse all transactions from SMS list
  List<Map<String, dynamic>> parseAllTransactions(List<Map<String, dynamic>> smsList) {
    final transactions = <Map<String, dynamic>>[];
    
    for (var sms in smsList) {
      final body = sms['body'] as String;
      final sender = sms['address'] as String;
      
      final transaction = parseTransaction(body, sender);
      if (transaction != null) {
        transaction['originalDate'] = sms['date'];
        transactions.add(transaction);
      }
    }
    
    return transactions;
  }
  
  /// Get list of supported banks
  static List<String> get supportedBanks => _bankConfigs.keys.toList();
}

/// Configuration for bank-specific SMS parsing
class BankParsingConfig {
  final List<RegExp> debitPatterns;
  final List<RegExp> creditPatterns;
  final RegExp accountPattern;
  final List<RegExp> datePatterns;
  final RegExp balancePattern;
  
  const BankParsingConfig({
    required this.debitPatterns,
    required this.creditPatterns,
    required this.accountPattern,
    required this.datePatterns,
    required this.balancePattern,
  });
}
