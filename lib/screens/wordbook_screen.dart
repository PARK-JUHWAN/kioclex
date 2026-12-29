import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import 'package:kioclex/app.dart';
import 'package:kioclex/data/progress_store.dart';

/// 단어장 화면. 화면과 동작은 assets/vocab_final.html 에 있고,
/// 여기서는 기록 저장과 뒤로가기만 연결한다.
class WordBookScreen extends StatefulWidget {
  const WordBookScreen({super.key, required this.store});

  final ProgressStore store;

  @override
  State<WordBookScreen> createState() => _WordBookScreenState();
}

class _WordBookScreenState extends State<WordBookScreen> {
  late final WebViewController _web;

  /// 저장된 기록을 넣기 전에는 화면을 가려 둔다. (빈 기록으로 덮어쓰지 않도록)
  bool _ready = false;

  /// 시스템 글자 배율. 화면이 버틸 수 있게 1.0~1.3 으로 제한한다.
  double _textScale = 1;

  @override
  void initState() {
    super.initState();
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(paperColor)
      ..enableZoom(false)
      ..addJavaScriptChannel(
        'Store',
        onMessageReceived: (message) => widget.store.save(message.message),
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) => _restore(),
          // 앱 안의 파일만 연다.
          onNavigationRequest: (request) => request.url.startsWith('file:')
              ? NavigationDecision.navigate
              : NavigationDecision.prevent,
          // iOS가 메모리 때문에 화면을 내리면 다시 불러온다.
          onWebResourceError: (error) {
            if (error.errorType ==
                WebResourceErrorType.webContentProcessTerminated) {
              setState(() => _ready = false);
              _web.reload();
            }
          },
        ),
      )
      ..loadFlutterAsset('assets/vocab_final.html');

    final platform = _web.platform;
    if (platform is WebKitWebViewController) {
      platform.setAllowsBackForwardNavigationGestures(true);
    }
  }

  /// 처음 한 번, 그리고 시스템 글자 크기가 바뀔 때마다 불린다.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 19 는 HTML의 기본 글자 크기.
    final scale = MediaQuery.textScalerOf(context).scale(19) / 19;
    _textScale = scale.clamp(1.0, 1.3).toDouble();
    if (_ready) _applyTextScale();
  }

  Future<void> _applyTextScale() async {
    final platform = _web.platform;
    // 안드로이드 WebView 자체 배율은 100%로 고정해 두 번 커지지 않게 한다.
    if (platform is AndroidWebViewController) await platform.setTextZoom(100);
    await _web.runJavaScript('setTextScale($_textScale)');
  }

  Future<void> _restore() async {
    try {
      final saved = widget.store.load();
      if (saved != null) {
        await _web.runJavaScript('restore(${jsonEncode(saved)})');
      }
      await _applyTextScale();
    } finally {
      if (mounted) setState(() => _ready = true);
    }
  }

  /// 안드로이드 뒤로가기: 첫 화면이 아니면 첫 화면으로, 첫 화면이면 앱 종료.
  Future<void> _back() async {
    final handled = await _web.runJavaScriptReturningResult('appBack()');
    if (handled.toString() != 'true') await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final webView = WebViewWidget(controller: _web);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _back();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              // iOS는 HTML이 안전 영역을 직접 비운다.
              defaultTargetPlatform == TargetPlatform.android
                  ? SafeArea(child: webView)
                  : webView,
              if (!_ready) const ColoredBox(color: paperColor),
            ],
          ),
        ),
      ),
    );
  }
}
