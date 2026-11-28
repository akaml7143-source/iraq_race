import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const IraqRaceApp());
}

class IraqRaceApp extends StatelessWidget {
  const IraqRaceApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'سباق العراق',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF007A3D)),
          useMaterial3: true,
        ),
        home: const GameScreen(),
      );
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final WebViewController controller;
  late final FlutterTts tts;
  bool loading = true;
  bool pageLoaded = false;
  bool ttsReady = false;

  Future<void> _configureTts() async {
    try {
      final dynamic languages = await tts.getLanguages;
      var arabicLocale = 'ar';
      if (languages is List) {
        for (final language in languages) {
          final candidate = language.toString();
          if (candidate.toLowerCase().startsWith('ar-iq')) {
            arabicLocale = candidate;
            break;
          }
          if (candidate.toLowerCase().startsWith('ar-')) {
            arabicLocale = candidate;
          }
        }
      }
      await tts.setLanguage(arabicLocale);
      await tts.setSpeechRate(0.46);
      await tts.setPitch(1.0);
      await tts.setVolume(1.0);
      await tts.setQueueMode(0);
      ttsReady = true;
    } catch (_) {
      try {
        await tts.setLanguage('ar');
        await tts.setSpeechRate(0.46);
        await tts.setVolume(1.0);
        ttsReady = true;
      } catch (_) {
        ttsReady = false;
      }
    }
  }

  Future<void> _handleNativeTts(String message) async {
    if (message.startsWith('__VOLUME__:')) {
      final level = double.tryParse(message.substring('__VOLUME__:'.length));
      if (level != null) {
        try { await tts.setVolume(level.clamp(0.0, 1.0)); } catch (_) {}
      }
      return;
    }
    if (message == '__STOP__') {
      await tts.stop();
      return;
    }
    if (!ttsReady || message.trim().isEmpty) return;
    try {
      await tts.stop();
      await tts.speak(message);
    } catch (_) {
      // Voice availability depends on the Arabic speech engine installed on Android.
    }
  }

  @override
  void initState() {
    super.initState();
    tts = FlutterTts();
    unawaited(_configureTts());
    controller = WebViewController()
      ..addJavaScriptChannel(
        'NativeTts',
        onMessageReceived: (message) {
          unawaited(_handleNativeTts(message.message));
        },
      )
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFE8C47A))
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) {
          pageLoaded = true;
          if (mounted) setState(() => loading = false);
        },
        onWebResourceError: (error) {
          if (mounted && error.isForMainFrame == true) {
            setState(() => loading = false);
          }
        },
      ))
      ..loadFlutterAsset('assets/iraq-race.html');
  }

  @override
  void dispose() {
    unawaited(tts.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          top: false,
          bottom: false,
          child: Stack(
            children: [
              Positioned.fill(child: WebViewWidget(controller: controller)),
              if (loading)
                const ColoredBox(
                  color: Color(0xFFE8C47A),
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFF007A3D)),
                  ),
                ),
            ],
          ),
        ),
      );
}
