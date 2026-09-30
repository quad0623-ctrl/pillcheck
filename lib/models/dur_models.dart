class DurWarning {
  const DurWarning({
    required this.type,
    this.typeEn = '',
    this.ingredient,
    this.detail,
    this.group,
  });

  final String type;
  final String typeEn;
  final String? ingredient;
  final String? detail;
  final String? group;

  factory DurWarning.fromJson(Map<String, dynamic> json) {
    return DurWarning(
      type: json['type'] as String? ?? '',
      typeEn: json['type_en'] as String? ?? '',
      ingredient: json['ingredient'] as String?,
      detail: json['detail'] as String?,
      group: json['group'] as String?,
    );
  }
}

class DurIngredientRow {
  const DurIngredientRow({
    required this.name,
    this.amount = '',
    this.unit = '',
    this.standard = '',
  });

  final String name;
  final String amount;
  final String unit;
  final String standard;

  factory DurIngredientRow.fromJson(Map<String, dynamic> json) {
    return DurIngredientRow(
      name: json['name'] as String? ?? '',
      amount: json['amount'] as String? ?? '',
      unit: json['unit'] as String? ?? '',
      standard: json['standard'] as String? ?? '',
    );
  }
}

class DurProductDocs {
  const DurProductDocs({
    this.efficacy,
    this.usage,
    this.caution,
    this.insert,
  });

  final String? efficacy;
  final String? usage;
  final String? caution;
  final String? insert;

  factory DurProductDocs.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const DurProductDocs();
    return DurProductDocs(
      efficacy: json['efficacy'] as String?,
      usage: json['usage'] as String?,
      caution: json['caution'] as String?,
      insert: json['insert'] as String?,
    );
  }
}

class DurProduct {
  const DurProduct({
    required this.itemSeq,
    this.name = '',
    this.company = '',
    this.otc = '',
    this.classCode = '',
    this.className = '',
    this.chart = '',
    this.ingredients = const [],
    this.storage = '',
    this.validTerm = '',
    this.packUnit = '',
    this.permitDate = '',
    this.docs = const DurProductDocs(),
  });

  final String itemSeq;
  final String name;
  final String company;
  final String otc;
  final String classCode;
  final String className;
  final String chart;
  final List<DurIngredientRow> ingredients;
  final String storage;
  final String validTerm;
  final String packUnit;
  final String permitDate;
  final DurProductDocs docs;

  factory DurProduct.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const DurProduct(itemSeq: '');
    }
    final rawIng = json['ingredients'] as List<dynamic>? ?? [];
    return DurProduct(
      itemSeq: json['item_seq']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      company: json['company'] as String? ?? '',
      otc: json['otc'] as String? ?? '',
      classCode: json['class_code']?.toString() ?? '',
      className: json['class_name'] as String? ?? '',
      chart: json['chart'] as String? ?? '',
      ingredients: rawIng
          .map((e) => DurIngredientRow.fromJson(e as Map<String, dynamic>))
          .toList(),
      storage: json['storage'] as String? ?? '',
      validTerm: json['valid_term'] as String? ?? '',
      packUnit: json['pack_unit'] as String? ?? '',
      permitDate: json['permit_date'] as String? ?? '',
      docs: DurProductDocs.fromJson(
        json['docs'] as Map<String, dynamic>?,
      ),
    );
  }

  String get mfdsDetailUrl =>
      'https://nedrug.mfds.go.kr/pbp/CCBBB01/getItemDetail?itemSeq=$itemSeq';
}

class DurItem {
  const DurItem({
    required this.code,
    this.listed = false,
    this.nameKo = '',
    this.resolvedBy = '',
    this.durName = '',
    this.proxyName,
    this.product,
    this.warnings = const [],
    this.tabooPartners = const [],
    this.error,
  });

  final String code;
  final bool listed;
  final String nameKo;
  final String resolvedBy;
  final String durName;
  final String? proxyName;
  final DurProduct? product;
  final List<DurWarning> warnings;
  final List<DurTabooPartner> tabooPartners;
  final String? error;

  factory DurItem.fromJson(Map<String, dynamic> json) {
    final rawW = json['warnings'] as List<dynamic>? ?? [];
    final rawTaboo = json['taboo_partners'] as List<dynamic>? ?? [];
    return DurItem(
      code: json['code'] as String? ?? '',
      listed: json['listed'] as bool? ?? false,
      nameKo: json['name_ko'] as String? ?? '',
      resolvedBy: json['resolved_by'] as String? ?? '',
      durName: json['dur_name'] as String? ?? '',
      proxyName: json['proxy_name'] as String?,
      product: json['product'] == null
          ? null
          : DurProduct.fromJson(json['product'] as Map<String, dynamic>),
      warnings: rawW
          .map((e) => DurWarning.fromJson(e as Map<String, dynamic>))
          .toList(),
      tabooPartners: rawTaboo
          .map((e) => DurTabooPartner.fromJson(e as Map<String, dynamic>))
          .where((e) => e.ingredient.isNotEmpty)
          .toList(),
      error: json['error'] as String?,
    );
  }
}

class DurTabooPartner {
  const DurTabooPartner({required this.ingredient, this.detail = ''});

  final String ingredient;
  final String detail;

  factory DurTabooPartner.fromJson(Map<String, dynamic> json) {
    return DurTabooPartner(
      ingredient: json['ingredient'] as String? ?? '',
      detail: json['detail'] as String? ?? '',
    );
  }
}

class DurInteraction {
  const DurInteraction({
    required this.codes,
    this.ingredient = '',
    this.withIngredient = '',
    this.detail = '',
  });

  final List<String> codes;
  final String ingredient;
  final String withIngredient;
  final String detail;

  factory DurInteraction.fromJson(Map<String, dynamic> json) {
    final raw = json['codes'] as List<dynamic>? ?? [];
    return DurInteraction(
      codes: raw.map((e) => e.toString()).toList(),
      ingredient: json['ingredient'] as String? ?? '',
      withIngredient: json['with_ingredient'] as String? ?? '',
      detail: json['detail'] as String? ?? '',
    );
  }
}

class DurDuplicate {
  const DurDuplicate({required this.codes, this.group = ''});

  final List<String> codes;
  final String group;

  factory DurDuplicate.fromJson(Map<String, dynamic> json) {
    final raw = json['codes'] as List<dynamic>? ?? [];
    return DurDuplicate(
      codes: raw.map((e) => e.toString()).toList(),
      group: json['group'] as String? ?? '',
    );
  }
}

class DurCheckResponse {
  const DurCheckResponse({
    this.enabled = false,
    this.items = const {},
    this.interactions = const [],
    this.duplicates = const [],
    this.unknownCodes = const [],
  });

  final bool enabled;
  final Map<String, DurItem> items;
  final List<DurInteraction> interactions;
  final List<DurDuplicate> duplicates;

  /// Codes the server could not resolve in DUR (API 0.11).
  final List<String> unknownCodes;

  factory DurCheckResponse.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final Map<String, dynamic> itemsSource = rawItems is Map<String, dynamic>
        ? rawItems
        : rawItems is Map
            ? Map<String, dynamic>.from(rawItems)
            : {};
    final items = <String, DurItem>{};
    itemsSource.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        items[key] = DurItem.fromJson(value);
      }
    });
    final rawI = json['interactions'] as List<dynamic>? ?? [];
    final rawD = json['duplicates'] as List<dynamic>? ?? [];
    return DurCheckResponse(
      enabled: json['enabled'] as bool? ?? false,
      items: items,
      interactions: rawI
          .map((e) => DurInteraction.fromJson(e as Map<String, dynamic>))
          .toList(),
      duplicates: rawD
          .map((e) => DurDuplicate.fromJson(e as Map<String, dynamic>))
          .toList(),
      unknownCodes: (json['unknown_codes'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .where((e) => e.isNotEmpty)
          .toList(),
    );
  }
}
