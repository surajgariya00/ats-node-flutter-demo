import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

String get backendBaseUrl {
  const port = 8787;
  if (kIsWeb) return 'http://localhost:$port';
  if (Platform.isAndroid) return 'http://10.0.2.2:$port';
  return 'http://localhost:$port';
}
