class PillCandidate {

  const PillCandidate({

    required this.rank,

    required this.kCode,

    required this.name,

    required this.score,

  });



  final int rank;

  final String kCode;

  final String name;

  final double score;



  factory PillCandidate.fromJson(Map<String, dynamic> json) {

    return PillCandidate(

      rank: json['rank'] as int? ?? 0,

      kCode: json['k_code'] as String? ?? json['code'] as String? ?? '',

      name: json['name'] as String? ?? '',

      score: (json['score'] as num?)?.toDouble() ?? 0,

    );

  }

}



class PillDetection {

  const PillDetection({

    required this.pillIndex,

    required this.candidates,

    this.outsideCatalog = false,

  });



  final int pillIndex;

  final List<PillCandidate> candidates;

  final bool outsideCatalog;



  factory PillDetection.fromJson(Map<String, dynamic> json) {

    final raw = json['candidates'] as List<dynamic>? ?? [];

    return PillDetection(

      pillIndex: json['pill_index'] as int? ?? 0,

      outsideCatalog: json['outside_catalog'] as bool? ?? false,

      candidates: raw

          .map((e) => PillCandidate.fromJson(e as Map<String, dynamic>))

          .toList(),

    );

  }

}



/// MFDS-linked drug row from ensemble `drug` object.

class DrugSummary {

  const DrugSummary({

    required this.code,

    this.nameKo = '',

    this.nameEn = '',

    this.itemSeq = '',

    this.shape = '',

    this.color1 = '',

  });



  final String code;

  final String nameKo;

  final String nameEn;

  final String itemSeq;

  final String shape;

  final String color1;



  String get displayName =>

      nameKo.isNotEmpty ? nameKo : (nameEn.isNotEmpty ? nameEn : code);



  factory DrugSummary.fromJson(Map<String, dynamic>? json) {

    if (json == null) {

      return const DrugSummary(code: '');

    }

    return DrugSummary(

      code: json['code'] as String? ?? '',

      nameKo: json['name_ko'] as String? ?? '',

      nameEn: json['name_en'] as String? ?? '',

      itemSeq: json['item_seq'] as String? ?? '',

      shape: json['shape'] as String? ?? '',

      color1: json['color1'] as String? ?? '',

    );

  }

}



enum AgreementTier { strong, medium, weak }



AgreementTier agreementTierFrom(String? agreement) {

  switch (agreement) {

    case 'imprint_led':

    case 'unanimous':

    case 'classifiers_agree':

      return AgreementTier.strong;

    case 'one_classifier_agrees':

      return AgreementTier.medium;

    case 'split':

      return AgreementTier.weak;

    default:

      return AgreementTier.medium;

  }

}



class IdentifyResponse {

  const IdentifyResponse({

    required this.detections,

    this.modelVersion = '',

    this.catalogSize = 0,

    this.catalogId = '',

    this.demo = false,

    this.agreement,

    this.imprintText,

    this.imprintConfirms,

    this.primaryDrug,

    this.timingsMs,

  });



  final List<PillDetection> detections;

  final String modelVersion;

  final int catalogSize;

  final String catalogId;

  final bool demo;

  final String? agreement;

  final String? imprintText;

  final bool? imprintConfirms;

  final DrugSummary? primaryDrug;

  final Map<String, int>? timingsMs;



  AgreementTier get agreementTier => agreementTierFrom(agreement);



  factory IdentifyResponse.fromJson(Map<String, dynamic> json) {

    if (_isEnsemblePayload(json)) {

      return _fromEnsembleJson(json);

    }



    final raw = json['detections'] as List<dynamic>? ?? [];

    return IdentifyResponse(

      detections: raw

          .map((e) => PillDetection.fromJson(e as Map<String, dynamic>))

          .toList(),

      modelVersion: json['model_version'] as String? ?? '',

      catalogSize: json['catalog_size'] as int? ?? 0,

      catalogId: json['catalog_id'] as String? ?? '',

      demo: json['demo'] as bool? ?? false,

    );

  }



  static bool _isEnsemblePayload(Map<String, dynamic> json) {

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



  static IdentifyResponse _fromEnsembleJson(Map<String, dynamic> json) {

    final drug = DrugSummary.fromJson(

      json['drug'] as Map<String, dynamic>?,

    );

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

        PillCandidate(rank: i + 1, kCode: code, name: name, score: score),

      );

    }



    final detections = candidates.isEmpty

        ? <PillDetection>[]

        : [

            PillDetection(pillIndex: 0, candidates: candidates),

          ];



    Map<String, int>? timings;

    final t = json['timings_ms'];

    if (t is Map) {

      timings = t.map(

        (k, v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0),

      );

    }



    return IdentifyResponse(

      detections: detections,

      catalogSize: 30,

      catalogId: 'ensemble_30',

      modelVersion: 'ensemble',

      agreement: json['agreement'] as String?,

      imprintText: json['imprint_text'] as String?,

      imprintConfirms: json['imprint_confirms'] as bool?,

      primaryDrug: drug.code.isEmpty ? null : drug,

      timingsMs: timings,

    );

  }

}



class HistoryEntry {

  const HistoryEntry({

    required this.id,

    required this.confirmedAt,

    required this.kCode,

    required this.name,

    this.score,

  });



  final String id;

  final DateTime confirmedAt;

  final String kCode;

  final String name;

  final double? score;



  Map<String, dynamic> toJson() => {

        'id': id,

        'confirmed_at': confirmedAt.toIso8601String(),

        'k_code': kCode,

        'name': name,

        'score': score,

      };



  factory HistoryEntry.fromJson(Map<String, dynamic> json) {

    return HistoryEntry(

      id: json['id'] as String? ?? '',

      confirmedAt: DateTime.tryParse(json['confirmed_at'] as String? ?? '') ??

          DateTime.now(),

      kCode: json['k_code'] as String? ?? '',

      name: json['name'] as String? ?? '',

      score: (json['score'] as num?)?.toDouble(),

    );

  }

}


