import 'package:flutter_test/flutter_test.dart';
import 'package:pillcheck/config/app_config.dart';
import 'package:pillcheck/models/dur_models.dart';
import 'package:pillcheck/models/identify_models.dart';

void main() {
  test('parses API 0.6 identify JSON (confirmed)', () {
    const json = {
      'n_pills': 1,
      'pills': [
        {
          'id': 'p0',
          'box': [98, 93, 253, 347],
          'status': 'confirmed',
          'drug': {
            'code': 'K-004378',
            'name_ko': '타이레놀정500mg',
            'name_en': 'Tylenol Tab. 500mg',
            'item_seq': '199303108',
            'shape': '장방형',
            'color1': '하양',
          },
          'choices': [],
          'candidates': [
            {
              'code': 'K-004378',
              'score': 0.117,
              'voters': ['reader'],
              'name_ko': '타이레놀정500mg',
            },
          ],
          'imprint': {'text': 'TYLENOL'},
        },
      ],
    };

    final r = IdentifyResponse.fromJson(json);
    expect(r.pills, hasLength(1));
    expect(r.pills.first.status, PillStatus.confirmed);
    expect(r.pills.first.drug?.code, 'K-004378');
    expect(r.pills.first.boxFormValue, '98,93,253,347');
    expect(r.catalogSize, AppConfig.catalogIdentifiableCount);
  });

  test('unknown pill hides drug', () {
    const json = {
      'pills': [
        {
          'id': 'p0',
          'status': 'unknown',
          'drug': null,
          'choices': [],
          'candidates': [
            {'code': 'K-040424', 'score': 0.25, 'name_ko': '맥스디스정'},
          ],
        },
      ],
    };
    final pill = IdentifyResponse.fromJson(json).pills.first;
    expect(pill.drug, isNull);
    expect(pill.showDrugName, isFalse);
  });

  test('outside_catalog keeps the read imprint and hides the drug', () {
    const json = {
      'pills': [
        {
          'status': 'unknown',
          'message_key': 'outside_catalog',
          'message_params': {'text': 'ALP'},
          'drug': {'code': 'K-000001', 'name_ko': '숨김'},
          'imprint': {'text': 'ALP'},
        },
      ],
    };
    final pill = IdentifyResponse.fromJson(json).pills.first;
    expect(pill.drug, isNull);
    expect(pill.showDrugName, isFalse);
    expect(pill.messageKey, 'outside_catalog');
    expect(pill.messageParamText, 'ALP');
    expect(pill.imprintText, 'ALP');
  });

  test('parses legacy ensemble identify_crop JSON', () {
    const json = {
      'detections': [
        {'code': 'K-004378', 'score': 0.886},
      ],
      'agreement': 'imprint_led',
      'drug': {
        'code': 'K-004378',
        'name_ko': '타이레놀정500mg',
      },
    };

    final r = IdentifyResponse.fromJson(json);
    expect(r.pills, hasLength(1));
    expect(r.pills.first.candidates.first.kCode, 'K-004378');
  });

  test('picks Korean or English drug names by language', () {
    const drug = DrugSummary(
      code: 'K-004378',
      nameKo: '타이레놀정500mg',
      nameEn: 'Tylenol Tab. 500mg',
    );
    expect(drug.displayNameFor('ko'), '타이레놀정500mg');
    expect(drug.displayNameFor('en'), 'Tylenol Tab. 500mg');
    expect(drug.displayNameFor('ja'), 'Tylenol Tab. 500mg');
  });

  test('empty pills payload stays empty', () {
    final r = IdentifyResponse.fromJson({'n_pills': 0, 'pills': []});
    expect(r.pills, isEmpty);
  });

  test('national imprint match stays unsure and selectable', () {
    final pill = IdentifyResponse.fromJson({
      'pills': [
        {
          'status': 'unsure',
          'source': 'national_list',
          'message_key': 'tied',
          'drug': {
            'code': 'N-202001046',
            'name_ko': '알피티딘정 20mg',
            'name_en': 'RPT Tab.',
            'catalogue': 'national',
            'image_url': '/v1/drug/N-202001046/image',
          },
          'choices': [],
          'national': {'text': 'RPT20'},
          'box': [10, 20, 30, 40],
        },
      ],
    }).pills.first;

    expect(pill.isNationalList, isTrue);
    expect(pill.status, PillStatus.unsure);
    expect(pill.showDrugName, isTrue);
    expect(pill.selectableCodes, ['N-202001046']);
    expect(pill.drug?.imageUrl, '/v1/drug/N-202001046/image');
    expect(pill.nationalNote, 'RPT20');
    expect(pill.boxFormValue, '10,20,30,40');
  });

  test('parses image size and national pair_exact', () {
    final r = IdentifyResponse.fromJson({
      'n_pills': 1,
      'image': {'width': 847, 'height': 1505},
      'pills': [
        {
          'status': 'unsure',
          'source': 'national_list',
          'national': {'match': 'pair_exact', 'text': '125|KK'},
          'drug': {'code': 'N-123', 'name_ko': '테스트'},
          'box': [1, 2, 3, 4],
        },
      ],
    });
    expect(r.imageWidth, 847);
    expect(r.imageHeight, 1505);
    expect(r.pills.first.isNationalPairExact, isTrue);
  });

  test('keeps server choice order and hides fit as a score', () {
    final pill = IdentifyResponse.fromJson({
      'pills': [
        {
          'status': 'unsure',
          'reason': 'national_twin',
          'message_key': 'tied',
          'choices': ['N-second', 'N-first'],
          'candidates': [
            {'code': 'N-first', 'score': 0.9, 'fit': 0.2, 'name_ko': '첫째'},
            {'code': 'N-second', 'score': 0.1, 'fit': 0.9, 'name_ko': '둘째'},
          ],
          'ocr': {'face_kind': 'LOGO'},
          'appearance': {
            'measured': {'reliable': false, 'clipped': true},
          },
        },
      ],
    }).pills.first;

    expect(pill.selectableCodes, ['N-second', 'N-first']);
    expect(pill.candidates.first.fit, 0.2);
    expect(pill.candidates.last.fit, 0.9);
    expect(pill.isNationalTwin, isTrue);
    expect(pill.needsOtherSideFace, isTrue);
    expect(pill.appearanceClipped, isTrue);
    expect(pill.appearanceUnreliable, isTrue);
    expect(pill.showOtherSideAction, isTrue);
  });

  test('blank and score faces ask for the other side', () {
    IdentifiedPill face(String kind) => IdentifyResponse.fromJson({
      'pills': [
        {
          'status': 'confirmed',
          'ocr': {'face_kind': kind},
          'drug': {'code': 'K-1', 'name_ko': '약'},
        },
      ],
    }).pills.first;

    expect(face('BLANK').needsOtherSideFace, isTrue);
    expect(face('SCORE_ONLY').needsOtherSideFace, isTrue);
    expect(face('IMPRINT').needsOtherSideFace, isFalse);
    expect(face('IMPRINT').showOtherSideAction, isFalse);
  });

  test('parses DUR unknown_codes', () {
    final d = DurCheckResponse.fromJson({
      'enabled': true,
      'items': {},
      'unknown_codes': ['N-999', '202001046'],
    });
    expect(d.unknownCodes, ['N-999', '202001046']);
  });
}
