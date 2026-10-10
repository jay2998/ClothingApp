import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  static const String _keyToken = 'zeescents_token';
  static const String _keyGuestCart = 'zeescents_guest_cart';
  static const String _keyUser = 'zeescents_user';
  static const String _keyThemeMode = 'almina_theme_mode';

  static SharedPreferences? _prefs;
  static String? _cachedGuestCart;
  static String? _cachedToken;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    _cachedGuestCart = _prefs?.getString(_keyGuestCart);
    if (_cachedGuestCart == null || _cachedGuestCart!.isEmpty) {
      _cachedGuestCart = const Uuid().v4();
      await _prefs?.setString(_keyGuestCart, _cachedGuestCart!);
    }
    _cachedToken = _prefs?.getString(_keyToken);
  }

  static String? getToken() {
    _cachedToken ??= _prefs?.getString(_keyToken);
    return _cachedToken;
  }

  static Future<void> setToken(String? token) async {
    _cachedToken = token;
    if (token == null || token.isEmpty) {
      await _prefs?.remove(_keyToken);
    } else {
      await _prefs?.setString(_keyToken, token);
    }
  }

  static String getOrCreateGuestCartToken() {
    if (_cachedGuestCart != null && _cachedGuestCart!.isNotEmpty) {
      return _cachedGuestCart!;
    }
    String? token = _prefs?.getString(_keyGuestCart);
    if (token == null || token.isEmpty) {
      token = const Uuid().v4();
      _prefs?.setString(_keyGuestCart, token);
    }
    _cachedGuestCart = token;
    return token;
  }

  static Future<void> saveUserJson(String jsonStr) async {
    await _prefs?.setString(_keyUser, jsonStr);
  }

  static String? getUserJson() {
    return _prefs?.getString(_keyUser);
  }

  static Future<void> clearSession() async {
    _cachedToken = null;
    await _prefs?.remove(_keyToken);
    await _prefs?.remove(_keyUser);
  }

  /// The stored theme preference as the [ThemeMode] name ("system", "light" or
  /// "dark"), or null when the shopper has never chosen one.
  static String? getThemeModeName() => _prefs?.getString(_keyThemeMode);

  static Future<void> setThemeModeName(String name) async {
    await _prefs?.setString(_keyThemeMode, name);
  }
}
