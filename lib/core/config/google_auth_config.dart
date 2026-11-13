/// Configuration for Google OAuth & Google Drive Cloud Sync
class GoogleAuthConfig {
  GoogleAuthConfig._();

  /// The OAuth 2.0 Web Application Client ID from Google Cloud Console
  /// (e.g. '1234567890-abcdef.apps.googleusercontent.com').
  ///
  /// Can be set here as default, or configured dynamically by the user in app settings.
  static const String defaultServerClientId =
      '879746739863-0eictr183t1rh73to6cme891ogdo0qur.apps.googleusercontent.com';

  /// Web client IDs that were deleted from Google Cloud Console. Older builds
  /// saved the ID they used into app settings, so a saved value on this list
  /// must be ignored in favour of [defaultServerClientId].
  static const Set<String> retiredServerClientIds = {
    '879746739863-9l6eks9fvu0jg0d194mejg4p8cg7i12g.apps.googleusercontent.com',
    '879746739863-af2rv6mstrptpisldkds70ic9rcd0ju1.apps.googleusercontent.com',
  };
}
