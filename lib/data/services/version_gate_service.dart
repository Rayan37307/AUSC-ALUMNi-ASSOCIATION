import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Minimum supported build, baked into the app as a safety net. The live
/// value lives in the `app_version` table (see `supabase_app_version.sql`);
/// the server value wins when it is higher. Raise it whenever a release
/// should retire older builds.
class VersionGateService {
  VersionGateService._();

  static final VersionGateService instance = VersionGateService._();

  static const int fallbackMinVersionCode = 10;

  static const String playUrl =
      'https://play.google.com/store/apps/details?id=com.ausc.alumni';

  int currentVersionCode = 0;
  int minimumVersionCode = fallbackMinVersionCode;
  bool blocked = false;
  bool checked = false;

  /// Returns true when the installed build is below the minimum.
  Future<bool> check() async {
    try {
      final info = await PackageInfo.fromPlatform();
      // Web builds have no build number; never gate them.
      final parsed = int.tryParse(info.buildNumber);
      if (parsed == null) {
        checked = true;
        blocked = false;
        return false;
      }
      currentVersionCode = parsed;

      int serverMin = 0;
      try {
        final rows = await Supabase.instance.client
            .from('app_version')
            .select('min_version_code')
            .limit(1);
        final row = rows.isEmpty ? null : rows.first as Map<String, dynamic>;
        serverMin = (row?['min_version_code'] as num?)?.toInt() ?? 0;
      } catch (_) {
        // Offline, or the table has not been migrated yet: the baked-in
        // minimum still applies.
      }
      minimumVersionCode =
          serverMin > fallbackMinVersionCode ? serverMin : fallbackMinVersionCode;
      blocked = currentVersionCode < minimumVersionCode;
    } catch (_) {
      // Never brick the app on a gate error: fall back to the baked-in
      // minimum, and only block when the build number is known.
      minimumVersionCode = fallbackMinVersionCode;
      blocked = currentVersionCode > 0 && currentVersionCode < minimumVersionCode;
    }
    checked = true;
    return blocked;
  }
}
