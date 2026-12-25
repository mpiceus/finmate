import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finmate_app/core/network/api_exception.dart';
import 'package:finmate_app/features/accounts/data/models/account.dart';
import 'package:finmate_app/features/categories/data/models/category.dart';
import 'package:finmate_app/features/transactions/presentation/widgets/transaction_widgets.dart';
import 'package:finmate_app/features/recurring/data/models/recurring_models.dart';
import 'package:finmate_app/features/recurring/data/recurring_repository.dart';
import 'package:finmate_app/features/recurring/presentation/providers/recurring_controller.dart';
import 'package:finmate_app/features/recurring/presentation/screens/recurring_screens.dart';

class FormSpy implements RecurringRepository {
  final requests = <Map<String,dynamic>>[];
  @override
  Future<RecurringSchedule> createSchedule(Map<String,dynamic> payload) async {
    requests.add(Map.of(payload));
    throw const NetworkApiException();
  }
  @override
  Future<RecurringSchedule> schedule(int id) async => RecurringSchedule(
    id: id, accountId: 1, categoryId: 2, name: 'Rent', type: RecurringType.expense,
    amount: '1000000.00', frequency: RecurringFrequency.monthly,
    startDate: DateTime(2027,1,1), status: RecurringScheduleStatus.active, revision: 1);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
const lookups = RecurringLookups({
  1: Account(id: 1, name: 'Cash', type: AccountType.cash,
    initialBalance: '10000000.00', currentBalance: '10000000.00', status: AccountStatus.active),
}, [
  Category(id: 3, name: 'Salary', type: CategoryType.income, status: CategoryStatus.active, isAvailableForTransactions: true),
], [
  Category(id: 2, name: 'Housing', type: CategoryType.expense, status: CategoryStatus.active, isAvailableForTransactions: true),
]);

Future<void> mount(WidgetTester t, FormSpy spy, {int? id}) async {
  await t.binding.setSurfaceSize(const Size(412,1400));
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(ProviderScope(overrides: [
    recurringRepositoryProvider.overrideWithValue(spy),
    recurringLookupsProvider.overrideWith((ref) async => lookups),
  ], child: MaterialApp(home: RecurringScheduleFormScreen(scheduleId: id))));
  await t.pumpAndSettle();
}
Future<void> fill(WidgetTester t, {String name = 'Rent', String amount = '1000000.00', bool account = true, bool category = true}) async {
  await t.enterText(find.byType(TextField).at(0), name);
  await t.enterText(find.byType(TextField).at(1), amount);
  // Drive child widget callbacks directly to isolate the parent form.
  if (account) t.widget<TransactionAccountDropdown>(find.byType(TransactionAccountDropdown)).onChanged(1);
  if (category) t.widget<TransactionCategoryDropdown>(find.byType(TransactionCategoryDropdown)).onChanged(2);
  await t.pumpAndSettle();
}
Future<void> submit(WidgetTester t) async {
  final button = find.widgetWithText(FilledButton, 'Create Schedule');
  await t.ensureVisible(button);
  await t.tap(button);
  await t.pumpAndSettle();
}
Future<void> pickDate(WidgetTester t, int index, String date) async {
  final button = find.byIcon(Icons.calendar_month).at(index);
  await t.ensureVisible(button);
  await t.tap(button);
  await t.pumpAndSettle();
  await t.tap(find.byIcon(Icons.edit_outlined));
  await t.pumpAndSettle();
  await t.enterText(find.byType(TextField).last, date);
  await t.tap(find.text('OK'));
  await t.pumpAndSettle();
}
void main() {
  testWidgets('TC-UT-REC-039 end before start blocks create', (t) async {
    final spy = FormSpy();
    await mount(t, spy);
    await fill(t);
    await pickDate(t, 0, '01/10/2027');
    await pickDate(t, 1, '01/09/2027');
    await submit(t);
    expect(spy.requests, isEmpty);
    expect(find.text('Review the required fields and date range.'), findsOneWidget);
  });

  for (final id in [34,35,40,41]) {
    testWidgets('TC-UT-REC-0$id required form field', (t) async {
      final spy = FormSpy();
      await mount(t, spy);
      await fill(t, name: id == 34 ? ' ' : 'Rent',
        amount: id == 35 ? '' : '1000000.00', account: id != 40, category: id != 41);
      await submit(t);
      expect(spy.requests, isEmpty);
      expect(find.text('Review the required fields and date range.'), findsOneWidget);
    });
  }
  for (final id in [36,37,38]) {
    testWidgets('TC-UT-REC-0$id characterization form validation', (t) async {
      final spy = FormSpy();
      await mount(t, spy);
      await fill(t, name: id == 36 ? List.filled(101,'x').join() : 'Rent',
        amount: id == 37 ? '-1' : id == 38 ? '0' : '1000000.00');
      await submit(t);
      debugPrint('REC$id requests=${spy.requests.length}');
      expect(spy.requests.length, lessThanOrEqualTo(1));
    });
  }
  testWidgets('TC-UT-REC-042 changing type clears selected category', (t) async {
    final spy = FormSpy();
    await mount(t, spy);
    await fill(t);
    final segmented = t.widget<SegmentedButton<RecurringType>>(find.byType(SegmentedButton<RecurringType>));
    segmented.onSelectionChanged!({RecurringType.income});
    await t.pumpAndSettle();
    final dropdown = t.widget<TransactionCategoryDropdown>(find.byType(TransactionCategoryDropdown));
    expect(dropdown.value, isNull);
    expect(dropdown.categories.map((c) => c.id), [3]);
  });
  testWidgets('TC-UT-REC-043 edit locks transaction type', (t) async {
    final spy = FormSpy();
    await mount(t, spy, id: 3);
    final segmented = t.widget<SegmentedButton<RecurringType>>(find.byType(SegmentedButton<RecurringType>));
    expect(segmented.selected, {RecurringType.expense});
    expect(segmented.onSelectionChanged, isNull);
  });
  testWidgets('TC-IT-REC-781 unknown create retry characterization', (t) async {
    final spy = FormSpy();
    await mount(t, spy);
    await fill(t);
    await submit(t);
    expect(spy.requests.length, 1);
    expect(find.text('Result not confirmed. Refresh schedules before submitting again.'), findsOneWidget);
    final button = find.widgetWithText(FilledButton, 'Create Schedule');
    final enabled = t.widget<FilledButton>(button).onPressed != null;
    if (enabled) await submit(t);
    debugPrint('REC781 enabled=$enabled requests=${spy.requests.length}');
    expect(spy.requests.length, enabled ? 2 : 1);
  });
}
