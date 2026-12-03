import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:media_kit/media_kit.dart';
import 'package:net_player_next/lang/de_de.dart';
import 'package:net_player_next/lang/en_us.dart';
import 'package:net_player_next/lang/es_es.dart';
import 'package:net_player_next/lang/fr_fr.dart';
import 'package:net_player_next/lang/ja_jp.dart';
import 'package:net_player_next/lang/ko_kr.dart';
import 'package:net_player_next/lang/pt_br.dart';
import 'package:net_player_next/lang/ru_ru.dart';
import 'package:net_player_next/lang/zh_cn.dart';
import 'package:net_player_next/lang/zh_tw.dart';
import 'package:net_player_next/service/audio_win.dart';
import 'package:net_player_next/service/audio_macos.dart';
import 'package:net_player_next/variables/color_controller.dart';
import 'package:net_player_next/variables/lyric_controller.dart';
import 'package:net_player_next/variables/playlist_controller.dart';
import 'package:net_player_next/variables/song_controller.dart';
import 'package:net_player_next/main_window.dart';
import 'package:net_player_next/variables/variables.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();
  if(Platform.isWindows){
    MediaKit.ensureInitialized();
  }
  await hotKeyManager.unregisterAll();
  WindowOptions windowOptions = const WindowOptions(
    size: Size(900, 650),
    minimumSize: Size(900, 650),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.hidden,
    title: 'netPlayer'
  );
  final Controller c = Get.put(Controller());
  SharedPreferences prefs = await SharedPreferences.getInstance();
  final themeColor=prefs.getInt("theme");
  final darkMode=prefs.getBool("darkMode");
  final autoDark=prefs.getBool("autoDark");
  c.wakeLockLyric.value=prefs.getBool("wakeLockLyric")??true;
  c.playBarLyricButton.value=prefs.getBool("playBarLyricButton")??false;
  Get.put(SongController());
  Get.put(PlaylistController());
  Get.put(ColorController(themeColor==null ? null : Color(themeColor), darkMode, autoDark));
  Get.put(LyricController());

  c.handler=await AudioService.init(
    builder: () => Platform.isMacOS ? MainAudioHanlderMacOS() : MainAudioHanlderWin(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'zhouc.netPlayer.channel.audio',
      androidNotificationChannelName: 'Music playback',
    ),
  );
  await c.initLang();
  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
    if (Platform.isWindows) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final size = await windowManager.getSize();
        await windowManager.setSize(Size(size.width + 1, size.height + 1));
        await windowManager.setSize(size);
      });
    }
  });
  runApp(const MainApp());
}

class MainTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    'en_US': enUS,
    'zh_CN': zhCN,
    'zh_TW': zhTW,
    'de_DE': deDE,
    'es_ES': esES,
    'fr_FR': frFR,
    'ja_JP': jaJP,
    'ko_KR': koKR,
    'pt_BR': ptBR,
    'ru_RU': ruRU,
  };
}


class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {

  final ColorController colorController=Get.find();

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = MediaQuery.of(context).platformBrightness;
    colorController.autoDarkMode(brightness == Brightness.dark);

    final Controller c = Get.find();

    return Obx(()=>
      GetMaterialApp(
        translations: MainTranslations(),
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate
        ],
        locale: c.lang.value.locale, 
        supportedLocales: supportedLocales.map((item)=>item.locale).toList(),
        fallbackLocale: supportedLocales[0].locale,
        theme: ThemeData(
          brightness: colorController.darkMode.value ? Brightness.dark : Brightness.light,
          fontFamily: 'PuHui', 
          colorScheme: ColorScheme.fromSeed(
            seedColor: colorController.baseColor.value,
            brightness: colorController.darkMode.value ? Brightness.dark : Brightness.light,
          ),
          textTheme: colorController.darkMode.value ? ThemeData.dark().textTheme.apply(
            fontFamily: 'PuHui',
            bodyColor: Colors.white,
            displayColor: Colors.white,
          ) : ThemeData.light().textTheme.apply(
            fontFamily: 'PuHui',
          ),
          dialogTheme: DialogThemeData(
            backgroundColor: colorController.backgroundColor(),
          )
        ),
        home: const Scaffold(
          body: MainWindow(),
        ),
      )
    );
  }
}