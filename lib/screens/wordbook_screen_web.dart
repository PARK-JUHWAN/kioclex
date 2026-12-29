import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

import 'package:kioclex/data/progress_store.dart';

/// 웹에서 확인할 때 쓰는 화면. 기록은 HTML이 브라우저에 직접 저장한다.
class WordBookScreen extends StatelessWidget {
  const WordBookScreen({super.key, required this.store});

  final ProgressStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: HtmlElementView.fromTagName(
        tagName: 'iframe',
        onElementCreated: (element) {
          final frame = element as web.HTMLIFrameElement;
          frame.src = 'assets/assets/vocab_final.html';
          frame.style.border = 'none';
          frame.style.width = '100%';
          frame.style.height = '100%';
        },
      ),
    );
  }
}