import 'package:shared_preferences/shared_preferences.dart';

/// 외웠어 / 헷갈려 기록. HTML이 보낸 JSON 문자열을 그대로 보관한다.
class ProgressStore {
  ProgressStore(this._prefs);

  static const String _key = 'vocab-progress-v1';
  final SharedPreferences _prefs;

  String? load() => _prefs.getString(_key);

  Future<void> save(String json) => _prefs.setString(_key, json);
}
