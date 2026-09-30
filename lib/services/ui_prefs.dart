import 'package:shared_preferences/shared_preferences.dart';

abstract final class UiPrefs {
  static const _galleryFrameHint = 'ui_gallery_frame_hint_v1';
  static const _firstSaveCoach = 'ui_first_save_coach_v1';

  static Future<bool> shouldShowGalleryFrameHint() async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool(_galleryFrameHint) ?? false);
  }

  static Future<void> markGalleryFrameHintSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_galleryFrameHint, true);
  }

  /// Returns true the first time only (and marks seen).
  static Future<bool> consumeFirstSaveCoachmark() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_firstSaveCoach) ?? false) return false;
    await prefs.setBool(_firstSaveCoach, true);
    return true;
  }
}
