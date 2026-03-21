import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expense_tracker_ai/main.dart';
import 'package:expense_tracker_ai/services/storage_service.dart';
import 'package:expense_tracker_ai/services/ai_service.dart';
import 'package:expense_tracker_ai/services/sms_service.dart';
import 'package:expense_tracker_ai/services/category_learning_service.dart';
import 'package:expense_tracker_ai/services/daily_limit_service.dart';
import 'package:expense_tracker_ai/services/streak_service.dart';
import 'package:expense_tracker_ai/services/undo_service.dart';
import 'package:expense_tracker_ai/services/quick_amounts_service.dart';
import 'package:expense_tracker_ai/services/duplicate_detection_service.dart';
import 'package:expense_tracker_ai/services/comparison_service.dart';
import 'package:expense_tracker_ai/services/export_service.dart';
import 'package:expense_tracker_ai/providers/expense_provider.dart';
import 'package:expense_tracker_ai/providers/theme_provider.dart';

/// Helper to pump frames until animations complete (works with flutter_animate)
/// Unlike pumpAndSettle, this doesn't wait for zero pending frames - it just
/// pumps a fixed duration so animations can play out.
Future<void> pumpForDuration(WidgetTester tester, Duration duration) async {
  final end = tester.binding.clock.now().add(duration);
  while (tester.binding.clock.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Helper to build the full app with all providers (mirrors main.dart)
Future<Widget> buildTestApp() async {
  SharedPreferences.setMockInitialValues({});

  final storageService = StorageService();
  await storageService.initialize();

  final categoryLearningService = CategoryLearningService();
  await categoryLearningService.initialize();

  final dailyLimitService = DailyLimitService();
  await dailyLimitService.initialize();

  final streakService = StreakService();
  await streakService.initialize();

  final quickAmountsService = QuickAmountsService();
  await quickAmountsService.initialize();

  final undoService = UndoService();
  final duplicateDetectionService = DuplicateDetectionService();
  final comparisonService = ComparisonService();

  return MultiProvider(
    providers: [
      Provider<StorageService>(create: (_) => storageService),
      Provider<AIService>(create: (_) => AIService()),
      Provider<SMSService>(create: (_) => SMSService()),
      Provider<ExportService>(create: (_) => ExportService()),
      Provider<CategoryLearningService>(create: (_) => categoryLearningService),
      Provider<DailyLimitService>(create: (_) => dailyLimitService),
      Provider<StreakService>(create: (_) => streakService),
      Provider<QuickAmountsService>(create: (_) => quickAmountsService),
      Provider<UndoService>(create: (_) => undoService),
      Provider<DuplicateDetectionService>(create: (_) => duplicateDetectionService),
      Provider<ComparisonService>(create: (_) => comparisonService),
      ChangeNotifierProvider<ThemeProvider>(
        create: (_) => ThemeProvider(),
      ),
      ChangeNotifierProvider<ExpenseProvider>(
        create: (context) => ExpenseProvider(
          context.read<StorageService>(),
          context.read<AIService>(),
          context.read<CategoryLearningService>(),
        ),
      ),
    ],
    child: const MyApp(),
  );
}

/// Navigate from Home to SMS Import screen
Future<void> navigateToSmsImport(WidgetTester tester) async {
  // Wait for home screen to render with animations
  await pumpForDuration(tester, const Duration(seconds: 5));

  // Find and tap the "Import" quick action button
  final importButton = find.text('Import');
  expect(importButton, findsWidgets);

  await tester.tap(importButton.first);
  // Wait for navigation + page animations
  await pumpForDuration(tester, const Duration(seconds: 3));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('SMS Import - Date Range Filters on Emulator', () {
    // ============================================================
    // TEST 1: Navigate to SMS Import Screen
    // ============================================================
    testWidgets('Navigate to SMS Import screen from Home', (tester) async {
      final app = await buildTestApp();
      await tester.pumpWidget(app);
      await navigateToSmsImport(tester);

      // Verify we're on SMS Import screen
      expect(find.text('Import from SMS'), findsOneWidget);
      expect(find.text('Select Date Range'), findsOneWidget);
      expect(find.text('Choose the period to scan for bank transactions'), findsOneWidget);
    });

    // ============================================================
    // TEST 2: Default filter is "Month"
    // ============================================================
    testWidgets('Default date range filter is Month', (tester) async {
      final app = await buildTestApp();
      await tester.pumpWidget(app);
      await navigateToSmsImport(tester);

      // Verify all filter chips are present
      expect(find.text('Month'), findsOneWidget);
      expect(find.text('Week'), findsOneWidget);
      expect(find.text('Year'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);

      // Verify date display shows current month range
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final expectedStart = DateFormat('MMM d').format(startOfMonth);
      final expectedEnd = DateFormat('MMM d, yyyy').format(now);
      final expectedRange = '$expectedStart - $expectedEnd';

      expect(find.text(expectedRange), findsOneWidget);
    });

    // ============================================================
    // TEST 3: Tap "Week" filter
    // ============================================================
    testWidgets('Tap Week filter updates date range to last 7 days', (tester) async {
      final app = await buildTestApp();
      await tester.pumpWidget(app);
      await navigateToSmsImport(tester);

      // Tap "Week"
      await tester.tap(find.text('Week'));
      await pumpForDuration(tester, const Duration(milliseconds: 500));

      // Verify the date range label updated
      final now = DateTime.now();
      final weekAgo = now.subtract(const Duration(days: 7));
      final expectedRange = '${DateFormat('MMM d').format(weekAgo)} - ${DateFormat('MMM d, yyyy').format(now)}';

      expect(find.text(expectedRange), findsOneWidget);
    });

    // ============================================================
    // TEST 4: Tap "Year" filter
    // ============================================================
    testWidgets('Tap Year filter updates date range to January 1st', (tester) async {
      final app = await buildTestApp();
      await tester.pumpWidget(app);
      await navigateToSmsImport(tester);

      // Tap "Year"
      await tester.tap(find.text('Year'));
      await pumpForDuration(tester, const Duration(milliseconds: 500));

      // Verify date range shows Jan 1 - today
      final now = DateTime.now();
      final startOfYear = DateTime(now.year, 1, 1);
      final expectedRange = '${DateFormat('MMM d').format(startOfYear)} - ${DateFormat('MMM d, yyyy').format(now)}';

      expect(find.text(expectedRange), findsOneWidget);
    });

    // ============================================================
    // TEST 5: Tap "All" filter
    // ============================================================
    testWidgets('Tap All filter updates date range from 2020', (tester) async {
      final app = await buildTestApp();
      await tester.pumpWidget(app);
      await navigateToSmsImport(tester);

      // Tap "All"
      await tester.tap(find.text('All'));
      await pumpForDuration(tester, const Duration(milliseconds: 500));

      // Verify date range shows Jan 1, 2020 - today
      final now = DateTime.now();
      final allStart = DateTime(2020, 1, 1);
      final expectedRange = '${DateFormat('MMM d').format(allStart)} - ${DateFormat('MMM d, yyyy').format(now)}';

      expect(find.text(expectedRange), findsOneWidget);
    });

    // ============================================================
    // TEST 6: Cycle through all quick filters
    // ============================================================
    testWidgets('Cycle through all quick filters in sequence', (tester) async {
      final app = await buildTestApp();
      await tester.pumpWidget(app);
      await navigateToSmsImport(tester);

      // Dismiss any SnackBar that might be overlaying filter chips
      // (e.g. from auto-detect SMS returning "No SMS found")
      final snackBarDismiss = find.byType(SnackBar);
      if (snackBarDismiss.evaluate().isNotEmpty) {
        // Tap the SnackBar to dismiss it, or just wait for it to auto-dismiss
        await tester.tap(snackBarDismiss.first, warnIfMissed: false);
        await pumpForDuration(tester, const Duration(seconds: 2));
      }
      // Extra wait to ensure any overlay is gone
      await pumpForDuration(tester, const Duration(seconds: 2));

      final now = DateTime.now();

      // --- Week ---
      await tester.tap(find.text('Week'));
      await pumpForDuration(tester, const Duration(milliseconds: 500));
      final weekStart = now.subtract(const Duration(days: 7));
      expect(
        find.text('${DateFormat('MMM d').format(weekStart)} - ${DateFormat('MMM d, yyyy').format(now)}'),
        findsOneWidget,
      );

      // --- Month ---
      await tester.tap(find.text('Month'));
      await pumpForDuration(tester, const Duration(milliseconds: 500));
      final monthStart = DateTime(now.year, now.month, 1);
      expect(
        find.text('${DateFormat('MMM d').format(monthStart)} - ${DateFormat('MMM d, yyyy').format(now)}'),
        findsOneWidget,
      );

      // --- Year ---
      await tester.tap(find.text('Year'));
      await pumpForDuration(tester, const Duration(milliseconds: 500));
      final yearStart = DateTime(now.year, 1, 1);
      expect(
        find.text('${DateFormat('MMM d').format(yearStart)} - ${DateFormat('MMM d, yyyy').format(now)}'),
        findsOneWidget,
      );

      // --- All ---
      await tester.tap(find.text('All'));
      await pumpForDuration(tester, const Duration(milliseconds: 500));
      final allStart = DateTime(2020, 1, 1);
      expect(
        find.text('${DateFormat('MMM d').format(allStart)} - ${DateFormat('MMM d, yyyy').format(now)}'),
        findsOneWidget,
      );

      // --- Back to Week ---
      await tester.tap(find.text('Week'));
      await pumpForDuration(tester, const Duration(milliseconds: 500));
      expect(
        find.text('${DateFormat('MMM d').format(weekStart)} - ${DateFormat('MMM d, yyyy').format(now)}'),
        findsOneWidget,
      );
    });

    // ============================================================
    // TEST 7: Import button is present and enabled
    // ============================================================
    testWidgets('Import Transactions button is present and enabled', (tester) async {
      final app = await buildTestApp();
      await tester.pumpWidget(app);
      await navigateToSmsImport(tester);

      // Verify "Import Transactions" button exists
      expect(find.text('Import Transactions'), findsOneWidget);

      // The button should be wrapped in an ElevatedButton
      final elevatedButton = find.byType(ElevatedButton);
      expect(elevatedButton, findsOneWidget);

      // Button should be enabled (onPressed not null)
      final button = tester.widget<ElevatedButton>(elevatedButton);
      expect(button.onPressed, isNotNull);
    });

    // ============================================================
    // TEST 8: Supported banks section is visible
    // ============================================================
    testWidgets('Supported banks section is visible', (tester) async {
      final app = await buildTestApp();
      await tester.pumpWidget(app);
      await navigateToSmsImport(tester);

      // Scroll down to make sure the banks section is visible
      await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -200));
      await pumpForDuration(tester, const Duration(milliseconds: 500));

      // Verify supported banks section
      expect(find.text('Supported Banks'), findsOneWidget);
      expect(find.text('HDFC'), findsOneWidget);
      expect(find.text('ICICI'), findsOneWidget);
      expect(find.text('SBI'), findsOneWidget);
    });

    // ============================================================
    // TEST 9: "How it works" section is visible
    // ============================================================
    testWidgets('How it works section is visible', (tester) async {
      final app = await buildTestApp();
      await tester.pumpWidget(app);
      await navigateToSmsImport(tester);

      // Verify info section
      expect(find.text('How it works'), findsOneWidget);
      expect(find.text('Scans SMS from all banks'), findsOneWidget);
      expect(find.text('Detects credits & debits'), findsOneWidget);
      expect(find.text('Groups by account number'), findsOneWidget);
      expect(find.text('Auto-categorizes transactions'), findsOneWidget);
    });

    // ============================================================
    // TEST 10: Custom date picker opens
    // ============================================================
    testWidgets('Custom date picker icon opens date range picker', (tester) async {
      final app = await buildTestApp();
      await tester.pumpWidget(app);
      await navigateToSmsImport(tester);

      // Find and tap the custom date range picker icon
      final dateRangeIcon = find.byIcon(Icons.date_range);
      expect(dateRangeIcon, findsOneWidget);

      await tester.tap(dateRangeIcon);
      await pumpForDuration(tester, const Duration(seconds: 2));

      // The date range picker dialog should appear
      // Material DateRangePicker button text varies by Flutter version:
      // Could be "SAVE"/"CANCEL" or "Save"/"Cancel" or the dialog itself
      final hasSaveUpper = find.text('SAVE').evaluate().isNotEmpty;
      final hasSaveLower = find.text('Save').evaluate().isNotEmpty;
      final hasCancelUpper = find.text('CANCEL').evaluate().isNotEmpty;
      final hasCancelLower = find.text('Cancel').evaluate().isNotEmpty;
      // Also check for DateRangePickerDialog widget or InputDatePickerFormField
      final hasDatePickerDialog = find.byType(DateRangePickerDialog).evaluate().isNotEmpty;
      expect(
        hasSaveUpper || hasSaveLower || hasCancelUpper || hasCancelLower || hasDatePickerDialog,
        isTrue,
        reason: 'Date range picker dialog should be open',
      );
    });

    // ============================================================
    // TEST 11: Cancel custom date picker keeps original range
    // ============================================================
    testWidgets('Cancel date picker keeps original Month range', (tester) async {
      final app = await buildTestApp();
      await tester.pumpWidget(app);
      await navigateToSmsImport(tester);

      // Record current default Month range
      final now = DateTime.now();
      final monthStart = DateTime(now.year, now.month, 1);
      final expectedRange = '${DateFormat('MMM d').format(monthStart)} - ${DateFormat('MMM d, yyyy').format(now)}';
      expect(find.text(expectedRange), findsOneWidget);

      // Open custom date picker
      await tester.tap(find.byIcon(Icons.date_range));
      await pumpForDuration(tester, const Duration(seconds: 2));

      // Cancel the dialog - try different button text variants
      final cancelUpper = find.text('CANCEL');
      final cancelLower = find.text('Cancel');
      if (cancelUpper.evaluate().isNotEmpty) {
        await tester.tap(cancelUpper);
      } else if (cancelLower.evaluate().isNotEmpty) {
        await tester.tap(cancelLower);
      } else {
        // Fallback: tap outside dialog or press back to dismiss
        await tester.tapAt(const Offset(10, 10));
      }
      await pumpForDuration(tester, const Duration(seconds: 1));

      // Date range should remain unchanged
      expect(find.text(expectedRange), findsOneWidget);
    });

    // ============================================================
    // TEST 12: Navigate back from SMS Import
    // ============================================================
    testWidgets('Back button returns to Home screen', (tester) async {
      final app = await buildTestApp();
      await tester.pumpWidget(app);
      await navigateToSmsImport(tester);

      // Verify we're on SMS Import
      expect(find.text('Import from SMS'), findsOneWidget);

      // Tap back button
      await tester.tap(find.byIcon(Icons.arrow_back_ios));
      await pumpForDuration(tester, const Duration(seconds: 3));

      // Should be back on home - verify by checking for home screen elements
      // (checking findsNothing for 'Import from SMS' is unreliable as it may
      // also appear in drawer or other home screen elements)
      expect(find.text('Select Date Range'), findsNothing);
      expect(find.text('Choose the period to scan for bank transactions'), findsNothing);
    });

    // ============================================================
    // TEST 13: Wider range shows different start date
    // ============================================================
    testWidgets('Month range is wider than Week range', (tester) async {
      final app = await buildTestApp();
      await tester.pumpWidget(app);
      await navigateToSmsImport(tester);

      final now = DateTime.now();
      final weekStart = now.subtract(const Duration(days: 7));
      final monthStart = DateTime(now.year, now.month, 1);

      // Select Week
      await tester.tap(find.text('Week'));
      await pumpForDuration(tester, const Duration(milliseconds: 500));
      final weekRange = '${DateFormat('MMM d').format(weekStart)} - ${DateFormat('MMM d, yyyy').format(now)}';
      expect(find.text(weekRange), findsOneWidget);

      // Select Month
      await tester.tap(find.text('Month'));
      await pumpForDuration(tester, const Duration(milliseconds: 500));
      final monthRange = '${DateFormat('MMM d').format(monthStart)} - ${DateFormat('MMM d, yyyy').format(now)}';
      expect(find.text(monthRange), findsOneWidget);

      // Verify Month starts on or before Week
      expect(
        monthStart.isBefore(weekStart) || monthStart.isAtSameMomentAs(weekStart),
        isTrue,
      );
    });

    // ============================================================
    // TEST 14: Import button stays enabled across all filters
    // ============================================================
    testWidgets('Import button enabled across all filter selections', (tester) async {
      final app = await buildTestApp();
      await tester.pumpWidget(app);
      await navigateToSmsImport(tester);

      for (final filter in ['Week', 'Month', 'Year', 'All']) {
        await tester.tap(find.text(filter));
        await pumpForDuration(tester, const Duration(milliseconds: 500));

        // Verify Import button is still there and enabled
        expect(find.text('Import Transactions'), findsOneWidget);
        final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
        expect(
          button.onPressed,
          isNotNull,
          reason: 'Import button should be enabled for "$filter" filter',
        );
      }
    });
  });
}
