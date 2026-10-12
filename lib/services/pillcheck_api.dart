import 'dart:async';
import 'dart:convert';

import 'package:cross_file/cross_file.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:pillcheck/config/api_config.dart';
import 'package:pillcheck/models/dur_models.dart';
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

  Future<http.MultipartFile> _imagePart(String field, XFile file) async {
    final name = file.name.trim().isEmpty ? 'photo.jpg' : file.name.trim();
    final lower = name.toLowerCase();
    final subtype = lower.endsWith('.png')
        ? 'png'
        : lower.endsWith('.webp')
            ? 'webp'
            : 'jpeg';
    return http.MultipartFile.fromBytes(
      field,
      await file.readAsBytes(),
      filename: name,
      contentType: MediaType('image', subtype),
    );
  }

  Future<IdentifyResponse> identify(XFile imageFile) async {
    if (ApiConfig.useMock) {
      return _mockIdentifyResponse();
    }

    final uri = _uri(ApiConfig.identifyPath);
    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll(_authHeaders)
      ..files.add(await _imagePart(ApiConfig.multipartField, imageFile));

    final streamed =
        await _client.send(request).timeout(
              Duration(seconds: ApiConfig.identifyTimeoutSeconds),
            );
    final body = await streamed.stream.bytesToString();

    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      throw PillCheckApiException(
        'Server error (${streamed.statusCode})',
      );
    }

    final json = jsonDecode(body) as Map<String, dynamic>;
    return IdentifyResponse.fromJson(json);
  }

  Future<IdentifyResponse> identifySides({
    required XFile frontImage,
    required XFile backImage,
    required String frontBox,
  }) async {
    if (ApiConfig.useMock) {
      return _mockIdentifyResponse();
    }

    final request = http.MultipartRequest(
      'POST',
      _uri(ApiConfig.identifySidesPath),
    )
      ..headers.addAll(_authHeaders)
      ..fields['front_box'] = frontBox
      ..files.add(await _imagePart('front', frontImage))
      ..files.add(await _imagePart('back', backImage));

    final streamed =
        await _client.send(request).timeout(
              Duration(seconds: ApiConfig.identifyTimeoutSeconds),
            );
    final body = await streamed.stream.bytesToString();
    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      throw PillCheckApiException(
        'Server error (${streamed.statusCode})',
      );
    }
    return IdentifyResponse.fromJson(
      jsonDecode(body) as Map<String, dynamic>,
    );
  }

  Future<DurCheckResponse> checkDur(List<String> codes) async {
    if (codes.isEmpty) {
      return const DurCheckResponse(enabled: false);
    }
    if (ApiConfig.useMock) {
      return _mockDurResponse(codes);
    }

    final uri = _uri(ApiConfig.durCheckPath);
    final res = await _client
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            ..._authHeaders,
          },
          body: jsonEncode({'codes': codes.take(10).toList()}),
        )
        .timeout(Duration(seconds: ApiConfig.durCheckTimeoutSeconds));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw PillCheckApiException(
        'DUR error (${res.statusCode})',
      );
    }
    final json = jsonDecode(res.body) as Map<String, dynamic>;
    return DurCheckResponse.fromJson(json);
  }

  /// User picked a choice. Photos are not sent. Failures are ignored by the caller.
  Future<void> submitFeedback({
    required String chosen,
    required String status,
    required List<Map<String, String>> candidates,
    Map<String, String> evidence = const {},
  }) async {
    if (ApiConfig.useMock || chosen.isEmpty) return;
    final uri = _uri(ApiConfig.feedbackPath);
    await _client
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            ..._authHeaders,
          },
          body: jsonEncode({
            'chosen': chosen,
            'status': status,
            'candidates': candidates,
            'evidence': evidence,
          }),
        )
        .timeout(const Duration(seconds: 15));
  }

  Uri _uri(String path) {
    final base = ApiConfig.baseUrl.replaceAll(RegExp(r'/+$'), '');
    final p = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$base$p');
  }

  Map<String, String> get _authHeaders => ApiConfig.apiKey.isEmpty
      ? const {}
      : {ApiConfig.apiKeyHeader: ApiConfig.apiKey};

  IdentifyResponse _mockIdentifyResponse() {
    return IdentifyResponse.fromJson({
      'n_pills': 1,
      'pills': [
        {
          'id': 'p0',
          'status': 'confirmed',
          'message_key': 'confirmed',
          'message': 'Identified.',
          'drug': {
            'code': 'K-007024',
            'name_ko': '훼스탈플러스정 315mg/PTP',
            'name_en': 'Festal Plus Tab.',
            'item_seq': '199801026',
            'shape': '장방형',
            'color1': '하양',
          },
          'choices': [],
          'tied': [],
          'candidates': [
            {
              'code': 'K-007024',
              'score': 0.28,
              'voters': ['reader'],
              'name_ko': '훼스탈플러스정 315mg/PTP',
              'name_en': 'Festal Plus Tab.',
            },
          ],
          'imprint': {'text': '훼스탈PLUS', 'conf': 0.9},
          'imprint_conflict': false,
        },
      ],
      'timings_ms': {'total': 1200},
      'model_versions': {'classifier_a': 'mock'},
    });
  }

  DurCheckResponse _mockDurResponse(List<String> codes) {
    return DurCheckResponse.fromJson({
      'enabled': true,
      'items': {
        for (final c in codes)
          c: {
            'code': c,
            'listed': true,
            'name_ko': 'Demo drug',
            'warnings': [
              {
                'type': '용량주의',
                'type_en': 'Dose limit',
                'ingredient': 'demo',
                'detail': 'Mock MFDS detail',
              },
            ],
            'product': null,
          },
      },
      'interactions': [],
      'duplicates': [],
    });
  }

  Future<bool> checkHealth() async {
    if (ApiConfig.useMock) return true;
    final uri = _uri(ApiConfig.healthPath);
    try {
      final res = await _client
          .get(uri, headers: _authHeaders)
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return false;
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      return json['ok'] == true || json['status'] == 'ok';
    } catch (_) {
      return false;
    }
  }

  void dispose() => _client.close();
}
