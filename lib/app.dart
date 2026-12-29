import 'package:material_ui/material_ui.dart';

import 'package:kioclex/data/progress_store.dart';
// 웹에서는 iframe 화면을, 휴대폰에서는 webview 화면을 쓴다.
import 'package:kioclex/screens/wordbook_screen.dart'
    if (dart.library.js_interop) 'package:kioclex/screens/wordbook_screen_web.dart';

/// HTML의 바탕색과 같은 값.
const Color paperColor = Color(0xFFFFFDF6);

class KioApp extends StatelessWidget {
  const KioApp({super.key, required this.store});

  final ProgressStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '키오의 영어 단어장',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(scaffoldBackgroundColor: paperColor),
      home: WordBookScreen(store: store),
    );
  }
}