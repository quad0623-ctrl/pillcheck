import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pillcheck/models/identify_models.dart';
import 'package:pillcheck/services/history_store.dart';
import 'package:pillcheck/services/pillcheck_api.dart';

class ScanController extends ChangeNotifier {
  ScanController({PillCheckApi? api}) : _api = api ?? PillCheckApi();

  final PillCheckApi _api;

  XFile? photo;
  IdentifyResponse? response;
  int? selectedDetectionIndex;
  int? selectedCandidateRank;
  bool analyzing = false;
  String? errorMessage;
  List<HistoryEntry> history = [];

  bool get hasResults =>
      response != null && response!.detections.isNotEmpty;

  Future<void> loadHistory() async {
    history = await HistoryStore.load();
    notifyListeners();
  }

  void setPhoto(XFile file) {
    photo = file;
    response = null;
    selectedDetectionIndex = null;
    selectedCandidateRank = null;
    errorMessage = null;
    notifyListeners();
  }

  void clearPhoto() {
    photo = null;
    response = null;
    selectedDetectionIndex = null;
    selectedCandidateRank = null;
    errorMessage = null;
    notifyListeners();
  }

  Future<bool> analyze() async {
    final path = photo?.path;
    if (path == null) return false;

    analyzing = true;
    errorMessage = null;
    notifyListeners();

    try {
      response = await _api.identify(File(path));
      selectedDetectionIndex = 0;
      selectedCandidateRank = null;
      analyzing = false;
      notifyListeners();
      return true;
    } on PillCheckApiException catch (e) {
      errorMessage = e.message;
    } catch (e) {
      errorMessage = e.toString();
    }

    analyzing = false;
    notifyListeners();
    return false;
  }

  void selectCandidate(int detectionIndex, int rank) {
    selectedDetectionIndex = detectionIndex;
    selectedCandidateRank = rank;
    notifyListeners();
  }

  PillCandidate? get selectedCandidate {
    final detIdx = selectedDetectionIndex;
    final rank = selectedCandidateRank;
    final resp = response;
    if (detIdx == null || rank == null || resp == null) return null;
    if (detIdx < 0 || detIdx >= resp.detections.length) return null;
    final det = resp.detections[detIdx];
    for (final c in det.candidates) {
      if (c.rank == rank) return c;
    }
    return null;
  }

  Future<void> confirmSelection() async {
    final candidate = selectedCandidate;
    if (candidate == null) return;

    final entry = HistoryEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      confirmedAt: DateTime.now(),
      kCode: candidate.kCode,
      name: candidate.name,
      score: candidate.score,
    );
    await HistoryStore.add(entry);
    history = await HistoryStore.load();
    notifyListeners();
  }

  @override
  void dispose() {
    _api.dispose();
    super.dispose();
  }
}
