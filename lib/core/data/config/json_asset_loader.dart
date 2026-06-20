import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Loads and decodes JSON assets from Flutter's root bundle.
class JsonAssetLoader {
  const JsonAssetLoader();

  Future<Object?> load(String assetPath) async {
    final text = await rootBundle.loadString(assetPath);
    return jsonDecode(text);
  }
}
