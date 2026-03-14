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
  // GROUP 1: HDFC BANK SMS PARSING
  // ============================================================
  group('HDFC Bank SMS Parsing', () {
    test('HDFC multiline debit SMS (Sent Rs format)', () {
      const sms = '''Sent Rs.160.00
From HDFC Bank A/C *0347
To ANAS ANWAR
On 13/03/26''';
      
      final result = smsService.parseTransaction(sms, 'HDFCBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('debit'));
      expect(result['amount'], equals(160.00));
      expect(result['bankName'], equals('HDFC'));
      expect(result['counterparty'], equals('ANAS ANWAR'));
    });

    test('HDFC single line debit SMS', () {
      const sms = 'Sent Rs.500.00 To IRANI DUM TEA On 13/03/26';
      
      final result = smsService.parseTransaction(sms, 'HDFCBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('debit'));
      expect(result['amount'], equals(500.00));
    });

    test('HDFC credit SMS', () {
      const sms = 'Rs 5000.00 credited to HDFC Bank A/c *0347 from VPA user@okicici on 13/03/26';
      
      final result = smsService.parseTransaction(sms, 'HDFCBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('credit'));
      expect(result['amount'], equals(5000.00));
      expect(result['accountNumber'], contains('0347'));
    });

    test('HDFC debited format SMS', () {
      const sms = 'Rs 2,500.00 debited from HDFC Bank a/c **0347 on 13-03-26. Avl bal: Rs 50,000.00';
      
      final result = smsService.parseTransaction(sms, 'HDFCBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('debit'));
      expect(result['amount'], equals(2500.00));
    });

    test('HDFC purchase SMS', () {
      const sms = 'Alert! Your HDFC Bank Credit Card ending 9876 was used for purchase of Rs.1,234.00 at AMAZON on 13-03-26';
      
      final result = smsService.parseTransaction(sms, 'HDFCBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('debit'));
      expect(result['amount'], equals(1234.00));
    });
  });

  // ============================================================
  // GROUP 2: ICICI BANK SMS PARSING
  // ============================================================
  group('ICICI Bank SMS Parsing', () {
    test('ICICI debit SMS (A/c XX format)', () {
      const sms = 'Your A/c XX5678 is debited for Rs.100 on 13-Mar-26. VPA: merchant@icici';
      
      final result = smsService.parseTransaction(sms, 'ICICIBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('debit'));
      expect(result['amount'], equals(100.00));
      expect(result['bankName'], equals('ICICI'));
      expect(result['accountNumber'], contains('5678'));
    });

    test('ICICI debit to merchant', () {
      const sms = 'ICICI Bank Acct XX891 debited Rs 500.00 on 13-03-26; to IRANI DUM TEA';
      
      final result = smsService.parseTransaction(sms, 'ICICIBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('debit'));
      expect(result['amount'], equals(500.00));
    });

    test('ICICI credit SMS', () {
      const sms = 'Dear Customer, Rs.5000 is credited to your Acct XX891 on 13-Mar-26 by NEFT';
      
      final result = smsService.parseTransaction(sms, 'ICICIBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('credit'));
      expect(result['amount'], equals(5000.00));
    });

    test('ICICI payment SMS', () {
      const sms = 'Payment of Rs.750 from ICICI Bank A/c XX4321 on 13-03-26 to UBER TRIP';
      
      final result = smsService.parseTransaction(sms, 'ICICIBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('debit'));
      expect(result['amount'], equals(750.00));
    });
  });

  // ============================================================
  // GROUP 3: SBI BANK SMS PARSING
  // ============================================================
  group('SBI Bank SMS Parsing', () {
    test('SBI debit SMS', () {
      const sms = 'SBI: Your A/c X1234 Debited Rs.100 on 13Mar26 Ref No 123456789012';
      
      final result = smsService.parseTransaction(sms, 'SBIBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('debit'));
      expect(result['amount'], equals(100.00));
      expect(result['bankName'], equals('SBI'));
    });

    test('SBI debit card usage', () {
      const sms = 'Your SBI Debit Card ending 9876 used at AMAZON for Rs.1500 on 13-03-26';
      
      final result = smsService.parseTransaction(sms, 'SBIBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('debit'));
      expect(result['amount'], equals(1500.00));
    });

    test('SBI credit NEFT', () {
      const sms = 'SBI: Rs.10000 credited to your A/c X1234 on 13Mar26 by NEFT-EMPLOYER';
      
      final result = smsService.parseTransaction(sms, 'SBIBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('credit'));
      expect(result['amount'], equals(10000.00));
    });

    test('SBI ATM withdrawal', () {
      const sms = 'SBI: Rs.5000 withdrawn from your A/c X1234 at ATM on 13Mar26. Avl Bal Rs.25000';
      
      final result = smsService.parseTransaction(sms, 'SBIBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('debit'));
      expect(result['amount'], equals(5000.00));
    });
  });

  // ============================================================
  // GROUP 4: AXIS BANK SMS PARSING
  // ============================================================
  group('Axis Bank SMS Parsing', () {
    test('Axis debit SMS', () {
      const sms = 'Rs.1200 debited from A/c no. XX7890 on 13-03-26. Info: UPI/123456/User@axis';
      
      final result = smsService.parseTransaction(sms, 'AXISBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('debit'));
      expect(result['amount'], equals(1200.00));
      expect(result['bankName'], equals('Axis'));
    });

    test('Axis credit SMS', () {
      const sms = 'Rs.5000 credited to A/c no. XX7890. Avl Bal: Rs.25000';
      
      final result = smsService.parseTransaction(sms, 'AXISBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('credit'));
      expect(result['amount'], equals(5000.00));
    });

    test('Axis spent SMS', () {
      const sms = 'You spent Rs.350 at SWIGGY using Axis Bank Card ending 4567 on 13-03-26';
      
      final result = smsService.parseTransaction(sms, 'AXISBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('debit'));
      expect(result['amount'], equals(350.00));
    });
  });

  // ============================================================
  // GROUP 5: KOTAK BANK SMS PARSING
  // ============================================================
  group('Kotak Bank SMS Parsing', () {
    test('Kotak debit SMS (INR format)', () {
      const sms = 'INR 1,500 debited from Kotak Bank A/C XX5678 on 13-Mar-26. UPI Ref: 123456789012';
      
      final result = smsService.parseTransaction(sms, 'KOTAKBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('debit'));
      expect(result['amount'], equals(1500.00));
      expect(result['bankName'], equals('Kotak'));
    });

    test('Kotak credit SMS', () {
      const sms = 'INR 10,000 credited to Kotak Bank A/C XX5678 from VPA xyz@kotak on 13-03-26';
      
      final result = smsService.parseTransaction(sms, 'KOTAKBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('credit'));
      expect(result['amount'], equals(10000.00));
    });

    test('Kotak Rs format', () {
      const sms = 'Rs.2500 debited from Kotak Bank A/C XX1234 on 13-03-26 to APOLLO PHARMACY';
      
      final result = smsService.parseTransaction(sms, 'KOTAKBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('debit'));
      expect(result['amount'], equals(2500.00));
    });
  });

  // ============================================================
  // GROUP 6: PNB BANK SMS PARSING
  // ============================================================
  group('PNB Bank SMS Parsing', () {
    test('PNB debit SMS', () {
      const sms = 'Your PNB A/c XX2001 debited by Rs.800 on 13Mar26. Bal Rs.5000';
      
      final result = smsService.parseTransaction(sms, 'PNBBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('debit'));
      expect(result['amount'], equals(800.00));
      expect(result['bankName'], equals('PNB'));
    });

    test('PNB has been debited format', () {
      const sms = 'Dear Customer, Rs.500 has been debited from your PNB Account XX2001 on 13-03-26';
      
      final result = smsService.parseTransaction(sms, 'PNBBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('debit'));
      expect(result['amount'], equals(500.00));
    });

    test('PNB credit NEFT', () {
      const sms = 'Rs.15000 credited to your PNB A/c XX2001 by NEFT/RTGS on 13-03-26';
      
      final result = smsService.parseTransaction(sms, 'PNBBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('credit'));
      expect(result['amount'], equals(15000.00));
    });
  });

  // ============================================================
  // GROUP 7: BOB BANK SMS PARSING
  // ============================================================
  group('BOB Bank SMS Parsing', () {
    test('BOB debit SMS', () {
      const sms = 'Dear Customer, Rs.1500 debited from your BOB A/c XX4567 on 13/03/26';
      
      final result = smsService.parseTransaction(sms, 'BOBBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('debit'));
      expect(result['amount'], equals(1500.00));
      expect(result['bankName'], equals('BOB'));
    });

    test('BOB credit SMS', () {
      const sms = 'Rs.25000 credited to your BOB A/c XX4567. Avl bal Rs.50000';
      
      final result = smsService.parseTransaction(sms, 'BOBBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('credit'));
      expect(result['amount'], equals(25000.00));
    });
  });

  // ============================================================
  // GROUP 8: YES BANK SMS PARSING
  // ============================================================
  group('Yes Bank SMS Parsing', () {
    test('Yes Bank debit SMS', () {
      const sms = 'Rs.2000 debited from YES BANK A/c ending 3456 on 13-03-26';
      
      final result = smsService.parseTransaction(sms, 'YESBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('debit'));
      expect(result['amount'], equals(2000.00));
      expect(result['bankName'], equals('Yes Bank'));
    });

    test('Yes Bank credit SMS', () {
      const sms = 'Rs.50000 credited to YES BANK A/c ending 3456 on 13-03-26';
      
      final result = smsService.parseTransaction(sms, 'YESBANK');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('credit'));
      expect(result['amount'], equals(50000.00));
    });
  });

  // ============================================================
  // GROUP 9: INDUSIND BANK SMS PARSING
  // ============================================================
  group('IndusInd Bank SMS Parsing', () {
    test('IndusInd debit SMS', () {
      const sms = 'IndusInd Bank: Rs.3500 debited from A/c XX8901 on 13/03/26';
      
      final result = smsService.parseTransaction(sms, 'INDUSIND');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('debit'));
      expect(result['amount'], equals(3500.00));
      expect(result['bankName'], equals('IndusInd'));
    });

    test('IndusInd credit SMS', () {
      const sms = 'Rs.100000 credited to your IndusInd A/c XX8901 on 13-03-26';
      
      final result = smsService.parseTransaction(sms, 'INDUSIND');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('credit'));
      expect(result['amount'], equals(100000.00));
    });
  });

  // ============================================================
  // GROUP 10: IDFC FIRST BANK SMS PARSING
  // ============================================================
  group('IDFC First Bank SMS Parsing', () {
    test('IDFC First debit SMS', () {
      const sms = 'Rs.1800 debited from IDFC FIRST Bank A/c XX2345 on 13-Mar-26';
      
      final result = smsService.parseTransaction(sms, 'IDFCFIRST');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('debit'));
      expect(result['amount'], equals(1800.00));
      expect(result['bankName'], equals('IDFC First'));
    });

    test('IDFC First credit SMS', () {
      const sms = 'Rs.75000 credited to IDFC FIRST Bank A/c XX2345 by NEFT';
      
      final result = smsService.parseTransaction(sms, 'IDFCFIRST');
      
      expect(result, isNotNull);
      expect(result!['type'], equals('credit'));
      expect(result['amount'], equals(75000.00));
    });
  });

  // ============================================================
  // GROUP 11: AUTO-CATEGORIZATION TESTS
  // ============================================================
  group('Auto-Categorization', () {
    test('Categorizes IRANI DUM TEA as Food', () async {
      final result = await aiService.analyzeExpense('Payment to IRANI DUM TEA', 50);
      
      expect(result['category'], equals('Food'));
    });

    test('Categorizes UBER TRIP as Transport', () async {
      final result = await aiService.analyzeExpense('Payment to UBER TRIP', 150);
      
      expect(result['category'], equals('Transport'));
    });

    test('Categorizes AMAZON as Shopping', () async {
      final result = await aiService.analyzeExpense('Purchase at AMAZON', 1500);
      
      expect(result['category'], equals('Shopping'));
    });

    test('Categorizes APOLLO PHARMACY as Medical', () async {
      final result = await aiService.analyzeExpense('Payment to APOLLO PHARMACY', 350);
      
      expect(result['category'], equals('Medical'));
    });

    test('Categorizes SWIGGY as Food', () async {
      final result = await aiService.analyzeExpense('Order from SWIGGY', 400);
      
      expect(result['category'], equals('Food'));
    });

    test('Categorizes ZOMATO as Food', () async {
      final result = await aiService.analyzeExpense('Payment to ZOMATO', 350);
      
      expect(result['category'], equals('Food'));
    });

    test('Categorizes OLA as Transport', () async {
      final result = await aiService.analyzeExpense('OLA cab ride', 200);
      
      expect(result['category'], equals('Transport'));
    });

    test('Categorizes RAPIDO as Transport', () async {
      final result = await aiService.analyzeExpense('RAPIDO bike taxi', 50);
      
      expect(result['category'], equals('Transport'));
    });

    test('Categorizes NETFLIX as Entertainment', () async {
      final result = await aiService.analyzeExpense('NETFLIX subscription', 499);
      
      expect(result['category'], equals('Entertainment'));
    });

    test('Categorizes AIRTEL as Bills', () async {
      final result = await aiService.analyzeExpense('AIRTEL recharge', 299);
      
      expect(result['category'], equals('Bills'));
    });

    test('Categorizes FLIPKART as Shopping', () async {
      final result = await aiService.analyzeExpense('Order from FLIPKART', 2000);
      
      expect(result['category'], equals('Shopping'));
    });

    test('Categorizes BIGBASKET as Shopping', () async {
      final result = await aiService.analyzeExpense('BIGBASKET grocery order', 1500);
      
      expect(result['category'], equals('Shopping'));
    });

    test('Categorizes Hospital as Medical', () async {
      final result = await aiService.analyzeExpense('FORTIS HOSPITAL payment', 5000);
      
      expect(result['category'], equals('Medical'));
    });

    test('Categorizes Cafe as Food', () async {
      final result = await aiService.analyzeExpense('Payment at CAFE COFFEE DAY', 250);
      
      expect(result['category'], equals('Food'));
    });

    test('Categorizes Petrol as Transport', () async {
      final result = await aiService.analyzeExpense('HP PETROL pump', 2000);
      
      expect(result['category'], equals('Transport'));
    });

    test('Categorizes electricity as Bills', () async {
      final result = await aiService.analyzeExpense('TATA POWER electricity bill', 1500);
      
      expect(result['category'], equals('Bills'));
    });

    test('Categorizes UDEMY as Education', () async {
      final result = await aiService.analyzeExpense('UDEMY course purchase', 399);
      
      expect(result['category'], equals('Education'));
    });

    test('Categorizes gym as Entertainment', () async {
      final result = await aiService.analyzeExpense('CULT FIT gym subscription', 999);
      
      expect(result['category'], equals('Entertainment'));
    });
  });

  // ============================================================
  // GROUP 12: PERSON NAME CATEGORIZATION (TRANSFER)
  // ============================================================
  group('Person Name to Transfer Category', () {
    test('SMS service detects person name for transfer', () {
      // Test the _looksLikePersonName logic indirectly through _detectCategoryFromName
      // Since these are private, we test through the full flow
      
      const sms = '''Sent Rs.500.00
From HDFC Bank A/C *0347
To ANAS ANWAR
On 13/03/26''';
      
      final result = smsService.parseTransaction(sms, 'HDFCBANK');
      expect(result, isNotNull);
      expect(result!['counterparty'], equals('ANAS ANWAR'));
    });
    
    test('AI service handles small amount person-to-person as Transfer', () async {
      // Small amounts to person names should be categorized as Transfer
      final result = await aiService.analyzeExpense('Sent to MOHAMMAD SHAHRUKH', 50);
      
      expect(result['category'], equals('Transfer'));
    });
  });

  // ============================================================
  // GROUP 13: DUPLICATE DETECTION TESTS
  // ============================================================
  group('Duplicate Detection', () {
    test('Same SMS generates same transaction details', () {
      const sms = '''Sent Rs.160.00
From HDFC Bank A/C *0347
To ANAS ANWAR
On 13/03/26''';
      
      final result1 = smsService.parseTransaction(sms, 'HDFCBANK');
      final result2 = smsService.parseTransaction(sms, 'HDFCBANK');
      
      expect(result1!['amount'], equals(result2!['amount']));
      expect(result1['type'], equals(result2['type']));
      expect(result1['counterparty'], equals(result2['counterparty']));
    });

    test('Different amounts are not duplicates', () {
      const sms1 = 'Sent Rs.160.00 To ANAS ANWAR On 13/03/26';
      const sms2 = 'Sent Rs.260.00 To ANAS ANWAR On 13/03/26';
      
      final result1 = smsService.parseTransaction(sms1, 'HDFCBANK');
      final result2 = smsService.parseTransaction(sms2, 'HDFCBANK');
      
      expect(result1!['amount'], isNot(equals(result2!['amount'])));
    });

    test('Same amount different recipients are not duplicates', () {
      const sms1 = 'Sent Rs.500.00 To ANAS ANWAR On 13/03/26';
      const sms2 = 'Sent Rs.500.00 To SWIGGY On 13/03/26';
      
      final result1 = smsService.parseTransaction(sms1, 'HDFCBANK');
      final result2 = smsService.parseTransaction(sms2, 'HDFCBANK');
      
      expect(result1!['counterparty'], isNot(equals(result2!['counterparty'])));
    });

    test('Transaction with UPI ref can be identified', () {
      const sms = 'Rs.1000 debited from A/c XX1234 on 13-03-26. UPI Ref: 309123456789';
      
      final result = smsService.parseTransaction(sms, 'HDFCBANK');
      
      expect(result, isNotNull);
      expect(result!['refId'], isNotNull);
    });
  });

  // ============================================================
  // GROUP 14: EXPENSE MODEL CONVERSION TESTS
  // ============================================================
  group('Expense Model Conversion', () {
    test('Transaction converts to Expense correctly', () async {
      const sms = '''Sent Rs.160.00
From HDFC Bank A/C *0347
To ANAS ANWAR
On 13/03/26''';
      
      final transaction = smsService.parseTransaction(sms, 'HDFCBANK');
      final aiAnalysis = await aiService.analyzeExpense(sms, 160.00);
      
      final expense = smsService.transactionToExpense(transaction!, aiAnalysis);
      
      expect(expense.amount, equals(160.00));
      expect(expense.bankName, equals('HDFC'));
      expect(expense.transactionType, equals(TransactionType.debit));
      expect(expense.source, equals('SMS'));
    });

    test('Credit transaction converts correctly', () async {
      const sms = 'Rs 5000.00 credited to HDFC Bank A/c *0347 from VPA user@okicici';
      
      final transaction = smsService.parseTransaction(sms, 'HDFCBANK');
      final aiAnalysis = await aiService.analyzeExpense(sms, 5000.00);
      
      final expense = smsService.transactionToExpense(transaction!, aiAnalysis);
      
      expect(expense.amount, equals(5000.00));
      expect(expense.transactionType, equals(TransactionType.credit));
      expect(expense.isCredit, isTrue);
    });

    test('Expense JSON serialization works', () async {
      const sms = 'Rs.1000 debited from HDFC Bank a/c **0347 on 13-03-26';
      
      final transaction = smsService.parseTransaction(sms, 'HDFCBANK');
      final aiAnalysis = await aiService.analyzeExpense(sms, 1000.00);
      final expense = smsService.transactionToExpense(transaction!, aiAnalysis);
      
      final json = expense.toJson();
      final restored = Expense.fromJson(json);
      
      expect(restored.amount, equals(expense.amount));
      expect(restored.bankName, equals(expense.bankName));
      expect(restored.transactionType, equals(expense.transactionType));
    });
  });

  // ============================================================
  // GROUP 15: DATE PARSING TESTS
  // ============================================================
  group('Date Parsing', () {
    test('Parses DD/MM/YY format', () {
      final date = smsService.parseDate('13/03/26');
      
      expect(date.day, equals(13));
      expect(date.month, equals(3));
      expect(date.year, equals(2026));
    });

    test('Parses DD-MM-YY format', () {
      final date = smsService.parseDate('13-03-26');
      
      expect(date.day, equals(13));
      expect(date.month, equals(3));
      expect(date.year, equals(2026));
    });

    test('Parses DD-MMM-YY format', () {
      final date = smsService.parseDate('13-Mar-26');
      
      expect(date.day, equals(13));
      expect(date.month, equals(3));
      expect(date.year, equals(2026));
    });

    test('Parses DDMmmYY format (no separator)', () {
      final date = smsService.parseDate('13Mar26');
      
      expect(date.day, equals(13));
      expect(date.month, equals(3));
      expect(date.year, equals(2026));
    });

    test('Parses full year format', () {
      final date = smsService.parseDate('13/03/2026');
      
      expect(date.day, equals(13));
      expect(date.month, equals(3));
      expect(date.year, equals(2026));
    });
  });

  // ============================================================
  // GROUP 16: BANK DETECTION TESTS
  // ============================================================
  group('Bank Detection', () {
    test('Detects HDFC from sender', () {
      final bank = smsService.extractBankFromSender('HDFCBANK');
      expect(bank, equals('HDFC'));
    });

    test('Detects ICICI from sender', () {
      final bank = smsService.extractBankFromSender('ICICIBANK');
      expect(bank, equals('ICICI'));
    });

    test('Detects SBI from sender', () {
      final bank = smsService.extractBankFromSender('SBIBANK');
      expect(bank, equals('SBI'));
    });

    test('Detects bank from body when sender unknown', () {
      final bank = smsService.extractBankFromBody('Rs.100 debited from HDFC Bank A/c');
      expect(bank, equals('HDFC'));
    });

    test('Detects IDFC First from body', () {
      final bank = smsService.extractBankFromBody('IDFC FIRST Bank transaction');
      expect(bank, equals('IDFC First'));
    });
  });

  // ============================================================
  // GROUP 17: ACCOUNT NUMBER EXTRACTION TESTS
  // ============================================================
  group('Account Number Extraction', () {
    test('Extracts A/C *0347 format', () {
      final account = smsService.extractAccountNumber('From HDFC Bank A/C *0347');
      expect(account, contains('0347'));
    });

    test('Extracts A/c XX891 format', () {
      final account = smsService.extractAccountNumber('Your A/c XX891 is debited');
      expect(account, contains('891'));
    });

    test('Extracts ending 1234 format', () {
      final account = smsService.extractAccountNumber('A/c ending 1234');
      expect(account, contains('1234'));
    });

    test('Extracts card ending format', () {
      final account = smsService.extractAccountNumber('Card ending 5678 used');
      expect(account, contains('5678'));
    });
  });

  // ============================================================
  // GROUP 18: PROMOTIONAL MESSAGE FILTERING
  // ============================================================
  group('Promotional Message Filtering', () {
    test('Filters OTP messages', () {
      const sms = 'Your OTP is 123456. Do not share with anyone.';
      final result = smsService.parseTransaction(sms, 'HDFCBANK');
      expect(result, isNull);
    });

    test('Filters offer messages', () {
      const sms = 'Special offer! Get 10% cashback on your next transaction.';
      final result = smsService.parseTransaction(sms, 'HDFCBANK');
      expect(result, isNull);
    });

    test('Filters loan messages', () {
      const sms = 'Congratulations! You are pre-approved for a personal loan of Rs.5,00,000';
      final result = smsService.parseTransaction(sms, 'HDFCBANK');
      expect(result, isNull);
    });

    test('Filters KYC update messages', () {
      const sms = 'Please update your KYC to continue using banking services. Click here';
      final result = smsService.parseTransaction(sms, 'HDFCBANK');
      expect(result, isNull);
    });
  });

  // ============================================================
  // GROUP 19: EDGE CASES
  // ============================================================
  group('Edge Cases', () {
    test('Handles amount with comma', () {
      const sms = 'Rs.1,50,000 debited from A/c XX1234 on 13-03-26';
      final result = smsService.parseTransaction(sms, 'HDFCBANK');
      
      expect(result, isNotNull);
      expect(result!['amount'], equals(150000.00));
    });

    test('Handles INR prefix', () {
      const sms = 'INR 5000 debited from Kotak A/C XX1234 on 13-03-26';
      final result = smsService.parseTransaction(sms, 'KOTAKBANK');
      
      expect(result, isNotNull);
      expect(result!['amount'], equals(5000.00));
    });

    test('Handles decimal amounts', () {
      const sms = 'Rs.99.50 debited from A/c XX1234 on 13-03-26';
      final result = smsService.parseTransaction(sms, 'HDFCBANK');
      
      expect(result, isNotNull);
      expect(result!['amount'], equals(99.50));
    });

    test('Handles multiline SMS with newlines', () {
      const sms = 'HDFC Bank Alert:\nRs.500 debited\nfrom A/c XX1234\non 13-03-26';
      final result = smsService.parseTransaction(sms, 'HDFCBANK');
      
      expect(result, isNotNull);
      expect(result!['amount'], equals(500.00));
    });

    test('Returns null for non-transaction SMS', () {
      const sms = 'Thank you for banking with HDFC. Have a nice day!';
      final result = smsService.parseTransaction(sms, 'HDFCBANK');
      
      expect(result, isNull);
    });

    test('Handles zero amount gracefully', () {
      const sms = 'Rs.0.00 debited from A/c XX1234';
      final result = smsService.parseTransaction(sms, 'HDFCBANK');
      
      // Should return null for zero amounts
      expect(result, isNull);
    });
  });

  // ============================================================
  // GROUP 20: AI SERVICE REPORT GENERATION
  // ============================================================
  group('AI Service Report Generation', () {
    test('Generates report for empty expenses', () async {
      final report = await aiService.generateReport([], 'monthly');
      
      expect(report['summary'], contains('No expenses'));
      expect(report['wellness_score'], equals(50));
    });

    test('Generates report with category breakdown', () async {
      final expenses = [
        {'amount': 500.0, 'category': 'Food'},
        {'amount': 200.0, 'category': 'Food'},
        {'amount': 1000.0, 'category': 'Shopping'},
        {'amount': 300.0, 'category': 'Transport'},
      ];
      
      final report = await aiService.generateReport(expenses, 'monthly');
      
      expect(report['category_breakdown'], isNotEmpty);
      expect(report['category_breakdown']['Food'], equals(700.0));
      expect(report['category_breakdown']['Shopping'], equals(1000.0));
    });

    test('Wellness score increases with good tracking', () async {
      // 10+ expenses should give bonus score
      final expenses = <Map<String, dynamic>>[];
      for (var i = 0; i < 12; i++) {
        expenses.add({'amount': 100.0, 'category': 'Food'});
      }
      
      final report = await aiService.generateReport(expenses, 'monthly');
      
      expect(report['wellness_score'], greaterThan(70));
    });
  });

  // ============================================================
  // GROUP 21: FULL INTEGRATION TESTS
  // ============================================================
  group('Full Integration Tests', () {
    test('Full flow: Parse SMS → Analyze → Create Expense', () async {
      const sms = '''Sent Rs.350.00
From HDFC Bank A/C *0347
To IRANI DUM TEA
On 13/03/26''';
      
      // Step 1: Parse SMS
      final transaction = smsService.parseTransaction(sms, 'HDFCBANK');
      expect(transaction, isNotNull);
      
      // Step 2: AI Analysis
      final aiAnalysis = await aiService.analyzeExpense(
        transaction!['counterparty'] ?? sms, 
        transaction['amount'] as double,
      );
      expect(aiAnalysis['category'], equals('Food'));
      
      // Step 3: Create Expense
      final expense = smsService.transactionToExpense(transaction, aiAnalysis);
      
      // Verify full expense
      expect(expense.amount, equals(350.00));
      expect(expense.category, equals('Food'));
      expect(expense.bankName, equals('HDFC'));
      expect(expense.transactionType, equals(TransactionType.debit));
      expect(expense.description, equals('IRANI DUM TEA'));
    });

    test('Process multiple SMS messages', () {
      final smsList = [
        {'body': 'Sent Rs.100.00 To CAFE On 13/03/26', 'address': 'HDFCBANK'},
        {'body': 'Rs.500 credited to A/c *0347', 'address': 'HDFCBANK'},
        {'body': 'Your OTP is 123456', 'address': 'HDFCBANK'}, // Should be filtered
        {'body': 'Rs.200 debited from A/c XX891', 'address': 'ICICIBANK'},
      ];
      
      final transactions = smsService.parseAllTransactions(smsList);
      
      // Should have 3 valid transactions (OTP filtered)
      expect(transactions.length, equals(3));
    });
  });

  // ============================================================
  // GROUP 22: SUPPORTED BANKS LIST
  // ============================================================
  group('Supported Banks', () {
    test('Has all major Indian banks configured', () {
      final banks = SMSService.supportedBanks;
      
      expect(banks, contains('HDFC'));
      expect(banks, contains('ICICI'));
      expect(banks, contains('SBI'));
      expect(banks, contains('Axis'));
      expect(banks, contains('Kotak'));
      expect(banks, contains('PNB'));
      expect(banks, contains('BOB'));
      expect(banks, contains('Yes Bank'));
      expect(banks, contains('IndusInd'));
      expect(banks, contains('IDFC First'));
    });
  });
}
