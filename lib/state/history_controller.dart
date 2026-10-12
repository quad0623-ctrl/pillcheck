import 'package:flutter/foundation.dart';
import 'package:pillcheck/models/identify_models.dart' show HistoryEntry;
import 'package:pillcheck/services/history_store.dart';

/// Reference history on this device (drug code, name, time; never the photo).
class HistoryController extends ChangeNotifier {
  List<HistoryEntry> history = [];

  Future<void> load() async {
    history = await HistoryStore.load();
    notifyListeners();
  }

  Future<void> remove(String id) async {
    await HistoryStore.remove(id);
    await load();
  }

  Future<void> restore(HistoryEntry entry) async {
    await HistoryStore.add(entry);
    await load();
  }

  Future<void> clear() async {
    await HistoryStore.clear();
    history = [];
    notifyListeners();
  }
}
