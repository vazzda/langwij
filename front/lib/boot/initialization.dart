import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/shared/app/config/config.dart';
import 'package:langwij/shared/app/database/database.dart';
import 'package:langwij/shared/app/validators/validators.dart';
import 'package:langwij/shared/dev_section/dev_section.dart';

class AppInitialization {
  const AppInitialization._();

  static late final LanguageSettings savedLanguageSettings;
  static late final bool isLanguageConfigured;

  static Future<void> run() async {
    WidgetsFlutterBinding.ensureInitialized();

    final db = await DatabaseService.openEagerly();

    savedLanguageSettings = await ConfigService.loadEagerly(db);

    await _validateBundledDataInDebugBuild();

    FlutterNativeSplash.preserve(widgetsBinding: WidgetsBinding.instance);

    isLanguageConfigured = await ConfigService.hasConfiguredLanguages();
    await FlesselDevGate.init(
      load: DevSectionService.load,
      save: DevSectionService.save,
    );
  }

  /// Checks the data files of the chosen languages at launch, in debug
  /// builds only. The files are bundled with the app and cannot change once
  /// it is built, so a built app has nothing new to check.
  static Future<void> _validateBundledDataInDebugBuild() async {
    if (!kDebugMode) return;

    await StartupValidationService.validate(
      targetLang: savedLanguageSettings.targetLang,
      nativeLang: savedLanguageSettings.nativeLang,
    );
  }

  static void removeSplash() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
    });
  }
}
