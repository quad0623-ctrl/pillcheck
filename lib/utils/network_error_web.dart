import 'package:http/http.dart';

bool isOfflineError(Object error) => error is ClientException;
