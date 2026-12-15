import 'package:package_info_plus/package_info_plus.dart';

/// Reads the version of the installed app from the platform.
class AppVersionRepository {
  static const String _buildNumberSeparator = '+';

  /// The version with its build number, as "1.1.6+13".
  Future<String> readVersionWithBuildNumber() async {
    final packageInfo = await PackageInfo.fromPlatform();
    return '${packageInfo.version}'
        '$_buildNumberSeparator'
        '${packageInfo.buildNumber}';
  }
}
