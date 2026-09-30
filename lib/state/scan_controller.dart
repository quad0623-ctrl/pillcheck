import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pillcheck/models/dur_models.dart';
import 'package:pillcheck/models/identify_models.dart';
import 'package:pillcheck/services/history_store.dart';
import 'package:pillcheck/services/pillcheck_api.dart';

class ScanController extends ChangeNotifier {
  ScanController({PillCheckApi? api}) : _api = api ?? PillCheckApi();

  final PillCheckApi _api;

  XFile? photo;
  IdentifyResponse? response;
  DurCheckResponse? durResponse;
  bool durLoading = false;
  String? durError;
  final Set<int> sidesLoadingPillIndices = {};
  final Map<int, String> sidesErrorByPillIndex = {};

  /// User-selected K-code for unsure pills (`choices`).
  final Map<int, String> selectedChoiceByPillIndex = {};

  bool analyzing = false;
  String? errorMessage;
  List<HistoryEntry> history = [];

  bool get hasResults => response != null && response!.pills.isNotEmpty;

  Future<void> loadHistory() async {
    history = await HistoryStore.load();
    notifyListeners();
  }

  void setPhoto(XFile file) {
    photo = file;
    response = null;
    durResponse = null;
    durError = null;
    selectedChoiceByPillIndex.clear();
    errorMessage = null;
    sidesLoadingPillIndices.clear();
    sidesErrorByPillIndex.clear();
    notifyListeners();
  }

  void clearPhoto() {
    photo = null;
    response = null;
    durResponse = null;
    durError = null;
    selectedChoiceByPillIndex.clear();
    errorMessage = null;
    sidesLoadingPillIndices.clear();
    sidesErrorByPillIndex.clear();
    notifyListeners();
  }

  Future<bool> analyze() async {
    final path = photo?.path;
    if (path == null) return false;

    analyzing = true;
    errorMessage = null;
    durResponse = null;
    durError = null;
    selectedChoiceByPillIndex.clear();
    notifyListeners();

    try {
      response = await _api.identify(File(path));
      if (response!.pills.isEmpty) {
        errorMessage = 'no_pills';
        analyzing = false;
        notifyListeners();
        return false;
      }
      analyzing = false;
      notifyListeners();
      unawaited(refreshDur());
      return true;
    } on PillCheckApiException catch (e) {
      errorMessage = e.message;
    } on TimeoutException {
      errorMessage = 'timeout';
    } on SocketException {
      errorMessage = 'network';
    } catch (e) {
      errorMessage = e.toString();
    }

    analyzing = false;
    notifyListeners();
    return false;
  }

  Future<bool> analyzeOtherSide({
    required int pillIndex,
    required XFile backPhoto,
  }) async {
    final currentResponse = response;
    final frontPath = photo?.path;
    if (currentResponse == null ||
        frontPath == null ||
        pillIndex < 0 ||
        pillIndex >= currentResponse.pills.length) {
      return false;
    }

    final frontPill = currentResponse.pills[pillIndex];
    final frontBox = frontPill.boxFormValue;
    if (frontBox == null) {
      sidesErrorByPillIndex[pillIndex] = 'missing_box';
      notifyListeners();
      return false;
    }

    sidesLoadingPillIndices.add(pillIndex);
    sidesErrorByPillIndex.remove(pillIndex);
    notifyListeners();

    try {
      final sidesResponse = await _api.identifySides(
        frontImage: File(frontPath),
        backImage: File(backPhoto.path),
        frontBox: frontBox,
      );
      if (sidesResponse.pills.isEmpty) {
        sidesErrorByPillIndex[pillIndex] = 'empty';
        return false;
      }

      final updated = [...currentResponse.pills];
      updated[pillIndex] = sidesResponse.pills.first.withPillIndex(
        pillIndex,
        box: frontPill.box,
      );
      response = IdentifyResponse(
        pills: updated,
        nPills: currentResponse.nPills,
        modelVersion: sidesResponse.modelVersion.isNotEmpty
            ? sidesResponse.modelVersion
            : currentResponse.modelVersion,
        catalogSize: currentResponse.catalogSize,
        demo: currentResponse.demo,
        timingsMs: sidesResponse.timingsMs,
        imageWidth: currentResponse.imageWidth,
        imageHeight: currentResponse.imageHeight,
      );
      selectedChoiceByPillIndex.remove(pillIndex);
      durResponse = null;
      unawaited(refreshDur());
      return true;
    } on TimeoutException {
      sidesErrorByPillIndex[pillIndex] = 'timeout';
    } on SocketException {
      sidesErrorByPillIndex[pillIndex] = 'network';
    } on PillCheckApiException {
      sidesErrorByPillIndex[pillIndex] = 'server';
    } catch (_) {
      sidesErrorByPillIndex[pillIndex] = 'unexpected';
    } finally {
      sidesLoadingPillIndices.remove(pillIndex);
      notifyListeners();
    }
    return false;
  }

  void selectChoice(int pillIndex, String kCode) {
    selectedChoiceByPillIndex[pillIndex] = kCode;
    notifyListeners();
    unawaited(refreshDur());
    final pills = response?.pills;
    if (pills == null || pillIndex < 0 || pillIndex >= pills.length) return;
    unawaited(_sendChoiceFeedback(pills[pillIndex], kCode));
  }

  Future<void> _sendChoiceFeedback(IdentifiedPill pill, String chosen) async {
    try {
      await _api.submitFeedback(
        chosen: chosen,
        status: pill.status.name,
        candidates: [
          for (final candidate in pill.candidates)
            {
              'code': candidate.kCode,
              'name_ko': candidate.nameKo,
              'name_en': candidate.nameEn,
            },
        ],
        evidence: {
          'source': pill.source,
          'message_key': pill.messageKey,
          'imprint': pill.imprintText,
        },
      );
    } catch (_) {
      // Feedback is for server calibration. A failure must not block the choice.
    }
  }

  String? resolvedCodeForPill(IdentifiedPill pill) {
    if (pill.status == PillStatus.confirmed &&
        pill.tied.isEmpty &&
        pill.drug != null &&
        pill.drug!.code.isNotEmpty) {
      return pill.drug!.code;
    }
    if (pill.selectableCodes.isNotEmpty) {
      return selectedChoiceByPillIndex[pill.pillIndex];
    }
    return null;
  }

  List<String> codesEligibleForDur() {
    final resp = response;
    if (resp == null) return [];
    final codes = <String>[];
    for (final pill in resp.pills) {
      final code = resolvedCodeForPill(pill);
      if (code != null && code.isNotEmpty) {
        codes.add(code);
      }
    }
    return codes.toSet().take(10).toList();
  }

  Future<void> refreshDur() async {
    final codes = codesEligibleForDur();
    if (codes.isEmpty) {
      durResponse = null;
      durError = null;
      durLoading = false;
      notifyListeners();
      return;
    }

    durLoading = true;
    durError = null;
    notifyListeners();

    try {
      durResponse = await _api.checkDur(codes);
    } on PillCheckApiException catch (e) {
      durError = e.message;
      durResponse = null;
    } on TimeoutException {
      durError = 'timeout';
      durResponse = null;
    } on SocketException {
      durError = 'network';
      durResponse = null;
    } catch (e) {
      durError = e.toString();
      durResponse = null;
    }

    durLoading = false;
    notifyListeners();
  }

  bool get canSaveToHistory {
    final resp = response;
    if (resp == null) return false;
    for (final pill in resp.pills) {
      final code = resolvedCodeForPill(pill);
      if (code != null) return true;
    }
    return false;
  }

  int get resolvedPillCount {
    final resp = response;
    if (resp == null) return 0;
    return resp.pills.where((pill) => resolvedCodeForPill(pill) != null).length;
  }

  int get skippedPillCount {
    final resp = response;
    if (resp == null) return 0;
    return resp.pills.length - resolvedPillCount;
  }

  Future<int> saveResolvedToHistory() async {
    final resp = response;
    if (resp == null) return 0;

    var saved = 0;
    for (final pill in resp.pills) {
      final code = resolvedCodeForPill(pill);
      if (code == null) continue;
      final candidate = pill.candidateForCode(code);
      final drug = pill.drug?.code == code ? pill.drug : null;
      final nameKo = candidate?.nameKo ?? drug?.nameKo ?? '';
      final nameEn = candidate?.nameEn ?? drug?.nameEn ?? '';
      final name = nameKo.isNotEmpty
          ? nameKo
          : (nameEn.isNotEmpty ? nameEn : code);
      final entry = HistoryEntry(
        id: '${DateTime.now().millisecondsSinceEpoch}_${pill.pillIndex}',
        confirmedAt: DateTime.now(),
        kCode: code,
        name: name,
        nameKo: nameKo,
        nameEn: nameEn,
      );
      await HistoryStore.add(entry);
      saved++;
    }
    history = await HistoryStore.load();
    notifyListeners();
    return saved;
  }

  Future<void> removeHistory(String id) async {
    await HistoryStore.remove(id);
    history = await HistoryStore.load();
    notifyListeners();
  }

  Future<void> restoreHistory(HistoryEntry entry) async {
    await HistoryStore.add(entry);
    history = await HistoryStore.load();
    notifyListeners();
  }

  Future<void> clearHistory() async {
    await HistoryStore.clear();
    history = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _api.dispose();
    super.dispose();
  }
}
