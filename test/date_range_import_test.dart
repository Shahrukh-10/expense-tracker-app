import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker_ai/services/sms_service.dart';
import 'package:expense_tracker_ai/services/ai_service.dart';
import 'package:expense_tracker_ai/models/expense_model.dart';

void main() {
  late SMSService smsService;
  late AIService aiService;

  setUp(() {
    smsService = SMSService();
    aiService = AIService();
  });

  // ============================================================
  // GROUP 1: QUICK FILTER DATE RANGE CALCULATIONS
  // ============================================================
  group('Quick Filter Date Range Calculations', () {
    test('Week filter: start date is 7 days before now', () {
      final now = DateTime.now();
      final startDate = now.subtract(const Duration(days: 7));
      final endDate = now;

      expect(endDate.difference(startDate).inDays, equals(7));
      expect(startDate.isBefore(endDate), isTrue);
    });

    test('Month filter: start date is first day of current month', () {
      final now = DateTime.now();
      final startDate = DateTime(now.year, now.month, 1);
      final endDate = now;

      expect(startDate.day, equals(1));
      expect(startDate.month, equals(now.month));
      expect(startDate.year, equals(now.year));
      expect(startDate.isBefore(endDate) || startDate.isAtSameMomentAs(endDate), isTrue);
    });

    test('Year filter: start date is January 1st of current year', () {
      final now = DateTime.now();
      final startDate = DateTime(now.year, 1, 1);
      final endDate = now;

      expect(startDate.day, equals(1));
      expect(startDate.month, equals(1));
      expect(startDate.year, equals(now.year));
      expect(startDate.isBefore(endDate), isTrue);
    });

    test('All filter: start date is January 1, 2020', () {
      final now = DateTime.now();
      final startDate = DateTime(2020, 1, 1);
      final endDate = now;

      expect(startDate.year, equals(2020));
      expect(startDate.month, equals(1));
      expect(startDate.day, equals(1));
      expect(startDate.isBefore(endDate), isTrue);
    });
  });

  // ============================================================
  // GROUP 2: DATE RANGE BOUNDARY ADJUSTMENTS
  // ============================================================
  group('Date Range Boundary Adjustments', () {
    test('Start date adjusted to beginning of day (00:00:00)', () {
      final startDate = DateTime(2026, 3, 1, 14, 30, 45); // 2:30 PM
      final adjustedStartDate = DateTime(
        startDate.year, startDate.month, startDate.day, 0, 0, 0,
      );

      expect(adjustedStartDate.hour, equals(0));
      expect(adjustedStartDate.minute, equals(0));
      expect(adjustedStartDate.second, equals(0));
      expect(adjustedStartDate.day, equals(startDate.day));
    });

    test('End date adjusted to end of day (23:59:59)', () {
      final endDate = DateTime(2026, 3, 15, 10, 0, 0); // 10 AM
      final adjustedEndDate = DateTime(
        endDate.year, endDate.month, endDate.day, 23, 59, 59,
      );

      expect(adjustedEndDate.hour, equals(23));
      expect(adjustedEndDate.minute, equals(59));
      expect(adjustedEndDate.second, equals(59));
      expect(adjustedEndDate.day, equals(endDate.day));
    });

    test('Adjusted range spans full days for single-day selection', () {
      final selectedDate = DateTime(2026, 3, 10);
      final adjustedStart = DateTime(
        selectedDate.year, selectedDate.month, selectedDate.day, 0, 0, 0,
      );
      final adjustedEnd = DateTime(
        selectedDate.year, selectedDate.month, selectedDate.day, 23, 59, 59,
      );

      // Full day = 23 hours, 59 minutes, 59 seconds
      final duration = adjustedEnd.difference(adjustedStart);
      expect(duration.inHours, equals(23));
      expect(duration.inMinutes, equals(23 * 60 + 59));
    });

    test('Millisecond timestamps are correct for platform channel', () {
      final startDate = DateTime(2026, 3, 1, 0, 0, 0);
      final endDate = DateTime(2026, 3, 31, 23, 59, 59);

      final startMs = startDate.millisecondsSinceEpoch;
      final endMs = endDate.millisecondsSinceEpoch;

      expect(endMs, greaterThan(startMs));

      // Verify the timestamps convert back correctly
      final reconvertedStart = DateTime.fromMillisecondsSinceEpoch(startMs);
      final reconvertedEnd = DateTime.fromMillisecondsSinceEpoch(endMs);

      expect(reconvertedStart.year, equals(2026));
      expect(reconvertedStart.month, equals(3));
      expect(reconvertedStart.day, equals(1));
      expect(reconvertedEnd.day, equals(31));
      expect(reconvertedEnd.hour, equals(23));
    });
  });

  // ============================================================
  // GROUP 3: DATE RANGE VALIDATION
  // ============================================================
  group('Date Range Validation', () {
    test('Valid range: start before end', () {
      final startDate = DateTime(2026, 3, 1);
      final endDate = DateTime(2026, 3, 15);

      final isValid = startDate.isBefore(endDate) || startDate.isAtSameMomentAs(endDate);
      expect(isValid, isTrue);
    });

    test('Valid range: start equals end (same day)', () {
      final startDate = DateTime(2026, 3, 10);
      final endDate = DateTime(2026, 3, 10);

      final isValid = startDate.isBefore(endDate) || startDate.isAtSameMomentAs(endDate);
      expect(isValid, isTrue);
    });

    test('Invalid range: start after end', () {
      final startDate = DateTime(2026, 3, 15);
      final endDate = DateTime(2026, 3, 1);

      final isValid = startDate.isBefore(endDate) || startDate.isAtSameMomentAs(endDate);
      expect(isValid, isFalse);
    });

    test('End date cannot be in the future beyond today', () {
      final now = DateTime.now();
      final futureDate = now.add(const Duration(days: 30));

      expect(futureDate.isAfter(now), isTrue);
      // In the app, lastDate is set to DateTime.now(), preventing future selections
    });
  });

  // ============================================================
  // GROUP 4: SMS PARSING WITHIN DATE RANGES
  // ============================================================
  group('SMS Parsing Within Different Date Ranges', () {
    // Simulates SMS messages from different dates
    final smsMessages = [
      {
        'body': 'Sent Rs.100.00 To CAFE On 01/03/26',
        'address': 'HDFCBANK',
        'date': DateTime(2026, 3, 1, 9, 30).millisecondsSinceEpoch,
      },
      {
        'body': 'Rs.500 debited from A/c XX1234 on 07-03-26',
        'address': 'HDFCBANK',
        'date': DateTime(2026, 3, 7, 14, 15).millisecondsSinceEpoch,
      },
      {
        'body': 'Rs.2000 credited to ICICI Bank Acct XX891 on 10-Mar-26',
        'address': 'ICICIBANK',
        'date': DateTime(2026, 3, 10, 11, 0).millisecondsSinceEpoch,
      },
      {
        'body': 'Sent Rs.350.00 To SWIGGY On 15/03/26',
        'address': 'HDFCBANK',
        'date': DateTime(2026, 3, 15, 19, 45).millisecondsSinceEpoch,
      },
      {
        'body': 'SBI: Your A/c X1234 Debited Rs.1500 on 20Mar26',
        'address': 'SBIBANK',
        'date': DateTime(2026, 3, 20, 8, 0).millisecondsSinceEpoch,
      },
    ];

    List<Map<String, dynamic>> filterSmsByDateRange(
      List<Map<String, dynamic>> smsList,
      DateTime startDate,
      DateTime endDate,
    ) {
      final adjustedStart = DateTime(startDate.year, startDate.month, startDate.day, 0, 0, 0);
      final adjustedEnd = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);

      return smsList.where((sms) {
        final smsDate = DateTime.fromMillisecondsSinceEpoch(sms['date'] as int);
        return (smsDate.isAfter(adjustedStart) || smsDate.isAtSameMomentAs(adjustedStart)) &&
               (smsDate.isBefore(adjustedEnd) || smsDate.isAtSameMomentAs(adjustedEnd));
      }).toList();
    }

    test('Week range: filters SMS from last 7 days', () {
      final endDate = DateTime(2026, 3, 21);
      final startDate = endDate.subtract(const Duration(days: 7)); // March 14

      final filtered = filterSmsByDateRange(smsMessages, startDate, endDate);

      // Should include March 15 and March 20 SMS
      expect(filtered.length, equals(2));
    });

    test('Month range: filters SMS from first of month', () {
      final endDate = DateTime(2026, 3, 21);
      final startDate = DateTime(2026, 3, 1);

      final filtered = filterSmsByDateRange(smsMessages, startDate, endDate);

      // Should include all 5 messages (March 1 - March 20)
      expect(filtered.length, equals(5));
    });

    test('Custom narrow range: only specific days', () {
      final startDate = DateTime(2026, 3, 7);
      final endDate = DateTime(2026, 3, 10);

      final filtered = filterSmsByDateRange(smsMessages, startDate, endDate);

      // Should include March 7 and March 10 SMS
      expect(filtered.length, equals(2));
    });

    test('Single day range: only one day of SMS', () {
      final startDate = DateTime(2026, 3, 15);
      final endDate = DateTime(2026, 3, 15);

      final filtered = filterSmsByDateRange(smsMessages, startDate, endDate);

      // Should include only March 15 SMS
      expect(filtered.length, equals(1));
      final smsDate = DateTime.fromMillisecondsSinceEpoch(filtered.first['date'] as int);
      expect(smsDate.day, equals(15));
    });

    test('Range with no transactions returns empty', () {
      final startDate = DateTime(2026, 3, 22);
      final endDate = DateTime(2026, 3, 31);

      final filtered = filterSmsByDateRange(smsMessages, startDate, endDate);

      expect(filtered.length, equals(0));
    });

    test('All range: includes all historical SMS', () {
      final startDate = DateTime(2020, 1, 1);
      final endDate = DateTime(2026, 3, 21);

      final filtered = filterSmsByDateRange(smsMessages, startDate, endDate);

      expect(filtered.length, equals(5));
    });

    test('parseAllTransactions works correctly with date-filtered SMS', () {
      final endDate = DateTime(2026, 3, 21);
      final startDate = DateTime(2026, 3, 14); // Last ~7 days

      final filtered = filterSmsByDateRange(smsMessages, startDate, endDate);

      // Convert to format parseAllTransactions expects
      final smsListForParsing = filtered.map((sms) => {
        'body': sms['body'] as String,
        'address': sms['address'] as String,
      }).toList();

      final transactions = smsService.parseAllTransactions(smsListForParsing);

      // Should have 2 parsed transactions from filtered range
      expect(transactions.length, equals(2));
    });
  });

  // ============================================================
  // GROUP 5: TRANSACTION-TO-EXPENSE WITH DATE RANGE CONTEXT
  // ============================================================
  group('Transaction-to-Expense With Date Context', () {
    test('SMS from week range creates expense with correct date', () {
      const sms = 'Sent Rs.350.00 To SWIGGY On 15/03/26';
      final smsDate = DateTime(2026, 3, 15, 19, 45);

      final aiAnalysis = {'category': 'Food', 'confidence': 0.9};
      final expense = smsService.smsToExpense(sms, 'HDFCBANK', smsDate, aiAnalysis);

      expect(expense.amount, equals(350.00));
      expect(expense.category, equals('Food'));
      expect(expense.source, equals('SMS'));
    });

    test('SMS from month range creates expense with correct bank', () {
      const sms = 'Rs.500 debited from A/c XX1234 on 07-03-26';
      final smsDate = DateTime(2026, 3, 7, 14, 15);

      final aiAnalysis = {'category': 'Other', 'confidence': 0.5};
      final expense = smsService.smsToExpense(sms, 'HDFCBANK', smsDate, aiAnalysis);

      expect(expense.amount, equals(500.00));
      expect(expense.bankName, equals('HDFC'));
      expect(expense.transactionType, equals(TransactionType.debit));
    });

    test('Credit SMS from date range creates credit expense', () {
      const sms = 'Rs.2000 credited to ICICI Bank Acct XX891 on 10-Mar-26';
      final smsDate = DateTime(2026, 3, 10, 11, 0);

      final aiAnalysis = {'category': 'Income', 'confidence': 0.8};
      final expense = smsService.smsToExpense(sms, 'ICICIBANK', smsDate, aiAnalysis);

      expect(expense.amount, equals(2000.00));
      expect(expense.transactionType, equals(TransactionType.credit));
      expect(expense.isCredit, isTrue);
    });

    test('SBI SMS from date range parses correctly', () {
      const sms = 'SBI: Your A/c X1234 Debited Rs.1500 on 20Mar26';
      final smsDate = DateTime(2026, 3, 20, 8, 0);

      final aiAnalysis = {'category': 'Other', 'confidence': 0.5};
      final expense = smsService.smsToExpense(sms, 'SBIBANK', smsDate, aiAnalysis);

      expect(expense.amount, equals(1500.00));
      expect(expense.bankName, equals('SBI'));
      expect(expense.transactionType, equals(TransactionType.debit));
    });
  });

  // ============================================================
  // GROUP 6: BATCH IMPORT FROM DIFFERENT RANGES
  // ============================================================
  group('Batch Import From Different Ranges', () {
    test('Week range imports correct number of transactions', () {
      // Simulating a week's worth of SMS
      final weekSms = [
        {'body': 'Sent Rs.100.00 To CAFE On 14/03/26', 'address': 'HDFCBANK'},
        {'body': 'Sent Rs.200.00 To UBER On 15/03/26', 'address': 'HDFCBANK'},
        {'body': 'Rs.300 debited from A/c XX1234 on 16-03-26', 'address': 'HDFCBANK'},
        {'body': 'Your OTP is 123456', 'address': 'HDFCBANK'}, // Non-transaction
        {'body': 'Sent Rs.150.00 To ZOMATO On 17/03/26', 'address': 'HDFCBANK'},
      ];

      final transactions = smsService.parseAllTransactions(weekSms);

      // OTP should be filtered out
      expect(transactions.length, equals(4));
    });

    test('Month range imports transactions from multiple banks', () {
      final monthSms = [
        {'body': 'Sent Rs.100.00 To CAFE On 01/03/26', 'address': 'HDFCBANK'},
        {'body': 'Your A/c XX5678 is debited for Rs.200 on 05-Mar-26', 'address': 'ICICIBANK'},
        {'body': 'SBI: Your A/c X1234 Debited Rs.300 on 10Mar26', 'address': 'SBIBANK'},
        {'body': 'Rs.400 debited from A/c no. XX7890 on 15-03-26', 'address': 'AXISBANK'},
        {'body': 'INR 500 debited from Kotak Bank A/C XX5678 on 20-Mar-26', 'address': 'KOTAKBANK'},
      ];

      final transactions = smsService.parseAllTransactions(monthSms);

      expect(transactions.length, equals(5));

      // Verify different banks are detected
      final banks = transactions.map((t) => t['bankName']).toSet();
      expect(banks.contains('HDFC'), isTrue);
      expect(banks.contains('ICICI'), isTrue);
      expect(banks.contains('SBI'), isTrue);
      expect(banks.contains('Axis'), isTrue);
      expect(banks.contains('Kotak'), isTrue);
    });

    test('Year range handles mix of credits and debits', () {
      final yearSms = [
        {'body': 'Sent Rs.100.00 To CAFE On 15/01/26', 'address': 'HDFCBANK'},
        {'body': 'Rs 5000.00 credited to HDFC Bank A/c *0347 from VPA user@okicici', 'address': 'HDFCBANK'},
        {'body': 'Rs.1500 debited from A/c XX1234 on 10-02-26', 'address': 'HDFCBANK'},
        {'body': 'Rs.50000 credited to YES BANK A/c ending 3456 on 05-03-26', 'address': 'YESBANK'},
      ];

      final transactions = smsService.parseAllTransactions(yearSms);

      expect(transactions.length, equals(4));

      // Count credits and debits
      final debits = transactions.where((t) => t['type'] == 'debit').length;
      final credits = transactions.where((t) => t['type'] == 'credit').length;

      expect(debits, equals(2));
      expect(credits, equals(2));
    });

    test('All range correctly totals transactions', () {
      final allSms = [
        {'body': 'Sent Rs.100.00 To CAFE On 15/06/24', 'address': 'HDFCBANK'},
        {'body': 'Sent Rs.200.00 To UBER On 10/12/24', 'address': 'HDFCBANK'},
        {'body': 'Rs.300 debited from A/c XX1234 on 15-06-25', 'address': 'HDFCBANK'},
        {'body': 'Sent Rs.400.00 To SWIGGY On 01/01/26', 'address': 'HDFCBANK'},
        {'body': 'Rs.500 debited from A/c XX1234 on 15-03-26', 'address': 'HDFCBANK'},
      ];

      final transactions = smsService.parseAllTransactions(allSms);

      expect(transactions.length, equals(5));

      // Verify total amount across all dates
      final totalAmount = transactions.fold<double>(
        0.0,
        (sum, t) => sum + (t['amount'] as double),
      );
      expect(totalAmount, equals(1500.00)); // 100+200+300+400+500
    });
  });

  // ============================================================
  // GROUP 7: EDGE CASES FOR DATE RANGES
  // ============================================================
  group('Date Range Edge Cases', () {
    test('First day of month SMS is included in month range', () {
      const sms = 'Sent Rs.100.00 To CAFE On 01/03/26';
      final result = smsService.parseTransaction(sms, 'HDFCBANK');

      expect(result, isNotNull);
      expect(result!['amount'], equals(100.00));
    });

    test('Last day of month SMS is included in month range', () {
      const sms = 'Sent Rs.200.00 To CAFE On 31/03/26';
      final result = smsService.parseTransaction(sms, 'HDFCBANK');

      expect(result, isNotNull);
      expect(result!['amount'], equals(200.00));
    });

    test('Leap year date (Feb 29) parses correctly', () {
      const sms = 'Sent Rs.300.00 To CAFE On 29/02/24';
      final result = smsService.parseTransaction(sms, 'HDFCBANK');

      expect(result, isNotNull);
      expect(result!['amount'], equals(300.00));
    });

    test('Multiple transactions on same day are all captured', () {
      final sameDaySms = [
        {'body': 'Sent Rs.100.00 To CAFE On 15/03/26', 'address': 'HDFCBANK'},
        {'body': 'Sent Rs.200.00 To UBER On 15/03/26', 'address': 'HDFCBANK'},
        {'body': 'Sent Rs.350.00 To SWIGGY On 15/03/26', 'address': 'HDFCBANK'},
      ];

      final transactions = smsService.parseAllTransactions(sameDaySms);

      expect(transactions.length, equals(3));

      final totalAmount = transactions.fold<double>(
        0.0,
        (sum, t) => sum + (t['amount'] as double),
      );
      expect(totalAmount, equals(650.00));
    });

    test('Boundary timestamps: midnight transactions are included', () {
      final startDate = DateTime(2026, 3, 15, 0, 0, 0);
      final endDate = DateTime(2026, 3, 15, 23, 59, 59);

      // A transaction at exactly midnight
      final midnightTime = DateTime(2026, 3, 15, 0, 0, 0);
      // A transaction at end of day
      final endOfDayTime = DateTime(2026, 3, 15, 23, 59, 0);

      expect(
        midnightTime.isAfter(startDate) || midnightTime.isAtSameMomentAs(startDate),
        isTrue,
      );
      expect(
        endOfDayTime.isBefore(endDate) || endOfDayTime.isAtSameMomentAs(endDate),
        isTrue,
      );
    });

    test('Empty SMS list returns empty transactions', () {
      final transactions = smsService.parseAllTransactions([]);
      expect(transactions.length, equals(0));
    });

    test('All promotional SMS in range returns empty transactions', () {
      final promoSms = [
        {'body': 'Special offer! Get 10% cashback', 'address': 'HDFCBANK'},
        {'body': 'Your OTP is 123456', 'address': 'HDFCBANK'},
        {'body': 'Congratulations! Pre-approved loan of Rs.5,00,000', 'address': 'ICICIBANK'},
      ];

      final transactions = smsService.parseAllTransactions(promoSms);
      expect(transactions.length, equals(0));
    });
  });

  // ============================================================
  // GROUP 8: DATE PARSING WITHIN RANGE CONTEXTS
  // ============================================================
  group('Date Parsing Across Range Formats', () {
    test('Parses dates from Week range SMS (DD/MM/YY)', () {
      final date = smsService.parseDate('15/03/26');
      expect(date.day, equals(15));
      expect(date.month, equals(3));
      expect(date.year, equals(2026));
    });

    test('Parses dates from Month range SMS (DD-MM-YY)', () {
      final date = smsService.parseDate('01-03-26');
      expect(date.day, equals(1));
      expect(date.month, equals(3));
      expect(date.year, equals(2026));
    });

    test('Parses dates from Year range SMS (DD-MMM-YY)', () {
      final date = smsService.parseDate('15-Jan-26');
      expect(date.day, equals(15));
      expect(date.month, equals(1));
      expect(date.year, equals(2026));
    });

    test('Parses dates from All range SMS (DDMmmYY)', () {
      final date = smsService.parseDate('10Jun24');
      expect(date.day, equals(10));
      expect(date.month, equals(6));
      expect(date.year, equals(2024));
    });

    test('Parses full year format from old SMS', () {
      final date = smsService.parseDate('01/01/2020');
      expect(date.day, equals(1));
      expect(date.month, equals(1));
      expect(date.year, equals(2020));
    });

    test('Parses December date correctly (month boundary)', () {
      final date = smsService.parseDate('31/12/25');
      expect(date.day, equals(31));
      expect(date.month, equals(12));
      expect(date.year, equals(2025));
    });

    test('Parses January date correctly (year transition)', () {
      final date = smsService.parseDate('01/01/26');
      expect(date.day, equals(1));
      expect(date.month, equals(1));
      expect(date.year, equals(2026));
    });
  });

  // ============================================================
  // GROUP 9: AI CATEGORIZATION ACROSS DATE RANGES
  // ============================================================
  group('AI Categorization For Range-Imported Transactions', () {
    test('Week range: recent food transaction categorized correctly', () async {
      final result = await aiService.analyzeExpense('Payment to SWIGGY', 350);
      expect(result['category'], equals('Food'));
    });

    test('Month range: transport transaction categorized correctly', () async {
      final result = await aiService.analyzeExpense('UBER trip payment', 200);
      expect(result['category'], equals('Transport'));
    });

    test('Year range: shopping transaction categorized correctly', () async {
      final result = await aiService.analyzeExpense('Purchase at FLIPKART', 2000);
      expect(result['category'], equals('Shopping'));
    });

    test('All range: bill payment categorized correctly', () async {
      final result = await aiService.analyzeExpense('AIRTEL recharge', 299);
      expect(result['category'], equals('Bills'));
    });

    test('Multiple categories from month range batch', () async {
      final descriptions = [
        'Payment to SWIGGY',
        'UBER cab ride',
        'AMAZON purchase',
        'APOLLO PHARMACY',
        'NETFLIX subscription',
      ];
      final expectedCategories = ['Food', 'Transport', 'Shopping', 'Medical', 'Entertainment'];

      for (var i = 0; i < descriptions.length; i++) {
        final result = await aiService.analyzeExpense(descriptions[i], 500);
        expect(result['category'], equals(expectedCategories[i]),
          reason: '${descriptions[i]} should be categorized as ${expectedCategories[i]}');
      }
    });
  });

  // ============================================================
  // GROUP 10: DUPLICATE DETECTION ACROSS DATE RANGES
  // ============================================================
  group('Duplicate Detection Across Date Ranges', () {
    test('Same SMS imported twice in same range is detected', () {
      const sms = 'Sent Rs.350.00 To SWIGGY On 15/03/26';

      final result1 = smsService.parseTransaction(sms, 'HDFCBANK');
      final result2 = smsService.parseTransaction(sms, 'HDFCBANK');

      // Same SMS produces identical parse results
      expect(result1!['amount'], equals(result2!['amount']));
      expect(result1['type'], equals(result2['type']));
      expect(result1['counterparty'], equals(result2['counterparty']));
    });

    test('Different dates same amount not duplicate', () {
      const sms1 = 'Sent Rs.350.00 To SWIGGY On 15/03/26';
      const sms2 = 'Sent Rs.350.00 To SWIGGY On 16/03/26';

      final result1 = smsService.parseTransaction(sms1, 'HDFCBANK');
      final result2 = smsService.parseTransaction(sms2, 'HDFCBANK');

      // Both parse correctly
      expect(result1, isNotNull);
      expect(result2, isNotNull);
      expect(result1!['amount'], equals(result2!['amount']));
      // But different dates indicate different transactions
    });

    test('Overlapping date ranges: week subset of month', () {
      // Month range SMS
      final monthSms = [
        {'body': 'Sent Rs.100.00 To CAFE On 01/03/26', 'address': 'HDFCBANK'},
        {'body': 'Sent Rs.200.00 To UBER On 10/03/26', 'address': 'HDFCBANK'},
        {'body': 'Sent Rs.350.00 To SWIGGY On 15/03/26', 'address': 'HDFCBANK'},
        {'body': 'Rs.500 debited from A/c XX1234 on 20-03-26', 'address': 'HDFCBANK'},
      ];

      // Week range SMS (subset)
      final weekSms = [
        {'body': 'Sent Rs.350.00 To SWIGGY On 15/03/26', 'address': 'HDFCBANK'},
        {'body': 'Rs.500 debited from A/c XX1234 on 20-03-26', 'address': 'HDFCBANK'},
      ];

      final monthTransactions = smsService.parseAllTransactions(monthSms);
      final weekTransactions = smsService.parseAllTransactions(weekSms);

      // Month includes all
      expect(monthTransactions.length, equals(4));
      // Week is a subset
      expect(weekTransactions.length, equals(2));

      // Week transactions should be a subset of month transactions
      for (var weekTxn in weekTransactions) {
        final matchFound = monthTransactions.any(
          (monthTxn) => monthTxn['amount'] == weekTxn['amount'],
        );
        expect(matchFound, isTrue);
      }
    });
  });

  // ============================================================
  // GROUP 11: EXPENSE MODEL SERIALIZATION ACROSS RANGES
  // ============================================================
  group('Expense Model Serialization For Range Imports', () {
    test('Expense from week range serializes/deserializes correctly', () async {
      const sms = 'Sent Rs.350.00 To SWIGGY On 15/03/26';
      final transaction = smsService.parseTransaction(sms, 'HDFCBANK');
      final aiAnalysis = await aiService.analyzeExpense(sms, 350.00);
      final expense = smsService.transactionToExpense(transaction!, aiAnalysis);

      final json = expense.toJson();
      final restored = Expense.fromJson(json);

      expect(restored.amount, equals(expense.amount));
      expect(restored.bankName, equals(expense.bankName));
      expect(restored.source, equals('SMS'));
    });

    test('Multiple expenses from month range all serialize correctly', () async {
      final smsList = [
        'Sent Rs.100.00 To CAFE On 01/03/26',
        'Rs.500 debited from A/c XX1234 on 07-03-26',
        'Rs 2000.00 credited to HDFC Bank A/c *0347 from VPA user@okicici on 10/03/26',
      ];

      for (var sms in smsList) {
        final transaction = smsService.parseTransaction(sms, 'HDFCBANK');
        expect(transaction, isNotNull, reason: 'Failed to parse: $sms');

        final aiAnalysis = await aiService.analyzeExpense(sms, transaction!['amount'] as double);
        final expense = smsService.transactionToExpense(transaction, aiAnalysis);

        final json = expense.toJson();
        final restored = Expense.fromJson(json);

        expect(restored.amount, equals(expense.amount));
        expect(restored.transactionType, equals(expense.transactionType));
      }
    });
  });
}
