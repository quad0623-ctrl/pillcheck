import 'package:flutter_test/flutter_test.dart';
import 'package:pillcheck/models/identify_models.dart';
import 'package:pillcheck/services/history_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('adds, removes, and clears reference history', () async {
    final entry = HistoryEntry(
      id: '1',
      confirmedAt: DateTime.utc(2026, 9, 26, 8),
      kCode: 'K-004378',
      name: '타이레놀정500mg',
      nameKo: '타이레놀정500mg',
      nameEn: 'Tylenol Tab. 500mg',
    );

    await HistoryStore.add(entry);
    expect((await HistoryStore.load()).single.kCode, 'K-004378');
    expect((await HistoryStore.load()).single.displayNameFor('en'),
        'Tylenol Tab. 500mg');

    await HistoryStore.remove('1');
    expect(await HistoryStore.load(), isEmpty);

    await HistoryStore.add(entry);
    await HistoryStore.clear();
    expect(await HistoryStore.load(), isEmpty);
  });
}
