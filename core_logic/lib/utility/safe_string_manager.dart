import 'package:core_flutter/core/localization/hb_localization_delegate.dart';
import 'package:core_flutter/core/localization/string_manager.dart';
import 'package:flutter/foundation.dart';

/// [StringManager] that returns the key itself when a string is missing.
///
/// The base class returns `null` for an unknown key, which crashes on the
/// `String` return type. That happens whenever a key is added to `en.json`
/// while the app is running, since hot restart keeps the old asset bundle.
class SafeStringManager extends StringManager {
  @override
  String getText(
      {required String key, List<String>? params, bool fromCore = false}) {
    final Object? value =
        fromCore ? selectedLanguageCore[key] : selectedLanguageFeatures[key];
    if (value is! String) {
      debugPrint('SafeStringManager: missing string for key "$key"');
      return key;
    }
    var text = value;
    if (params != null) {
      for (var i = 1; i < params.length + 1; i++) {
        text = text.replaceAll('%$i', params[i - 1]);
      }
    }
    return text;
  }
}
