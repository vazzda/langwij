import 'dart:convert';

import 'package:flutter/services.dart';

import '../model/language_drill_catalog.dart';

/// Reads the drills of a language from the app's bundle. The drills of a
/// language lie in one file named by the language's code; a language the
/// bundle holds no such file for has no drills.
class GroupRepository {
  static const String _drillsFilePathPrefix = 'assets/data/drills_';
  static const String _drillsFileExtension = '.json';

  /// The drills of the language [languageCode]: its drill groups, in the
  /// order of their file, and the segments its tools require. The empty
  /// catalog where the bundle holds no file of drills for the language.
  Future<LanguageDrillCatalog> loadDrillCatalog(String languageCode) async {
    final drillsFilePath =
        '$_drillsFilePathPrefix$languageCode$_drillsFileExtension';
    final assetManifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    if (!assetManifest.listAssets().contains(drillsFilePath)) {
      return LanguageDrillCatalog.empty;
    }

    final json = await rootBundle.loadString(drillsFilePath);
    return LanguageDrillCatalog.fromJson(
      jsonDecode(json) as Map<String, dynamic>,
    );
  }
}
