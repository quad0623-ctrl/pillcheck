import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:pillcheck/config/api_config.dart';
import 'package:pillcheck/models/identify_models.dart';

class PillCheckApiException implements Exception {
  PillCheckApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class PillCheckApi {
  PillCheckApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<IdentifyResponse> identify(File imageFile) async {
    if (ApiConfig.useMock) {
      return _mockResponse();
    }

    final base = ApiConfig.baseUrl.replaceAll(RegExp(r'/+$'), '');
    final path = ApiConfig.identifyPath.startsWith('/')
        ? ApiConfig.identifyPath
        : '/${ApiConfig.identifyPath}';
    final uri = Uri.parse('$base$path');
    final request = http.MultipartRequest('POST', uri)
      ..files.add(
        await http.MultipartFile.fromPath(
          ApiConfig.multipartField,
          imageFile.path,
        ),
      );

    final streamed = await _client.send(request);
    final body = await streamed.stream.bytesToString();

    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      throw PillCheckApiException(
        'Server error (${streamed.statusCode}): $body',
      );
    }

    final json = jsonDecode(body) as Map<String, dynamic>;
    return IdentifyResponse.fromJson(json);
  }

  IdentifyResponse _mockResponse() {
    return IdentifyResponse(
      demo: true,
      catalogSize: 30,
      catalogId: 'aihub_30_demo',
      modelVersion: 'mock',
      detections: [
        PillDetection(
          pillIndex: 0,
          candidates: const [
            PillCandidate(
              rank: 1,
              kCode: 'K-007024',
              name: '훼스탈플러스정',
              score: 0.70,
            ),
            PillCandidate(
              rank: 2,
              kCode: 'K-004378',
              name: '타이레놀정500mg',
              score: 0.18,
            ),
            PillCandidate(
              rank: 3,
              kCode: 'K-004442',
              name: '징카민정 40mg',
              score: 0.06,
            ),
          ],
        ),
      ],
    );
  }

  /// `GET /v1/health` on ensemble server.
  Future<bool> checkHealth() async {
    if (ApiConfig.useMock) return true;
    final base = ApiConfig.baseUrl.replaceAll(RegExp(r'/+$'), '');
    final path = ApiConfig.healthPath.startsWith('/')
        ? ApiConfig.healthPath
        : '/${ApiConfig.healthPath}';
    final uri = Uri.parse('$base$path');
    try {
      final res = await _client.get(uri).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return false;
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      return json['ok'] == true || json['status'] == 'ok';
    } catch (_) {
      return false;
    }
  }

  void dispose() => _client.close();
}
