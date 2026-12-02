import 'dart:io';

import 'package:clipboard/clipboard.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:net_player_next/variables/color_controller.dart';
import 'package:net_player_next/variables/lyric_controller.dart';
import 'package:net_player_next/variables/playlist_controller.dart';
import 'package:net_player_next/variables/song_controller.dart';
import 'package:net_player_next/views/components/empty_cover.dart';
import 'package:net_player_next/views/components/message.dart';
import 'package:net_player_next/views/components/player_buttons.dart';
import 'package:net_player_next/views/functions/operations.dart';
import 'package:net_player_next/variables/variables.dart';
import 'package:scroll_to_index/scroll_to_index.dart';
import 'package:skeletons_forked/skeletons_forked.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:window_manager/window_manager.dart';

class LyricView extends StatefulWidget {
  const LyricView({super.key});

  @override
  State<LyricView> createState() => _LyricViewState();
}

class _LyricViewState extends State<LyricView> {

  bool hoverTitleBar=false;
  bool hoverPause=false;
  bool hoverTip=false;
  bool hoverSlider=false;
  final LyricController lyricController=Get.find();
  final Controller c = Get.find();
  final ColorController colorController=Get.find();
  final PlaylistController playlistController=Get.find();
  final operations=Operations();
  final SongController songController=Get.find();

  bool playedLyric(index){
    if(c.lyric.length==1){
      return true;
    }
    bool flag=false;
    try {
      // flag=c.playProgress.value>=c.lyric[index]['time'] && c.playProgress<c.lyric[index+1]['time'];
      flag=c.playProgress.value>=c.lyric[index].time && c.playProgress<c.lyric[index+1].time;
    } catch (_) {
      if(c.lyric.length==index+1 && c.playProgress.value>=c.lyric[index].time){
        flag=true;
      }else{
        flag=false;
      }
    }
    return flag;
  }

  String convertDuration(int time){
    int min = time ~/ 60;
    int sec = time % 60;
    String formattedSec = sec.toString().padLeft(2, '0');
    return "$min:$formattedSec";
  }

  late Worker lyricLineListener;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      lyricLineListener=ever(c.lyricLine, (val){
        lyricController.scrollLyric();
      });
      lyricController.scrollLyric();
    });
    if(c.wakeLockLyric.value){
      WakelockPlus.enable();
    }
  }
  
  @override
  void dispose() {
    lyricLineListener.dispose();
    if(c.wakeLockLyric.value){
      WakelockPlus.disable();
    }
    super.dispose();
  }

  void showArtistOp(BuildContext context){
    showDialog(
      context: context, 
      builder: (context)=>AlertDialog(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10)
        ),
        contentPadding: const EdgeInsets.all(0),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              mouseCursor: SystemMouseCursors.basic,
              title: Text(
                'copyArtist'.tr,
                style: const TextStyle(
                  fontSize: 14
                ),
              ),
              leading: const Icon(
                Icons.copy_rounded,
                size: 20,
              ),
              onTap: (){
                Navigator.pop(context);
                FlutterClipboard.copy(songController.nowPlay.value.artist).then((_){
                  if(context.mounted){
                    showMessage(true, 'copied'.tr, context);
                  }
                });
              },
            ),
            ListTile(
              mouseCursor: SystemMouseCursors.basic,
              title: Text(
                'showArtist'.tr,
                style: const TextStyle(
                  fontSize: 14
                ),
              ),
              leading: const Icon(
                Icons.mic_rounded,
                size: 20,
              ),
              onTap: (){
                Navigator.pop(context);
                operations.toArtist(context);
              },
            ),
          ],
        ),
      )
    );
  }

  void showTitleOp(BuildContext context){
    showDialog(
      context: context, 
      builder: (context)=>AlertDialog(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10)
        ),
        contentPadding: const EdgeInsets.all(0),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              mouseCursor: SystemMouseCursors.basic,
              title: Text(
                'copyTitle'.tr,
                style: const TextStyle(
                  fontSize: 14
                ),
              ),
              leading: const Icon(
                Icons.copy_rounded,
                size: 20,
              ),
              onTap: (){
                Navigator.pop(context);
                FlutterClipboard.copy(songController.nowPlay.value.title).then((_){
                  if(context.mounted){
                    showMessage(true, 'copied'.tr, context);
                  }
                });
              },
            ),
            ListTile(
              mouseCursor: SystemMouseCursors.basic,
              title: Text(
                'showAlbum'.tr,
                style: const TextStyle(
                  fontSize: 14
                ),
              ),
              leading: const Icon(
                Icons.album_rounded,
                size: 20,
              ),
              onTap: (){
                Navigator.pop(context);
                operations.toAlbum(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(()=>
        Container(
          color: colorController.darkMode.value ? colorController.color1() : Colors.white,
          child: Column(
            children: [
              MouseRegion(
                onEnter: (_){
                  setState(() {
                    hoverTitleBar=true;
                  });
                },
                onExit: (_){
                  setState(() {
                    hoverTitleBar=false;
                  });
                },
                child: SizedBox(
                  height: 30,
                  child: Platform.isWindows ? AnimatedOpacity(
                    opacity: hoverTitleBar?1:0,
                    duration: const Duration(milliseconds: 200),
                    child: Row(
                      children: [
                        Expanded(
                          child: DragToMoveArea(child: Container())
                        ),
                        WindowCaptionButton.minimize(
                          onPressed: (){
                            windowManager.minimize();
                          },
                        ),
                        Obx(()=>
                          c.maxWindow.value ? WindowCaptionButton.unmaximize(
                            onPressed: (){
                              windowManager.unmaximize();
                            }
                          ) : 
                          WindowCaptionButton.maximize(
                            onPressed: (){
                              windowManager.maximize();
                            },
                          ),
                        ),
                        WindowCaptionButton.close(
                          onPressed: (){
                            operations.closeWindow();
                          },
                        )
                      ],
                    ),
                  ) : Container()
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 30, right: 30),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 200,
                              height: 200,
                              child: Hero(
                                tag: 'cover',
                                child: Obx(() =>
                                  songController.nowPlay.value.id.isEmpty || (c.userInfo.value.url?.isEmpty ?? true) ? const EmptyCover() : Image.network(
                                    "${c.userInfo.value.url}/rest/getCoverArt?v=1.12.0&c=netPlayer&f=json&u=${c.userInfo.value.username}&t=${c.userInfo.value.token}&s=${c.userInfo.value.salt}&id=${songController.nowPlay.value.id}",
                                    fit: BoxFit.contain,
                                    frameBuilder:(context, child, frame, wasSynchronouslyLoaded){
                                      if (wasSynchronouslyLoaded) {
                                        return child;
                                      }
                                      return AnimatedSwitcher(
                                        duration: const Duration(milliseconds: 200),
                                        child: frame != null ? child : const SkeletonAvatar(
                                          style: SkeletonAvatarStyle(
                                            width: 200,
                                            height: 200
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20,),
                            GestureDetector(
                              onTap: (){
                                showTitleOp(context);
                              },
                              child: Obx(()=>
                                Text(
                                  songController.nowPlay.value.title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 24,
                                    color: colorController.darkMode.value ? Colors.white : Colors.black,
                                  ),
                                  softWrap: false,
                                  overflow: TextOverflow.fade,
                                )
                              ),
                            ),
                            const SizedBox(height: 5,),
                            GestureDetector(
                              onTap: (){
                                showArtistOp(context);
                              },
                              child: Obx(()=>
                                Text(
                                  songController.nowPlay.value.artist,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey[400]
                                  ),
                                  softWrap: false,
                                  overflow: TextOverflow.fade,
                                )
                              ),
                            ),
                            const SizedBox(height: 30,),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                PlayerIconButton(
                                  icon: const Icon(Icons.skip_previous_rounded),
                                  color: colorController.color5(),
                                  iconSize: 30,
                                  size: 40,
                                  tooltip: 'skipPre'.tr,
                                  onPressed: operations.skipPre,
                                ),
                                const SizedBox(width: 10),
                                GestureDetector(
                                  onTap: (){
                                    operations.toggleSong();
                                  },
                                  child: Tooltip(
                                    waitDuration: const Duration(seconds: 1),
                                    message: 'play/pause'.tr,
                                    child: MouseRegion(
                                      onEnter: (_){
                                        setState(() {
                                          hoverPause=true;
                                        });
                                      },
                                      onExit: (_){
                                        setState(() {
                                          hoverPause=false;
                                        });
                                      },
                                      child: Obx(()=>
                                        AnimatedContainer(
                                          height: 46,
                                          width: 46,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(23),
                                            color: hoverPause ? colorController.color6() : colorController.color5()
                                          ),
                                          duration: const Duration(milliseconds: 200),
                                          child: Center(
                                            child: c.isPlay.value ? TweenAnimationBuilder(
                                              duration: const Duration(milliseconds: 200), 
                                              tween: ColorTween(end: c.buffer.value ? colorController.color4() : Colors.white,),
                                              builder: (context, value, child) => Icon(
                                                Icons.pause_rounded,
                                                color: value,
                                                size: 35,
                                              ),
                                            ) : TweenAnimationBuilder(
                                              duration: const Duration(milliseconds: 200), 
                                              tween: ColorTween(end: c.buffer.value ? colorController.color4() : Colors.white,),
                                              builder: (context, value, child) => Icon(
                                                Icons.play_arrow_rounded,
                                                color: value,
                                                size: 35,
                                              ),
                                            )
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                PlayerIconButton(
                                  icon: const Icon(Icons.skip_next_rounded),
                                  color: colorController.color5(),
                                  iconSize: 30,
                                  size: 40,
                                  tooltip: 'skipNext'.tr,
                                  onPressed: operations.skipNext,
                                ),
                              ],
                            ),
                            const SizedBox(height: 20,),
                            SizedBox(
                              width: 300,
                              child: Stack(
                                children: [
                                  Obx(()=>
                                    MouseRegion(
                                      onEnter: (_){
                                        setState(() {
                                          hoverSlider=true;
                                        });
                                      },
                                      onExit: (_){
                                        setState(() {
                                          hoverSlider=false;
                                        });
                                      },
                                      child: SliderTheme(
                                        data: SliderThemeData(
                                          mouseCursor: WidgetStateProperty.all(SystemMouseCursors.basic),
                                          overlayColor: Colors.transparent,
                                          overlayShape: const RoundSliderOverlayShape(overlayRadius: 0.0),
                                          trackHeight: 1,
                                          thumbShape: const RoundSliderThumbShape(
                                            enabledThumbRadius: 5,
                                            elevation: 0,
                                            pressedElevation: 0,
                                          ),
                                          thumbColor: hoverSlider ? colorController.color6() : colorController.color5(),
                                          activeTrackColor: colorController.color5(),
                                          inactiveTrackColor: colorController.color3(),
                                        ),
                                        child: Slider(
                                          value: songController.nowPlay.value.duration==0 ? 0.0 : c.playProgress.value/1000/songController.nowPlay.value.duration>1 ? 1.0 : c.playProgress.value/1000/songController.nowPlay.value.duration<0 ? 0 : c.playProgress.value/1000/songController.nowPlay.value.duration, 
                                          onChanged: (value){
                                            operations.seekChange(value);
                                          },
                                          onChangeEnd: (value){
                                            operations.seekSong(value);
                                          },
                                        ),
                                      ),
                                    )
                                  ),
                                  Positioned(
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      // mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(top: 10),
                                          child: Obx(()=>
                                            Text(
                                              songController.nowPlay.value.duration==0 ? "" : convertDuration(c.playProgress.value~/1000),
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: colorController.color5()
                                              ),
                                            )
                                          ),
                                        ),
                                        Expanded(child: Container()),
                                        Padding(
                                          padding: const EdgeInsets.only(top: 5),
                                          child: Obx(()=>
                                            Text(
                                              songController.nowPlay.value.duration==0 ? "" : convertDuration(songController.nowPlay.value.duration),
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: colorController.color5()
                                              ),
                                            )
                                          ),
                                        )
                                      ],
                                    )
                                  )
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: 164,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.max,
                                spacing: 12,
                                children: [
                                  const Expanded(child: Center(child: PlayerFavoriteButton())),
                                  const Expanded(child: Center(child: PlayerVolumeButton())),
                                  const Expanded(child: Center(child: PlayerModeButton())),
                                  Expanded(
                                    child: Center(
                                      child: PlayerIconButton(
                                        icon: const Icon(Icons.add_rounded),
                                        iconSize: 20,
                                        color: colorController.color5(),
                                        tooltip: 'addToList'.tr,
                                        onPressed: () {
                                          if(playlistController.playLists.isEmpty){
                                            showDialog(
                                              context: context, 
                                              builder: (context)=>AlertDialog(
                                                title: Text('addPlayListErr'.tr),
                                                content: Text('playListEmpty'.tr),
                                                actions: [
                                                  ElevatedButton(onPressed: ()=>Navigator.pop(context), child: Text('ok'.tr))
                                                ],
                                              )
                                            );
                                            return;
                                          }
                                          operations.addSongToList(context, songController.nowPlay.value.id, songController.nowPlay.value.title);
                                        },
                                      ),
                                    )
                                  )
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    ),
                    Expanded(
                      child: Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 50, right: 20, bottom: 30),
                            child: ScrollConfiguration(
                              behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
                              child: Obx(() => 
                                ListView.builder(
                                  controller: lyricController.controller.value,
                                  itemCount: c.lyric.length,
                                  itemBuilder: (BuildContext context, int index) => 
                                  Column(
                                    children: [
                                      index==0 ? SizedBox(height: (MediaQuery.of(context).size.height-160)/2,) : Container(),
                                      Obx(() => 
                                        Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 7),
                                          child: AutoScrollTag(
                                            key: ValueKey(index), 
                                            controller: lyricController.controller.value, 
                                            index: index,
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment: CrossAxisAlignment.center,
                                              children: [
                                                SelectableText(
                                                  c.lyric[index].lyric,
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontSize: c.lyricText.value.toDouble(),
                                                    color: playedLyric(index) ? colorController.color5() : colorController.color3(),
                                                    fontWeight: playedLyric(index) ? FontWeight.bold: FontWeight.normal,
                                                  ),
                                                ),
                                                if(c.lyric[index].translate.isNotEmpty && c.lyricTranslate.value) SelectableText(
                                                  c.lyric[index].translate,
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontSize: c.lyricText.value.toDouble()*0.85,
                                                    color: playedLyric(index) ? colorController.color5() : colorController.color3(),
                                                    fontWeight: playedLyric(index) ? FontWeight.bold: FontWeight.normal,
                                                  ),
                                                )
                                              ],
                                            ),
                                          ),
                                        )
                                      ),
                                      index==c.lyric.length-1 ? SizedBox(height: (MediaQuery.of(context).size.height-60-25-130-18)/2,) : Container(),
                                    ],
                                  )
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 20,
                            bottom: 4,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                PlayerPopupButton(
                                  icon: const Icon(Icons.text_fields_rounded),
                                  iconSize: 20,
                                  color: colorController.color4(),
                                  tooltip: 'fontSize'.tr,
                                  content: SizedBox(
                                    height: 25,
                                    width: 100,
                                    child: Row(
                                      children: [
                                        PlayerIconButton(
                                          icon: const Icon(Icons.remove_rounded),
                                          tooltip: "${'fontSize'.tr} −",
                                          size: 25,
                                          iconSize: 24,
                                          color: IconTheme.of(context).color,
                                          onPressed: () => c.lyricText.value--,
                                        ),
                                        Expanded(
                                          child: Center(child: Obx(() => Text(c.lyricText.value.toString()))),
                                        ),
                                        PlayerIconButton(
                                          icon: const Icon(Icons.add_rounded),
                                          tooltip: "${'fontSize'.tr} +",
                                          size: 25,
                                          iconSize: 24,
                                          color: IconTheme.of(context).color,
                                          onPressed: () => c.lyricText.value++,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 9),
                                Obx(()=>
                                  Tooltip(
                                    preferBelow: false,
                                    message: "${'lyricTip'.tr}${c.lyricFrom.value==LyricFrom.netease ? '\n${'lyricNetease'.tr}' : c.lyricFrom.value==LyricFrom.lrclib ? '\n${'lyricLrclib'.tr}' : ''}",
                                    child: MouseRegion(
                                      onEnter: (_){
                                        setState(() {
                                          hoverTip=true;
                                        });
                                      },
                                      onExit: (_){
                                        setState(() {
                                          hoverTip=false;
                                        });
                                      },
                                      child: Obx(()=>
                                        TweenAnimationBuilder(
                                          tween: ColorTween(end: hoverTip ? colorController.color6() : colorController.color4()), 
                                          duration: const Duration(milliseconds: 200), 
                                          builder: (_, value, __)=>Icon(
                                            Icons.info_rounded,
                                            size: 20,
                                            color: value,
                                          )
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          )
                        ],
                      )
                    )
                  ],
                ),
              ),
              SizedBox(
                height: 50,
                child: Center(
                  child: PlayerIconButton(
                    icon: const Icon(Icons.arrow_downward_rounded),
                    tooltip: 'hideLyric'.tr,
                    iconSize: 24,
                    size: 40,
                    color: colorController.color4(),
                    onPressed: () => operations.toggleLyric(context),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
