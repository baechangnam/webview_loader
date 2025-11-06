import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import 'exit_confirm_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final WebViewController _controller;

  // 메인 URL & 허용 도메인
  final String _url = 'https://new-healingheart.vercel.app/';
  static const String _allowedHost = 'new-healingheart.vercel.app';

  bool _hasError = false;   // WebView 로딩/JS 에러 상태
  bool _isLoading = true;   // 페이지 로딩 인디케이터용

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFFFFFFF))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            setState(() {
              _isLoading = true;
              _hasError = false; // 새 페이지 들어갈 때 에러 상태 초기화
            });
          },
          onPageFinished: (url) async {
            setState(() {
              _isLoading = false;
            });

            // Vercel 기본 에러 페이지 감지
            try {
              final result = await _controller.runJavaScriptReturningResult(
                "document.body.innerText",
              );

              final bodyText = result.toString().toLowerCase();

              if (bodyText
                  .contains('application error: a client-side exception')) {
                debugPrint('DETECTED: Vercel application error page');
                setState(() {
                  _hasError = true;
                });
              }
            } catch (e) {
              debugPrint('JS read error: $e');
            }
          },
          onNavigationRequest: (request) {
            final url = request.url;
            final uri = Uri.parse(url);

            // 1) 전화 / 메일 / SMS
            if (url.startsWith('tel:') ||
                url.startsWith('mailto:') ||
                url.startsWith('sms:')) {
              _launchExternal(url);
              return NavigationDecision.prevent;
            }

            // 2) 카카오톡 / 카카오 로그인
            if (url.startsWith('kakaolink://') ||
                url.startsWith('kakaokompassauth://')) {
              _launchExternal(url);
              return NavigationDecision.prevent;
            }

            // 3) 결제 관련 스킴
            if (url.startsWith('intent://') ||
                url.startsWith('ispmobile://') ||
                url.startsWith('kftc-bankpay://')) {
              _launchExternal(url);
              return NavigationDecision.prevent;
            }

            // 4) 내 도메인은 웹뷰 안에서 계속
            if (uri.host == _allowedHost) {
              return NavigationDecision.navigate;
            }

            // 5) 그 외 외부 링크는 브라우저 / 외부 앱으로
            _launchExternal(url);
            return NavigationDecision.prevent;
          },
          onWebResourceError: (error) {
            debugPrint(
              'WEB ERROR: code=${error.errorCode}, desc=${error.description}',
            );

            setState(() {
              _hasError = true;
              _isLoading = false;
            });

            final desc = error.description.toLowerCase();

            // net::ERR_CACHE_MISS일 때 메인으로 돌려보내기 (원래 있던 로직 유지)
            if (desc.contains('err_cache_miss')) {
              _reloadMain();
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(_url));

    _setupAndroidGeolocation();
  }

  // 위치 권한 & WebView geolocation 콜백
  Future<void> _setupAndroidGeolocation() async {
    final platformController = _controller.platform;

    if (platformController is AndroidWebViewController) {
      await platformController.setGeolocationPermissionsPromptCallbacks(
        onShowPrompt: (request) async {
          debugPrint('GEO: origin = ${request.origin}');

          final status = await Permission.locationWhenInUse.request();
          final allow = status == PermissionStatus.granted;

          debugPrint('GEO: permission status = $status, allow = $allow');

          return GeolocationPermissionsResponse(
            allow: allow,
            retain: false,
          );
        },
      );
    }
  }

  // 외부 앱/브라우저 열기
  Future<void> _launchExternal(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    )) {
      debugPrint('Could not launch $url');
    }
  }

  // 메인 URL 다시 로드
  void _reloadMain() {
    setState(() {
      _hasError = false;
      _isLoading = true;
    });
    _controller.loadRequest(Uri.parse(_url));
  }

  /// 뒤로가기 처리 (WebView 뒤로 → 종료 확인)
  Future<bool> _onWillPop() async {
    debugPrint('BACK-TEST: _onWillPop called');

    final canGoBack = await _controller.canGoBack();
    debugPrint('BACK-TEST: canGoBack = $canGoBack');

    if (canGoBack && !_hasError) {
      _controller.goBack();
      debugPrint('BACK-TEST: goBack() called');
      return false;
    }

    debugPrint('BACK-TEST: push ExitConfirmScreen');

    final shouldExit = await Navigator.of(context).push<bool>(
          PageRouteBuilder(
            opaque: false,
            barrierColor: Colors.black54,
            pageBuilder: (_, __, ___) => const ExitConfirmScreen(),
          ),
        ) ??
        false;

    debugPrint('BACK-TEST: after ExitConfirmScreen, shouldExit = $shouldExit');

    if (shouldExit) {
      debugPrint('BACK-TEST: SystemNavigator.pop() 호출');
      SystemNavigator.pop();
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    Widget body;

    if (_hasError) {
      // Vercel 에러 페이지 or 로딩 실패 시 보여줄 화면
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.wifi_off,
                size: 48,
              ),
              const SizedBox(height: 16),
              const Text(
                '일시적인 오류가 발생했습니다.\n잠시 후 다시 시도해 주세요.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _reloadMain,
                child: const Text('다시 시도'),
              ),
            ],
          ),
        ),
      );
    } else {
      body = Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Positioned.fill(
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      );
    }

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: SafeArea(child: body),
      ),
    );
  }
}
