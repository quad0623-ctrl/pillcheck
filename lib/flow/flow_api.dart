import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:pillcheck/config/api_config.dart';

/// Time limits of `/ui` (TIMEOUT_MS).
abstract final class FlowTimeouts {
  static const identify = Duration(seconds: 150);
  static const sides = Duration(seconds: 150);
  static const dur = Duration(seconds: 60);
  static const explain = Duration(seconds: 15);
  static const feedback = Duration(seconds: 15);
}

/// A failed request, sorted the way `/ui` sorts it (failText / canResend).
class FlowRequestError implements Exception {
  FlowRequestError({
    this.http,
    this.detail = '',
    this.retryAfter,
    this.timeout = false,
    this.badBody = false,
  });

  /// HTTP status; null when the server was not reached.
  final int? http;

  /// The server's detail: picks the message, never shown.
  final String detail;
  final int? retryAfter;
  final bool timeout;
  final bool badBody;

  bool get canResend =>
      timeout || http == null || badBody || http! >= 500 || http == 429;

  @override
  String toString() => 'FlowRequestError(http: $http, timeout: $timeout)';
}

/// Thrown when Cancel (or a newer request) stopped the wait.
class FlowCancelled implements Exception {
  const FlowCancelled();
}

/// Lets Cancel abort a request in flight: the request's client is closed.
class FlowCancelToken {
  final List<http.Client> _clients = [];
  bool _cancelled = false;

  bool get cancelled => _cancelled;

  http.Client _client() {
    final c = http.Client();
    if (_cancelled) {
      c.close();
    } else {
      _clients.add(c);
    }
    return c;
  }

  void cancel() {
    _cancelled = true;
    for (final c in _clients) {
      c.close();
    }
    _clients.clear();
  }
}

/// The photo as it is sent: a JPEG (or PNG) from the phone's camera or gallery.
class FlowUpload {
  const FlowUpload(this.bytes, this.name);

  final Uint8List bytes;
  final String name;

  MediaType get mediaType {
    final lower = name.toLowerCase();
    if (lower.endsWith('.png')) return MediaType('image', 'png');
    if (lower.endsWith('.webp')) return MediaType('image', 'webp');
    return MediaType('image', 'jpeg');
  }
}

/// Raw JSON calls of `/ui`. Answers stay maps, so the screen reads every field the page reads.
class FlowApi {
  FlowApi({String? baseUrl})
      : base = (baseUrl ?? ApiConfig.baseUrl).replaceAll(RegExp(r'/+$'), '');

  final String base;

  Map<String, String> get _auth => ApiConfig.apiKey.isEmpty
      ? const {}
      : {ApiConfig.apiKeyHeader: ApiConfig.apiKey};

  String officialPhotoUrl(String code) =>
      '$base/v1/drug/${Uri.encodeComponent(code)}/image';

  Future<Map<String, dynamic>> identify(
    FlowUpload photo,
    FlowCancelToken cancel,
  ) {
    final req = http.MultipartRequest('POST', Uri.parse('$base${ApiConfig.identifyPath}'))
      ..headers.addAll(_auth)
      ..files.add(http.MultipartFile.fromBytes(
        ApiConfig.multipartField,
        photo.bytes,
        filename: photo.name,
        contentType: photo.mediaType,
      ));
    return _send(req, FlowTimeouts.identify, cancel);
  }

  Future<Map<String, dynamic>> identifySides(
    FlowUpload front,
    List<num> box,
    FlowUpload back,
    FlowCancelToken cancel,
  ) {
    final req = http.MultipartRequest('POST', Uri.parse('$base${ApiConfig.identifySidesPath}'))
      ..headers.addAll(_auth)
      ..fields['front_box'] = box.join(',')
      ..files.add(http.MultipartFile.fromBytes('front', front.bytes,
          filename: 'front${_ext(front)}', contentType: front.mediaType))
      ..files.add(http.MultipartFile.fromBytes('back', back.bytes,
          filename: 'back${_ext(back)}', contentType: back.mediaType));
    return _send(req, FlowTimeouts.sides, cancel);
  }

  /// One `/v1/dur/check` (at most 10 codes).
  Future<Map<String, dynamic>> durCheck(
    List<String> codes,
    FlowCancelToken cancel,
  ) {
    final req = http.Request('POST', Uri.parse('$base${ApiConfig.durCheckPath}'))
      ..headers.addAll({..._auth, 'Content-Type': 'application/json'})
      ..body = jsonEncode({'codes': codes});
    return _send(req, FlowTimeouts.dur, cancel);
  }

  /// One `/v1/dur/explain` (at most 10 codes): plain texts the server wrote ahead for each drug's
  /// own warnings, in `ko` or `en`.
  Future<Map<String, dynamic>> durExplain(
    List<String> codes,
    String lang,
    FlowCancelToken cancel,
  ) {
    final req = http.Request('POST', Uri.parse('$base${ApiConfig.durExplainPath}'))
      ..headers.addAll({..._auth, 'Content-Type': 'application/json'})
      ..body = jsonEncode({'codes': codes, 'lang': lang});
    return _send(req, FlowTimeouts.explain, cancel);
  }

  /// Best effort: the choice still shows when this fails.
  Future<void> feedback(Map<String, dynamic> body) async {
    final client = http.Client();
    try {
      await client
          .post(
            Uri.parse('$base${ApiConfig.feedbackPath}'),
            headers: {..._auth, 'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(FlowTimeouts.feedback);
    } catch (_) {
      // ignored, as on the page
    } finally {
      client.close();
    }
  }

  static String _ext(FlowUpload u) {
    final lower = u.name.toLowerCase();
    if (lower.endsWith('.png')) return '.png';
    if (lower.endsWith('.webp')) return '.webp';
    return '.jpg';
  }

  Future<Map<String, dynamic>> _send(
    http.BaseRequest req,
    Duration limit,
    FlowCancelToken cancel,
  ) async {
    final client = cancel._client();
    http.Response res;
    try {
      final streamed = await client.send(req).timeout(limit);
      res = await http.Response.fromStream(streamed).timeout(limit);
    } on TimeoutException {
      client.close();
      if (cancel.cancelled) throw const FlowCancelled();
      throw FlowRequestError(timeout: true);
    } catch (e) {
      if (cancel.cancelled) throw const FlowCancelled();
      throw FlowRequestError();
    } finally {
      client.close();
    }
    if (cancel.cancelled) throw const FlowCancelled();
    final text = utf8.decode(res.bodyBytes, allowMalformed: true);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      var detail = text.length > 200 ? text.substring(0, 200) : text;
      try {
        final d = (jsonDecode(text) as Map)['detail'];
        detail = d is String ? d : jsonEncode(d);
      } catch (_) {}
      throw FlowRequestError(
        http: res.statusCode,
        detail: detail,
        retryAfter: retryAfterSeconds(res.headers['retry-after']),
      );
    }
    try {
      final body = jsonDecode(text);
      if (body is Map<String, dynamic>) return body;
    } catch (_) {}
    throw FlowRequestError(http: res.statusCode, badBody: true);
  }
}

/// Retry-After: seconds or an HTTP date -> whole seconds (1..600), else null.
int? retryAfterSeconds(String? h) {
  if (h == null || h.trim().isEmpty) return null;
  final n = int.tryParse(h.trim());
  int? s = n;
  if (s == null) {
    try {
      s = (parseHttpDate(h).difference(DateTime.now()).inMilliseconds / 1000)
          .ceil();
    } catch (_) {
      return null;
    }
  }
  return s.clamp(1, 600);
}
