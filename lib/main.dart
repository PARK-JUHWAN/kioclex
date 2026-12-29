// 키오의 영어 단어장 시작점: 저장소를 열고 앱을 띄운다.

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kioclex/app.dart';
import 'package:kioclex/data/progress_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(KioApp(store: ProgressStore(prefs)));
}
