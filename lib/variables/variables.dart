import 'dart:ui';

import 'package:audio_service/audio_service.dart';
import 'package:get/get.dart';
import 'package:net_player_next/variables/album_controller.dart';
import 'package:net_player_next/views/functions/ws.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smtc_windows/smtc_windows.dart';

class LanguageType{
  String name;
  Locale locale;

  LanguageType(this.name, this.locale);
}

List<LanguageType> get supportedLocales => [
  LanguageType("English", const Locale("en", "US")),
  LanguageType("简体中文", const Locale("zh", "CN")),
  LanguageType("繁體中文", const Locale("zh", "TW")),
  LanguageType("Deutsch", const Locale("de", "DE")),
  LanguageType("Español", const Locale("es", "ES")),
  LanguageType("Français", const Locale("fr", "FR")),
  LanguageType("日本語", const Locale("ja", "JP")),
  LanguageType("한국어", const Locale("ko", "KR")),
  LanguageType("Português", const Locale("pt", "PT")),
  LanguageType("Русский", const Locale("ru", "RU")),
];

enum LyricFrom{
  netease,
  lrclib,
  none,
}

enum Pages{
  all,      // 0 id: ''
  loved,    // 1 id: ''
  artist,   // 2 id: String / ''
  album,    // 3 id: String / ''
  playList, // 4 id: String / ''
  search,   // 5 id: String / ''
  settings, // 6 id: ''
  none,     // 7 仅作为播放来源使用
  random    // 8 仅作为播放来源使用
}

class LyricItem{
  final String _text;
  final bool isStatus;
  String get lyric => isStatus ? _text.tr : _text;
  String translate;
  int time;
  LyricItem(this._text, this.translate, this.time) : isStatus = false;
  LyricItem.status(this._text) : isStatus = true, translate = '', time = 0;

  Map toJson()=>{
    "lyric": lyric,
    "translate": translate,
    "time": time,
  };
}

class UserInfo{
  String? url;
  String? username;
  String? salt;
  String? token;
  String? password;

  factory UserInfo.fromJson(Map<String, dynamic> json){
    return UserInfo(
      json['url'], 
      json['username'], 
      json['salt'], 
      json['token'],
      json['password']
    );
  }

  Map toJson(){
    return {
      "url": url??"",
      "username": username??"",
      "salt": salt??"",
      "token": token??"",
      "password": password??"",
    };
  }

  UserInfo(this.url, this.username, this.salt, this.token, this.password);
}

class Controller extends GetxController{

  late SharedPreferences prefs;

  Future<void> initLang() async {
    prefs=await SharedPreferences.getInstance();

    int? langIndex=prefs.getInt("langIndex");

    if(langIndex==null){
      final deviceLocale=PlatformDispatcher.instance.locale;
      final local=Locale(deviceLocale.languageCode, deviceLocale.countryCode);
      int index=supportedLocales.indexWhere((element) => element.locale==local);
      if(index!=-1){
        lang.value=supportedLocales[index];
        lang.refresh();
      }
    }else{
      lang.value=supportedLocales[langIndex];
    }
  }

  void changeLanguage(int index){
    lang.value=supportedLocales[index];
    prefs.setInt("langIndex", index);
    lang.refresh();
    Get.updateLocale(lang.value.locale);
  }

  // 当前页面索引
  Rx<Pages> page=Pages.all.obs;
  // 当前页面Id
  RxString pageId=''.obs;
  // 用户信息
  Rx<UserInfo> userInfo=Rx(UserInfo(null, null, null, null, null));

  // 测试 -> NavidromeAPI认证
  RxString authorization="".obs;
  RxString uniqueId="".obs;

  RxBool useNavidromeAPI=true.obs;
  RxBool removeMissing=true.obs;

  RxBool windowFocus=true.obs;

  RxBool loading=true.obs;
  RxInt childCount=0.obs;

  // 播放进度, 注意单位为毫秒~1000ms=1s
  RxInt playProgress=0.obs;
  // 播放控制
  late AudioHandler handler;
  // 是否正在播放
  RxBool isPlay=false.obs;
  // 正在输入
  RxBool onInput=false.obs;
  // 播放模式, 可选值为: list, random, repeat
  RxString playMode='list'.obs;
  // 音量大小，默认为100%
  RxInt volume=100.obs;
  // 静音前的音量值
  int lastVolume=100;
  // 随机播放所有歌曲
  RxBool fullRandom=false.obs;
  // 专辑列表
  RxList<AlbumItemClass> albums=RxList([]);
  // 艺人列表
  RxList artists=[].obs;
  // 窗口最大化
  RxBool maxWindow=false.obs;
  // 歌词内容
  RxList<LyricItem> lyric=<LyricItem>[].obs;
  // 当前歌词到多少行了
  RxInt lyricLine=0.obs;
  // ws服务
  late WsService ws;
  RxBool onslide=false.obs;

  // 歌词来源
  Rx<LyricFrom> lyricFrom=LyricFrom.none.obs;
  // 歌词保持屏幕常亮
  RxBool wakeLockLyric=true.obs;

  // # 一些设置属性 #
  // 保存播放内容
  RxBool savePlay=true.obs;
  // 自动登录
  RxBool autoLogin=true.obs;
  // 关闭窗口后台运行
  RxBool closeOnRun=true.obs;
  // 全局快捷键
  RxBool useShortcut=true.obs;
  // 显示歌词
  RxBool showLyric=false.obs;
  // 启用ws服务
  RxBool useWs=false.obs;
  // 歌词字号
  RxInt lyricText=17.obs;
  // 启用歌词翻译
  RxBool lyricTranslate=true.obs;

  // ws端口
  RxInt wsPort=9098.obs;
  // ws服务状态
  RxBool wsOk=true.obs;

  // 显示浮动歌词
  RxBool showFloatLyric=false.obs;
  // 播放栏歌词按钮用于打开歌词页
  RxBool playBarLyricButton=false.obs;

  SMTCWindows? smtc;

  // 语言
  Rx<LanguageType> lang=Rx(supportedLocales[0]);
  //启用歌词组件
  RxBool useLyricKit=false.obs;

  // 在缓冲
  RxBool buffer=false.obs;

  // 版本号
  RxString version=''.obs;
}
