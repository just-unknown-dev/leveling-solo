import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Loads and decodes JSON assets from Flutter's root bundle.
class JsonAssetLoader {
  const JsonAssetLoader();

  Future<Object?> load(String assetPath) async {
    var text = await rootBundle.loadString(assetPath);
    // Some editors save JSON with a UTF-8 byte-order mark.
    if (text.startsWith('﻿')) text = text.substring(1);
    return jsonDecode(text);
  }
}
