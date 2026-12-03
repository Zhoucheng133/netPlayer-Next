import 'dart:io';

import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:net_player_next/variables/color_controller.dart';
import 'package:net_player_next/views/components/message.dart';
import 'package:net_player_next/views/components/setting_item.dart';
import 'package:net_player_next/views/components/view_head.dart';
import 'package:net_player_next/views/float_lyric/bridge.dart';
import 'package:net_player_next/views/float_lyric/lyric_settings.dart';
import 'package:net_player_next/views/functions/operations.dart';
import 'package:net_player_next/variables/variables.dart';
import 'package:net_player_next/views/functions/requests.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  
  final Controller c = Get.find();
  final ColorController colorController=Get.find();
  bool hoverURL=false;
  bool hoverAbout=false;
  bool hoverWs=false;
  bool refreshing=false;
  bool hoverLang=false;
  bool hoverClear=false;
  bool hoverReloadCache=false;
  bool hoverTheme=false;
  bool hoverDark=false;
  bool hoverRefresh=false;
  bool hoverFloatLyric=false;

  late SharedPreferences prefs;

  final operations=Operations();
  int cacheSize=0;

  Future<void> getVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    c.version.value='v${packageInfo.version}';
  }

  Future<void> initPref() async {
    prefs=await SharedPreferences.getInstance();
  }

  @override
  void initState(){
    super.initState();
    getVersion();
    initPref();
    if(Platform.isMacOS){
      getCacheSize();
    }
  }

  Future<void> getCacheSize() async {
    try {
      final Directory tempDir = await getTemporaryDirectory();
      var size = await operations.getDirectorySize(tempDir);
      setState(() {
        cacheSize=size;
      });
    } catch (_) {
      setState(() {
        cacheSize=0;
      });
    }
  }

  Future<void> refreshLibrary(BuildContext context) async {
    await HttpRequests().refreshLibrary();
    if(context.mounted) showMessage(true, 'refreshSuccess'.tr, context);
    if(context.mounted) await operations.getAllSongs(context);
    if(context.mounted) await operations.getAlbums(context);
    if(context.mounted) await operations.getArtists(context);
    if(context.mounted) await operations.getLovedSongs(context);
    if(context.mounted) operations.nowPlayCheck(context);
    setState(() {
      refreshing=false;
    });
  }

  Future<void> clearController() async {
    final cacheDir = await getTemporaryDirectory();
    if (cacheDir.existsSync()) {
      try {
        cacheDir.deleteSync(recursive: true);
      } catch (_) {}
    }
    getCacheSize();
  }

  void wsSetting(BuildContext context){
    var portInput=c.wsPort.value;
    var portController=TextEditingController();
    portController.text=portInput.toString();

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final border = OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(10)),
      borderSide: BorderSide(color: colors.onSurface.withAlpha(50), width: 1.5),
    );

    showDialog(
      context: context, 
      builder: (BuildContext context)=>AlertDialog(
        title: Text('wsSettings'.tr),
        content: StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text('port'.tr),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: TextField(
                        autofocus: true,
                        controller: portController,
                        decoration: InputDecoration(
                          enabledBorder: border,
                          focusedBorder: border.copyWith(
                            borderSide: border.borderSide.copyWith(color: colors.onSurface),
                          ),
                          isCollapsed: true,
                          hintStyle: TextStyle(
                            color: colors.onSurface.withAlpha(100)
                          ),
                          isDense: true,
                          contentPadding: const EdgeInsets.all(10),
                        ),
                        autocorrect: false,
                        enableSuggestions: false,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                      ),
                    ),
                  ],
                )
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: (){
              Navigator.pop(context);
            }, 
            child:  Text('cancel'.tr)
          ),
          ElevatedButton(
            onPressed: () async {
              if(portController.text.isEmpty){
                return;
              }
              c.wsPort.value=int.parse(portController.text);
              final SharedPreferences prefs = await SharedPreferences.getInstance();
              prefs.setInt('wsPort', int.parse(portController.text));
              if(context.mounted){
                Navigator.pop(context);
                showDialog(
                  context: context, 
                  builder: (BuildContext context)=>AlertDialog(
                    title: Text('applyWS'.tr),
                    content: Text('restartNetp'.tr),
                    actions: [
                      ElevatedButton(
                        onPressed: (){
                          Navigator.pop(context);
                        }, 
                        child: Text('ok'.tr)
                      )
                    ],
                  )
                );
              }
            }, 
            child: Text('finish'.tr)
          )
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        children: [
          ViewHeader(title: 'settings'.tr, subTitle: '', page: Pages.settings,),
          const SizedBox(height: 10,),
          Expanded(
            child: ListView(
              children: [
                SettingItem(
                  label: 'savePlayed'.tr, 
                  item: Obx(()=>
                    Transform.scale(
                      scale: 0.7,
                      child: Switch(
                        mouseCursor: SystemMouseCursors.basic,
                        activeTrackColor: colorController.baseColor.value,
                        splashRadius: 0,
                        value: c.savePlay.value, 
                        onChanged: (value){
                          operations.savePlay(value);
                        }
                      ),
                    )
                  )
                ),
                SettingItem(
                  label: 'autoLogin'.tr, 
                  item: Obx(()=>
                    Transform.scale(
                      scale: 0.7,
                      child: Switch(
                        mouseCursor: SystemMouseCursors.basic,
                        activeTrackColor: colorController.baseColor.value,
                        splashRadius: 0,
                        value: c.autoLogin.value, 
                        onChanged: (value){
                          operations.autoLogin(value);
                        }
                      ),
                    )
                  )
                ),
                Platform.isWindows ? SettingItem(
                  label: 'playBackground'.tr, 
                  item: Obx(()=>
                    Transform.scale(
                      scale: 0.7,
                      child: Switch(
                        mouseCursor: SystemMouseCursors.basic,
                        activeTrackColor: colorController.baseColor.value,
                        splashRadius: 0,
                        value: c.closeOnRun.value, 
                        onChanged: (value){
                          operations.closeOnRun(value);
                        }
                      ),
                    )
                  )
                ) : Container(),
                SettingItem(
                  label: 'enableShortcuts'.tr, 
                  item: Obx(()=>
                    Transform.scale(
                      scale: 0.7,
                      child: Switch(
                        mouseCursor: SystemMouseCursors.basic,
                        activeTrackColor: colorController.baseColor.value,
                        splashRadius: 0,
                        value: c.useShortcut.value, 
                        onChanged: (value){
                          operations.useShortcut(value);
                        }
                      ),
                    )
                  )
                ),
                SettingItem(
                  label: 'enableLyricTranslate'.tr, 
                  item: Obx(()=>
                    Transform.scale(
                      scale: 0.7,
                      child: Switch(
                        mouseCursor: SystemMouseCursors.basic,
                        activeTrackColor: colorController.baseColor.value,
                        splashRadius: 0,
                        value: c.lyricTranslate.value, 
                        onChanged: (value){
                          operations.lyricTranslate(value);
                        }
                      ),
                    )
                  )
                ),
                SettingItem(
                  label: 'useNavidromeAPI'.tr, 
                  item: Obx(()=>
                    Transform.scale(
                      scale: 0.7,
                      child: Switch(
                        mouseCursor: SystemMouseCursors.basic,
                        activeTrackColor: colorController.baseColor.value,
                        splashRadius: 0,
                        value: c.useNavidromeAPI.value, 
                        onChanged: (value){
                          operations.toggleNavidromeAPI(value, context);
                        }
                      ),
                    )
                  )
                ),
                SettingItem(
                  label: 'removeMissing'.tr, 
                  item: Obx(()=>
                    Transform.scale(
                      scale: 0.7,
                      child: Switch(
                        mouseCursor: SystemMouseCursors.basic,
                        activeTrackColor: colorController.baseColor.value,
                        splashRadius: 0,
                        value: c.removeMissing.value, 
                        onChanged: c.useNavidromeAPI.value ?  (value) async {
                          c.removeMissing.value=value;
                          final prefs=await SharedPreferences.getInstance();
                          prefs.setBool("removeMissing", value);
                          if(context.mounted) operations.nowPlayCheck(context);
                        } : null,
                      ),
                    )
                  )
                ),
                SettingItem(
                  label: 'keepScreenOnInLyric'.tr, 
                  item: Obx(()=>
                    Transform.scale(
                      scale: 0.7,
                      child: Switch(
                        mouseCursor: SystemMouseCursors.basic,
                        activeTrackColor: colorController.baseColor.value,
                        splashRadius: 0,
                        value: c.wakeLockLyric.value, 
                        onChanged: (value) async {
                          c.wakeLockLyric.value=value;
                          final prefs=await SharedPreferences.getInstance();
                          prefs.setBool("wakeLockLyric", value);
                        },
                      ),
                    )
                  )
                ),
                SettingItem(
                  label: 'playBarLyricButton'.tr, 
                  item: Obx(()=>
                    DropdownButtonHideUnderline(
                      child: DropdownButton<bool>(
                        focusColor: Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        value: c.playBarLyricButton.value,
                        dropdownColor: colorController.darkMode.value ? colorController.selectedColor() : Colors.white,
                        style: TextStyle(
                          color: colorController.darkMode.value ? Colors.white : Colors.black,
                          fontSize: 14,
                        ),
                        items: [
                          DropdownMenuItem<bool>(
                            value: false,
                            child: Text('floatLyric'.tr),
                          ),
                          DropdownMenuItem<bool>(
                            value: true,
                            child: Text('showLyric'.tr),
                          ),
                        ],
                        onChanged: (value) async {
                          if (value == null) return;
                          c.playBarLyricButton.value = value;
                          final prefs = await SharedPreferences.getInstance();
                          prefs.setBool("playBarLyricButton", value);
                        },
                      ),
                    ),
                  ),
                ),
                SettingItem(
                  label: 'floatLyric'.tr, 
                  item: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: ()=>showLyricSettings(context),
                        child: MouseRegion(
                          onEnter: (_){
                            setState(() {
                              hoverFloatLyric=true;
                            });
                          },
                          onExit: (_){
                            setState(() {
                              hoverFloatLyric=false;
                            });
                          },
                          child: Obx(()=>
                            AnimatedDefaultTextStyle(
                              style: TextStyle(
                                color: hoverFloatLyric ? colorController.baseColor.value : colorController.baseColor.value
                              ), 
                              duration: const Duration(milliseconds: 200),
                              child: Text('settings'.tr)
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10,),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Obx(()=>
                          Transform.scale(
                            scale: 0.7,
                            child: Switch(
                              mouseCursor: SystemMouseCursors.basic,
                              activeTrackColor: colorController.baseColor.value,
                              splashRadius: 0,
                              value: c.showFloatLyric.value, 
                              onChanged: (value){
                                c.showFloatLyric.value=value;
                                if(value){
                                  FFIBridge.show();
                                  prefs.setBool("showFloatLyric", true);
                                }else{
                                  FFIBridge.hideFloatLyric();
                                  prefs.setBool("showFloatLyric", false);
                                }
                              }
                            ),
                          )
                        )
                      ),
                    ],
                  ),
                ),
                SettingItem(
                  label: 'enableWs'.tr, 
                  item: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: (){
                          wsSetting(context);
                        },
                        child: MouseRegion(
                          onEnter: (_){
                            setState(() {
                              hoverWs=true;
                            });
                          },
                          onExit: (_){
                            setState(() {
                              hoverWs=false;
                            });
                          },
                          child: Obx(()=>
                            AnimatedDefaultTextStyle(
                              style: TextStyle(
                                color: hoverWs ? colorController.baseColor.value : colorController.baseColor.value
                              ), 
                              duration: const Duration(milliseconds: 200),
                              child: Text('settings'.tr)
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10,),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Obx(()=>
                          Transform.scale(
                            scale: 0.7,
                            child: Switch(
                              mouseCursor: SystemMouseCursors.basic,
                              activeTrackColor: colorController.baseColor.value,
                              splashRadius: 0,
                              value: c.useWs.value, 
                              onChanged: (value){
                                operations.useWs(value, context);
                              }
                            ),
                          )
                        )
                      ),
                    ],
                  ),
                ),
                SettingItem(
                  label: 'darkMode'.tr,
                  gap: 10.0,
                  item: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: ()=>colorController.darkModePanel(context),
                        child: MouseRegion(
                          onEnter: (_){
                            setState(() {
                              hoverDark=true;
                            });
                          },
                          onExit: (_){
                            setState(() {
                              hoverDark=false;
                            });
                          },
                          child: Obx(()=>
                            AnimatedDefaultTextStyle(
                              style: TextStyle(
                                color: hoverDark ? colorController.baseColor.value : colorController.baseColor.value
                              ), 
                              duration: const Duration(milliseconds: 200),
                              child: Text(colorController.autoDark.value ? "auto".tr : colorController.darkMode.value ? "on".tr : "off".tr,)
                            ),
                          ),
                        ),
                      )
                    ],
                  )
                ),
                SettingItem(
                  label: 'theme'.tr, 
                  gap: 10.0,
                  item: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Obx(()=>
                        ColorIndicator(
                          width: 25,
                          height: 25,
                          borderRadius: 7,
                          color: colorController.baseColor.value,
                        )
                      ),
                      const SizedBox(width: 20,),
                      GestureDetector(
                        onTap: ()=>colorController.colorPickerPanel(context),
                        child: MouseRegion(
                          onEnter: (_){
                            setState(() {
                              hoverTheme=true;
                            });
                          },
                          onExit: (_){
                            setState(() {
                              hoverTheme=false;
                            });
                          },
                          child: Obx(()=>
                            AnimatedDefaultTextStyle(
                              style: TextStyle(
                                color: hoverTheme ? colorController.baseColor.value : colorController.baseColor.value
                              ), 
                              duration: const Duration(milliseconds: 200),
                              child: Text('change'.tr)
                            ),
                          ),
                        ),
                      )
                    ],
                  )
                ),
                SettingItem(
                  label: 'lang'.tr, 
                  gap: 10.0,
                  item: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Obx(()=>
                        Text(
                          'selfLang'.tr,
                          style: TextStyle(
                            color: colorController.darkMode.value ? Colors.white : Colors.black
                          ),
                        )
                      ),
                      const SizedBox(width: 20,),
                      GestureDetector(
                        onTap: (){
                          operations.selectLanguage(context);
                        },
                        child: MouseRegion(
                          onEnter: (_){
                            setState(() {
                              hoverLang=true;
                            });
                          },
                          onExit: (_){
                            setState(() {
                              hoverLang=false;
                            });
                          },
                          child: Obx(()=>
                            AnimatedDefaultTextStyle(
                              style: TextStyle(
                                color: hoverLang ? colorController.baseColor.value : colorController.baseColor.value
                              ), 
                              duration: const Duration(milliseconds: 200),
                              child: Text('change'.tr)
                            ),
                          ),
                        ),
                      )
                    ],
                  )
                ),
                Platform.isMacOS ? SettingItem(
                  label: 'cache'.tr, 
                  gap: 10.0,
                  item: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Obx(()=>
                        Text(
                          operations.sizeConvert(cacheSize),
                          style: TextStyle(
                            color: colorController.darkMode.value ? Colors.white : Colors.black
                          ),
                        )
                      ),
                      const SizedBox(width: 5,),
                      Obx(()=>
                        TweenAnimationBuilder(
                          tween: ColorTween(end: hoverReloadCache ? colorController.baseColor.value : colorController.baseColor.value),
                          duration: const Duration(milliseconds: 200), 
                          builder: (_, value, __) => GestureDetector(
                            onTap: ()=>getCacheSize(),
                            child: MouseRegion(
                              onEnter: (_){
                                setState(() {
                                  hoverReloadCache=true;
                                });
                              },
                              onExit: (_){
                                setState(() {
                                  hoverReloadCache=false;
                                });
                              },
                              child: Icon(
                                Icons.refresh_rounded,
                                color: value,
                                size: 20,
                              ),
                            ),
                          )
                        ),
                      ),
                      const SizedBox(width: 10,),
                      GestureDetector(
                        onTap: () async {
                          if(await operations.clearCache(context)){
                            clearController();
                          }
                        },
                        child: MouseRegion(
                          onEnter: (_){
                            setState(() {
                              hoverClear=true;
                            });
                          },
                          onExit: (_){
                            setState(() {
                              hoverClear=false;
                            });
                          },
                          child: Obx(()=>
                            AnimatedDefaultTextStyle(
                              style: TextStyle(
                                color: hoverClear ? colorController.baseColor.value : colorController.baseColor.value
                              ), 
                              duration: const Duration(milliseconds: 200),
                              child: Text('clear'.tr)
                            ),
                          ),
                        ),
                      )
                    ],
                  )
                ) : Container(),
                SettingItem(
                  label: 'serviceUrl'.tr, 
                  gap: 10.0,
                  item: GestureDetector(
                    onTap: () async {
                      try {
                        final url=Uri.parse(c.userInfo.value.url!);
                        await launchUrl(url);
                      } catch (_) {
                        return;
                      }
                    },
                    child: MouseRegion(
                      onEnter: (_){
                        setState(() {
                          hoverURL=true;
                        });
                      },
                      onExit: (_){
                        setState(() {
                          hoverURL=false;
                        });
                      },
                      child: Obx(()=>
                        AnimatedDefaultTextStyle(
                          style: TextStyle(
                            color: hoverURL ? colorController.baseColor.value : colorController.darkMode.value ? Colors.white : Colors.black,
                          ), 
                          duration: const Duration(milliseconds: 200),
                          child: Text(
                            c.userInfo.value.url??'',
                            softWrap: false,
                            overflow: TextOverflow.fade,
                          )
                        )
                      ),
                    ),
                  )
                ),
                SettingItem(
                  label: 'refreshLibrary'.tr, 
                  gap: 10.0,
                  item: GestureDetector(
                    onTap: refreshing ? null : (){
                      setState(() {
                        refreshing=true;
                      });
                      refreshLibrary(context);
                    },
                    child: Obx(()=>
                      MouseRegion(
                        onEnter: (_) => setState(() => hoverRefresh = true),
                        onExit: (_) => setState(() => hoverRefresh = false),
                        child: AnimatedDefaultTextStyle(
                          style: TextStyle(
                            color: hoverRefresh ? colorController.baseColor.value : colorController.baseColor.value
                          ),
                          duration: const Duration(milliseconds: 200),
                          child: Text('refresh'.tr)
                        ),
                      ),
                    ),
                  )
                ),
                SettingItem(
                  label: 'aboutNetp'.tr, 
                  gap: 10.0,
                  showDivider: false,
                  item: GestureDetector(
                    onTap: ()=>operations.showAbout(context),
                    child: Obx(()=>
                      MouseRegion(
                        onEnter: (_) => setState(() => hoverAbout = true),
                        onExit: (_) => setState(() => hoverAbout = false),
                        child: AnimatedDefaultTextStyle(
                          style: TextStyle(
                            color: hoverAbout ? colorController.baseColor.value : colorController.baseColor.value
                          ),
                          duration: const Duration(milliseconds: 200),
                          child: Text(c.version.value)
                        ),
                      ),
                    ),
                  )
                ),
              ],
            ),
          ),
        ],
      )
    );
  }
}