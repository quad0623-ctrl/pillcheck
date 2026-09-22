import 'package:flutter_test/flutter_test.dart';
import 'package:pillcheck/models/identify_models.dart';

void main() {
  test('parses ensemble identify_crop JSON', () {
    const json = {
      'detections': [
        {'code': 'K-004378', 'score': 0.886},
        {'code': 'K-019553', 'score': 0.013},
      ],
      'agreement': 'imprint_led',
      'imprint_text': 'TYLENOL',
      'imprint_confirms': true,
      'drug': {
        'code': 'K-004378',
        'name_ko': '타이레놀정500mg',
        'name_en': 'Tylenol Tab. 500mg',
        'item_seq': '199303108',
        'shape': '장방형',
        'color1': '하양',
      },
    };

    final r = IdentifyResponse.fromJson(json);
    expect(r.agreement, 'imprint_led');
    expect(r.agreementTier, AgreementTier.strong);
    expect(r.detections, hasLength(1));
    expect(r.detections.first.candidates, hasLength(2));
    expect(r.detections.first.candidates.first.name, '타이레놀정500mg');
    expect(r.primaryDrug?.itemSeq, '199303108');
  });
}
