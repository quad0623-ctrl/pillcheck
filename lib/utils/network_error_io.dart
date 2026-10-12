import 'dart:io';

import 'package:http/http.dart';

bool isOfflineError(Object error) {
  return error is SocketException ||
      error is HttpException ||
      error is ClientException;
}
