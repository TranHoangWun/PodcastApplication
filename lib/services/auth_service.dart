import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive/hive.dart';
import 'package:summerpodcast/services/player_controller.dart';

import '../models/token_model.dart';
import '../models/user_lite.dart';
import '../models/local_user.dart';
import '../services/audio_service.dart';

class AuthService {
  static const _baseUrl = 'https://dummyjson.com/auth';
  static const _keyAccessToken = 'accessToken';
  static const _keyRefreshToken = 'refreshToken';
  static const _keyIsLoggedIn = 'isLoggedIn';
  static const _keyCurrentUser = 'currentUser';
  //static const _keyLocalUsers = 'localUsers';
  static Box<LocalUser> get _usersBox => Hive.box<LocalUser>('usersBox');
  // -----------------------
  // LOGIN DUMMYJSON
  // -----------------------
  static Future<TokenModel?> _loginDummyJson(
      String username, String password) async {
    final url = Uri.parse('$_baseUrl/login');

    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );

    if (res.statusCode == 200) {
      final json = jsonDecode(res.body);
      final token = TokenModel.fromJson(json);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyAccessToken, token.accessToken);
      await prefs.setString(_keyRefreshToken, token.refreshToken);

      return token;
    }

    return null;
  }

  // -----------------------
  // LẤY PROFILE TỪ DUMMYJSON
  // -----------------------
  static Future<UserLite?> _getProfileFromApi() async {
    final prefs = await SharedPreferences.getInstance();
    final accessToken = prefs.getString(_keyAccessToken);
    if (accessToken == null) return null;

    final url = Uri.parse('$_baseUrl/me');

    final res = await http.get(
      url,
      headers: {'Authorization': 'Bearer $accessToken'},
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return UserLite.fromJson(data);
    }

    return null;
  }

  // -----------------------
  // LƯU / LẤY USER HIỆN TẠI
  // -----------------------
  static Future<void> saveCurrentUser(UserLite user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCurrentUser, jsonEncode(user.toJson()));
    await prefs.setBool(_keyIsLoggedIn, true);
  }

  static Future<UserLite?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_keyCurrentUser);
    if (jsonStr == null) return null;
    final map = jsonDecode(jsonStr) as Map<String, dynamic>;
    return UserLite.fromJson(map);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  // -----------------------
  // USER LOCAL (ĐĂNG KÝ)
  // -----------------------
  /*static Future<void> addLocalUser(LocalUser user) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_keyLocalUsers) ?? [];
    list.add(jsonEncode(user.toJson()));
    await prefs.setStringList(_keyLocalUsers, list);
  }

  static Future<LocalUser?> findLocalUser(
      String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_keyLocalUsers) ?? [];
    for (final item in list) {
      final map = jsonDecode(item) as Map<String, dynamic>;
      final user = LocalUser.fromJson(map);
      if (user.username == username && user.password == password) {
        return user;
      }
    }
    return null;
  }
  */
  // USER LOCAL (ĐĂNG KÝ) - dùng Hive
  // -----------------------
  static Future<void> addLocalUser(LocalUser user) async {
    // key là id, value là LocalUser
    // await _usersBox.put(user.id, user);
    await _usersBox.add(user);
  }

  static Future<LocalUser?> findLocalUser(
      String username, String password) async {
    for (final user in _usersBox.values) {
      print('Stored: ${user.username} / ${user.password}');
      if (user.username == username && user.password == password) {
        return user;
      }
    }
    return null;
  }
  // -----------------------
  // LOGIN TỔNG (API + LOCAL)
  // -----------------------
  static Future<UserLite?> login(String username, String password) async {
    // 1. Thử DummyJSON trước
    final token = await _loginDummyJson(username, password);
    if (token != null) {
      final profile = await _getProfileFromApi();
      if (profile != null) {
        await saveCurrentUser(profile);
        return profile;
      }
    }

    // 2. Nếu API FAIL → thử user local
    final localUser = await findLocalUser(username, password);
    if (localUser != null) {
      final userLite = UserLite(
        id: localUser.id,
        username: localUser.username,
        firstName: localUser.fullName,
        lastName: '',
        email: localUser.email,
        image: '',
        role: 'local',
      );
      await saveCurrentUser(userLite);
      return userLite;
    }

    return null;
  }

  // -----------------------
  // ĐĂNG KÝ LOCAL
  // -----------------------
  static Future<void> registerLocalUser({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final newUser = LocalUser(
      // id: DateTime.now().millisecondsSinceEpoch,
        id: 0, // chỉ là field, KHÔNG dùng làm key
      username: email,
      fullName: fullName,
      email: email,
      password: password,
    );
    await addLocalUser(newUser);
  }

  // -----------------------
  // LOGOUT
  // -----------------------
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyAccessToken);
    await prefs.remove(_keyRefreshToken);
    await prefs.remove(_keyCurrentUser);
    await prefs.setBool(_keyIsLoggedIn, false);
    await AudioService.player.stop();   // dừng audio
    PlayerController.clear();       // reset mini player
  }
}
