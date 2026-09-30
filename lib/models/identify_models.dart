import 'package:pillcheck/config/app_config.dart';

enum PillStatus { confirmed, unsure, unknown }

PillStatus pillStatusFrom(String? raw) {
  switch (raw) {
    case 'confirmed':
      return PillStatus.confirmed;
    case 'unsure':
      return PillStatus.unsure;
    case 'unknown':
    default:
      return PillStatus.unknown;
  }
}

class PillCandidate {
  const PillCandidate({
    required this.rank,
    required this.kCode,
    required this.name,
    required this.score,
    this.nameKo = '',
    this.nameEn = '',
    this.voters = const [],
    this.shape = '',
    this.color1 = '',
    this.front = '',
    this.back = '',
    this.sizeMm = '',
    this.fit,
  });

  final int rank;
  final String kCode;
  final String name;
  final double score;
  final String nameKo;
  final String nameEn;
  final List<String> voters;
  final String shape;
  final String color1;
  final String front;
  final String back;
  final String sizeMm;

  /// Server sort hint (`candidates[].fit`). Never shown as a percent.
  final double? fit;

  String displayNameFor(String languageCode) {
    if (languageCode == 'ko' && nameKo.isNotEmpty) return nameKo;
    if (nameEn.isNotEmpty) return nameEn;
    if (nameKo.isNotEmpty) return nameKo;
    return name.isNotEmpty ? name : kCode;
  }

  factory PillCandidate.fromApi06(Map<String, dynamic> json, int rank) {
    final ko = json['name_ko'] as String? ?? '';
    final en = json['name_en'] as String? ?? '';
    final code = json['code'] as String? ?? '';
    final name = ko.isNotEmpty ? ko : (en.isNotEmpty ? en : code);
    final votersRaw = json['voters'] as List<dynamic>? ?? [];
    return PillCandidate(
      rank: rank,
      kCode: code,
      name: name,
      nameKo: ko,
      nameEn: en,
      score: (json['score'] as num?)?.toDouble() ?? 0,
      voters: votersRaw.map((e) => e.toString()).toList(),
      shape: json['shape'] as String? ?? '',
      color1: json['color1'] as String? ?? '',
      front: json['front'] as String? ?? '',
      back: json['back'] as String? ?? '',
      sizeMm: json['size_mm']?.toString() ?? '',
      fit: (json['fit'] as num?)?.toDouble(),
    );
  }
}

class DrugSummary {
  const DrugSummary({
    required this.code,
    this.nameKo = '',
    this.nameEn = '',
    this.itemSeq = '',
    this.shape = '',
    this.color1 = '',
    this.color2 = '',
    this.imageUrl = '',
    this.catalogue = '',
  });

  final String code;
  final String nameKo;
  final String nameEn;
  final String itemSeq;
  final String shape;
  final String color1;
  final String color2;
  final String imageUrl;

  /// `aihub` (photo catalogue) or `national` (imprint lookup).
  final String catalogue;

  String get displayName =>
      nameKo.isNotEmpty ? nameKo : (nameEn.isNotEmpty ? nameEn : code);

  String displayNameFor(String languageCode) {
    if (languageCode == 'ko' && nameKo.isNotEmpty) return nameKo;
    if (nameEn.isNotEmpty) return nameEn;
    if (nameKo.isNotEmpty) return nameKo;
    return code;
  }

  factory DrugSummary.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const DrugSummary(code: '');
    return DrugSummary(
      code: json['code'] as String? ?? '',
      nameKo: json['name_ko'] as String? ?? '',
      nameEn: json['name_en'] as String? ?? '',
      itemSeq: json['item_seq']?.toString() ?? '',
      shape: json['shape'] as String? ?? '',
      color1: json['color1'] as String? ?? '',
      color2: json['color2'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      catalogue: json['catalogue'] as String? ?? '',
    );
  }
}

class IdentifiedPill {
  const IdentifiedPill({
    required this.id,
    required this.pillIndex,
    required this.status,
    this.drug,
    this.message = '',
    this.messageKey = '',
    this.reason = '',
    this.choices = const [],
    this.tied = const [],
    this.candidates = const [],
    this.qualityHints = const [],
    this.qualityHintCodes = const [],
    this.imprintConflict = false,
    this.imprintText = '',
    this.messageParamText = '',
    this.box = const [],
    this.source = '',
    this.nationalNote = '',
    this.nationalMatch = '',
    this.faceKind = '',
    this.appearanceClipped = false,
    this.appearanceUnreliable = false,
  });

  final String id;
  final int pillIndex;
  final PillStatus status;
  final DrugSummary? drug;
  final String message;
  final String messageKey;
  final String reason;
  final List<String> choices;
  final List<String> tied;
  final List<PillCandidate> candidates;
  final List<String> qualityHints;
  final List<String> qualityHintCodes;
  final bool imprintConflict;
  final String imprintText;
  final String messageParamText;
  final List<int> box;

  /// `catalogue` or `national_list` (API 0.10). Empty on older responses.
  final String source;

  /// Short note from `pills[].national` when the server sends readable text.
  final String nationalNote;

  /// `pills[].national.match` — e.g. `pair_exact` after both sides match (API 0.11).
  final String nationalMatch;

  /// `pills[].ocr.face_kind` — LOGO, SCORE_ONLY, or BLANK when this is not an imprint face.
  final String faceKind;

  /// `appearance.measured.clipped` — highlights are blown out.
  final bool appearanceClipped;

  /// `appearance.measured.reliable == false` — color and size are uncertain.
  final bool appearanceUnreliable;

  String? get boxFormValue =>
      box.length == 4 ? box.map((value) => value.toString()).join(',') : null;

  IdentifiedPill withPillIndex(int index, {List<int>? box}) {
    return IdentifiedPill(
      id: id,
      pillIndex: index,
      status: status,
      drug: drug,
      message: message,
      messageKey: messageKey,
      reason: reason,
      choices: choices,
      tied: tied,
      candidates: candidates,
      qualityHints: qualityHints,
      qualityHintCodes: qualityHintCodes,
      imprintConflict: imprintConflict,
      imprintText: imprintText,
      messageParamText: messageParamText,
      box: box ?? this.box,
      source: source,
      nationalNote: nationalNote,
      nationalMatch: nationalMatch,
      faceKind: faceKind,
      appearanceClipped: appearanceClipped,
      appearanceUnreliable: appearanceUnreliable,
    );
  }

  bool get isNationalPairExact => nationalMatch == 'pair_exact';

  bool get isNationalTwin => reason == 'national_twin';

  /// Logo, score line, or blank face — ask for the imprint side.
  bool get needsOtherSideFace {
    switch (faceKind.toUpperCase()) {
      case 'LOGO':
      case 'SCORE_ONLY':
      case 'BLANK':
        return true;
      default:
        return false;
    }
  }

  bool get showOtherSideAction =>
      status == PillStatus.unsure || needsOtherSideFace;

  bool get isNationalList =>
      source == 'national_list' || drug?.catalogue == 'national';

  /// Codes the user must tap before DUR or save.
  /// A single national-list match stays `unsure` and is included here.
  List<String> get selectableCodes {
    if (choices.isNotEmpty) return choices;
    if (isNationalList &&
        status == PillStatus.unsure &&
        drug != null &&
        drug!.code.isNotEmpty) {
      return [drug!.code];
    }
    return const [];
  }

  String? candidateNameForCode(String code) {
    for (final c in candidates) {
      if (c.kCode == code) return c.name;
    }
    if (drug != null && drug!.code == code) return drug!.displayName;
    return null;
  }

  PillCandidate? candidateForCode(String code) {
    for (final candidate in candidates) {
      if (candidate.kCode == code) return candidate;
    }
    return null;
  }

  bool get showChoices => selectableCodes.isNotEmpty;

  bool get showDrugName =>
      status != PillStatus.unknown && drug != null && drug!.code.isNotEmpty;

  factory IdentifiedPill.fromJson(Map<String, dynamic> json, int index) {
    final status = pillStatusFrom(json['status'] as String?);
    final rawCand = json['candidates'] as List<dynamic>? ?? [];
    final candidates = <PillCandidate>[];
    for (var i = 0; i < rawCand.length; i++) {
      candidates.add(
        PillCandidate.fromApi06(rawCand[i] as Map<String, dynamic>, i + 1),
      );
    }
    final rawChoices = json['choices'] as List<dynamic>? ?? [];
    final imprint = json['imprint'] as Map<String, dynamic>?;
    final params = json['message_params'];
    final messageParamText = params is Map
        ? params['text']?.toString() ?? ''
        : '';
    return IdentifiedPill(
      id: json['id'] as String? ?? 'p$index',
      pillIndex: index,
      status: status,
      drug: status == PillStatus.unknown
          ? null
          : DrugSummary.fromJson(json['drug'] as Map<String, dynamic>?),
      message: json['message'] as String? ?? '',
      messageKey: json['message_key'] as String? ?? '',
      reason: json['reason'] as String? ?? '',
      choices: rawChoices.map((e) => e.toString()).toList(),
      tied: (json['tied'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      candidates: candidates,
      qualityHints: (json['quality_hints'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      qualityHintCodes: (json['quality_hint_codes'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      imprintConflict: json['imprint_conflict'] as bool? ?? false,
      imprintText: imprint?['text'] as String? ?? '',
      messageParamText: messageParamText,
      box: (json['box'] as List<dynamic>? ?? [])
          .map((e) => (e as num).round())
          .toList(),
      source: json['source'] as String? ?? '',
      nationalNote: _nationalNote(json['national']),
      nationalMatch: _nationalMatch(json['national']),
      faceKind: _faceKind(json['ocr']),
      appearanceClipped: _measuredFlag(json['appearance'], 'clipped') == true,
      appearanceUnreliable:
          _measuredFlag(json['appearance'], 'reliable') == false,
    );
  }
}

String _nationalMatch(Object? raw) {
  if (raw is Map) {
    return raw['match']?.toString() ?? '';
  }
  return '';
}

String _faceKind(Object? raw) {
  if (raw is Map) return raw['face_kind']?.toString() ?? '';
  return '';
}

bool? _measuredFlag(Object? appearance, String key) {
  if (appearance is! Map) return null;
  final measured = appearance['measured'];
  if (measured is! Map || !measured.containsKey(key)) return null;
  final value = measured[key];
  if (value is bool) return value;
  return null;
}

String _nationalNote(Object? raw) {
  if (raw is String) return raw;
  if (raw is Map) {
    for (final key in ['text', 'imprint', 'query', 'note']) {
      final value = raw[key];
      if (value != null && value.toString().isNotEmpty) {
        return value.toString();
      }
    }
  }
  return '';
}

class IdentifyResponse {
  const IdentifyResponse({
    required this.pills,
    this.nPills = 0,
    this.modelVersion = '',
    this.catalogSize = AppConfig.catalogIdentifiableCount,
    this.demo = false,
    this.timingsMs,
    this.imageWidth = 0,
    this.imageHeight = 0,
  });

  final List<IdentifiedPill> pills;
  final int nPills;
  final String modelVersion;
  final int catalogSize;
  final bool demo;
  final Map<String, int>? timingsMs;

  /// From `image.width` / `image.height` on identify (pixel space for `box`).
  final int imageWidth;
  final int imageHeight;

  factory IdentifyResponse.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('pills')) {
      return _fromApi06(json);
    }
    if (_isLegacyEnsemble(json)) {
      return _fromLegacyEnsemble(json);
    }
    return _fromLegacyDetections(json);
  }

  static bool _isLegacyEnsemble(Map<String, dynamic> json) {
    if (json.containsKey('agreement') || json.containsKey('drug')) {
      return true;
    }
    final d = json['detections'];
    if (d is List && d.isNotEmpty) {
      final first = d.first;
      if (first is Map<String, dynamic> && first.containsKey('code')) {
        return !first.containsKey('rank');
      }
    }
    return false;
  }

  static IdentifyResponse _fromApi06(Map<String, dynamic> json) {
    final raw = json['pills'] as List<dynamic>? ?? [];
    final pills = <IdentifiedPill>[];
    for (var i = 0; i < raw.length; i++) {
      pills.add(
        IdentifiedPill.fromJson(raw[i] as Map<String, dynamic>, i),
      );
    }
    Map<String, int>? timings;
    final t = json['timings_ms'];
    if (t is Map) {
      timings = t.map(
        (k, v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0),
      );
    }
    final versions = json['model_versions'];
    var modelVersion = '';
    if (versions is Map) {
      modelVersion = versions['classifier_a']?.toString() ?? '';
    }
    var imageWidth = 0;
    var imageHeight = 0;
    final image = json['image'];
    if (image is Map) {
      imageWidth = (image['width'] as num?)?.round() ?? 0;
      imageHeight = (image['height'] as num?)?.round() ?? 0;
    }
    return IdentifyResponse(
      pills: pills,
      nPills: json['n_pills'] as int? ?? pills.length,
      modelVersion: modelVersion,
      timingsMs: timings,
      imageWidth: imageWidth,
      imageHeight: imageHeight,
    );
  }

  static IdentifyResponse _fromLegacyEnsemble(Map<String, dynamic> json) {
    final drug = DrugSummary.fromJson(json['drug'] as Map<String, dynamic>?);
    final raw = json['detections'] as List<dynamic>? ?? [];
    final candidates = <PillCandidate>[];
    for (var i = 0; i < raw.length && i < 3; i++) {
      final row = raw[i] as Map<String, dynamic>;
      final code = row['code'] as String? ?? '';
      final score = (row['score'] as num?)?.toDouble() ?? 0;
      var name = code;
      if (drug.code.isNotEmpty && drug.code == code) {
        name = drug.displayName;
      }
      candidates.add(
        PillCandidate(
          rank: i + 1,
          kCode: code,
          name: name,
          score: score,
          nameKo: drug.code == code ? drug.nameKo : '',
          nameEn: drug.code == code ? drug.nameEn : '',
        ),
      );
    }
    final pill = IdentifiedPill(
      id: 'p0',
      pillIndex: 0,
      status: drug.code.isEmpty ? PillStatus.unknown : PillStatus.confirmed,
      drug: drug.code.isEmpty ? null : drug,
      message: '',
      candidates: candidates,
      imprintText: json['imprint_text'] as String? ?? '',
    );
    return IdentifyResponse(pills: candidates.isEmpty ? [] : [pill]);
  }

  static IdentifyResponse _fromLegacyDetections(Map<String, dynamic> json) {
    final raw = json['detections'] as List<dynamic>? ?? [];
    final pills = <IdentifiedPill>[];
    for (var i = 0; i < raw.length; i++) {
      final det = raw[i] as Map<String, dynamic>;
      final candsRaw = det['candidates'] as List<dynamic>? ?? [];
      final candidates = <PillCandidate>[];
      for (var j = 0; j < candsRaw.length; j++) {
        final row = candsRaw[j] as Map<String, dynamic>;
        candidates.add(
          PillCandidate(
            rank: row['rank'] as int? ?? j + 1,
            kCode: row['k_code'] as String? ?? row['code'] as String? ?? '',
            name: row['name'] as String? ?? '',
            score: (row['score'] as num?)?.toDouble() ?? 0,
          ),
        );
      }
      pills.add(
        IdentifiedPill(
          id: 'p$i',
          pillIndex: i,
          status: det['outside_catalog'] == true
              ? PillStatus.unknown
              : PillStatus.unsure,
          candidates: candidates,
        ),
      );
    }
    return IdentifyResponse(pills: pills);
  }
}

class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.confirmedAt,
    required this.kCode,
    required this.name,
    this.nameKo = '',
    this.nameEn = '',
  });

  final String id;
  final DateTime confirmedAt;
  final String kCode;
  final String name;
  final String nameKo;
  final String nameEn;

  String displayNameFor(String languageCode) {
    if (languageCode == 'ko' && nameKo.isNotEmpty) return nameKo;
    if (nameEn.isNotEmpty) return nameEn;
    if (nameKo.isNotEmpty) return nameKo;
    return name.isNotEmpty ? name : kCode;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'confirmed_at': confirmedAt.toIso8601String(),
        'k_code': kCode,
        'name': name,
        'name_ko': nameKo,
        'name_en': nameEn,
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    return HistoryEntry(
      id: json['id'] as String? ?? '',
      confirmedAt: DateTime.tryParse(json['confirmed_at'] as String? ?? '') ??
          DateTime.now(),
      kCode: json['k_code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      nameKo: json['name_ko'] as String? ?? '',
      nameEn: json['name_en'] as String? ?? '',
    );
  }
}
