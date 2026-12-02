import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:net_player_next/variables/color_controller.dart';
import 'package:net_player_next/views/components/empty_cover.dart';
import 'package:net_player_next/variables/song_controller.dart';
import 'package:net_player_next/views/components/play_queue.dart';
import 'package:net_player_next/views/components/player_buttons.dart';
import 'package:net_player_next/views/float_lyric/bridge.dart';
import 'package:net_player_next/views/functions/operations.dart';
import 'package:net_player_next/variables/variables.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeletons_forked/skeletons_forked.dart';

class PlayBar extends StatefulWidget {
  const PlayBar({super.key});

  @override
  State<PlayBar> createState() => _PlayBarState();
}

class _PlayBarState extends State<PlayBar> {

  final Controller c = Get.find();
  Operations operations=Operations();
  final ColorController colorController=Get.find();
  final SongController songController=Get.find();
  NativeCallable<CloseCallbackFFI>? _closeCallable;

  @override
  void initState() {
    super.initState();
    _closeCallable = NativeCallable<CloseCallbackFFI>.listener(() async {
      c.showFloatLyric.value=false;
      final prefs=await SharedPreferences.getInstance();
      prefs.setBool("showFloatLyric", false);
    });
    FFIBridge.registerCloseCallback(_closeCallable!.nativeFunction);
  }

  @override
  void dispose() {
    _closeCallable?.close();
    super.dispose();
  }

  bool hoverPause=false;

  String convertDuration(int time){
    int min = time ~/ 60;
    int sec = time % 60;
    String formattedSec = sec.toString().padLeft(2, '0');
    return "$min:$formattedSec";
  }

  bool hoverCover=false;
  bool hoverSlider=false;

  Widget _buildLyricButton(BuildContext context) {
    final useLyricPage = c.playBarLyricButton.value;
    final visible = useLyricPage ? c.showLyric.value : c.showFloatLyric.value;
    final tooltip = useLyricPage
        ? (visible ? 'hideLyric' : 'showLyric')
        : (visible ? 'hideFloatLyric' : 'showFloatLyric');

    return PlayerIconButton(
      tooltip: tooltip.tr,
      icon: Icon(visible ? Icons.lyrics_rounded : Icons.lyrics_outlined),
      color: colorController.color5(),
      onPressed: () async {
        if (useLyricPage) {
          operations.toggleLyric(context);
          return;
        }
        final prefs = await SharedPreferences.getInstance();
        if (!mounted) return;
        final show = !c.showFloatLyric.value;
        prefs.setBool('showFloatLyric', show);
        if (show) {
          FFIBridge.show();
        } else {
          FFIBridge.hideFloatLyric();
          c.showFloatLyric.value = false;
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 10),
      child: Obx(
        ()=>Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 封面
            SizedBox(
              width: 45,
              height: 45,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: GestureDetector(
                  onTap: (){
                    if(songController.nowPlay.value.id!=""){
                      operations.toggleLyric(context);
                    }
                  },
                  child: Tooltip(
                    message: 'showLyric'.tr,
                    waitDuration: const Duration(seconds: 1),
                    child: MouseRegion(
                      onEnter: (_){
                        if(songController.nowPlay.value.id!=""){
                          setState(() {
                            hoverCover=true;
                          });
                        }
                      },
                      onExit: (_){
                        if(songController.nowPlay.value.id!=""){
                          setState(() {
                            hoverCover=false;
                          });
                        }
                      },
                      child: Stack(
                        children: [
                          Center(
                            child: Hero(
                              tag: 'cover',
                              child: songController.nowPlay.value.id.isEmpty || (c.userInfo.value.url?.isEmpty ?? true) ? const EmptyCover() : Image.network(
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
                                        width: 45,
                                        height: 45
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 45,
                            height: 45,
                            decoration: BoxDecoration(
                              color: hoverCover ? const Color.fromARGB(80, 0, 0, 0) : const Color.fromARGB(0, 0, 0, 0)
                            ),
                            child: Center(
                              child: TweenAnimationBuilder(
                                tween: ColorTween(end: hoverCover ? Colors.white : Colors.white.withAlpha(0),),
                                duration: const Duration(milliseconds: 200),
                                builder: (_, value, __)=>Icon(
                                  Icons.arrow_upward_rounded,
                                  color: value,
                                  size: 18,
                                ),
                              )
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              )
            ),
            const SizedBox(width: 10,),
            SizedBox(
              width: 175,
              child: Row(
                children: [
                  Flexible(
                    fit: FlexFit.loose,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Text(
                          songController.nowPlay.value.title,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colorController.darkMode.value ? Colors.white : Colors.black,
                          ),
                          overflow: TextOverflow.fade,
                          softWrap: false,
                        ),
                        const SizedBox(height: 3,),
                        Text(
                          songController.nowPlay.value.artist,
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 12,
                          ),
                          softWrap: false,
                          overflow: TextOverflow.fade,
                        )
                      ],
                    ),
                  ),
                  if (songController.nowPlay.value.title.isNotEmpty) ...[
                    const SizedBox(width: 3),
                    const PlayerFavoriteButton(),
                    const SizedBox(width: 3),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10,),
            Expanded(
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      const SizedBox(height: 12,),
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                PlayerIconButton(
                                  tooltip: 'skipPre'.tr,
                                  icon: const Icon(Icons.skip_previous_rounded),
                                  iconSize: 24,
                                  color: colorController.color5(),
                                  onPressed: operations.skipPre,
                                ),
                                const SizedBox(width: 11),
                                GestureDetector(
                                  onTap: () async {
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
                                      child: AnimatedContainer(
                                        height: 34,
                                        width: 34,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(17),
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
                                              ),
                                            ) : TweenAnimationBuilder(
                                              duration: const Duration(milliseconds: 200), 
                                              tween: ColorTween(end: c.buffer.value ? colorController.color4() : Colors.white,),
                                              builder: (context, value, child) => Icon(
                                                Icons.play_arrow_rounded,
                                                color: value,
                                              ),
                                            )
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 11),
                                PlayerIconButton(
                                  tooltip: 'skipNext'.tr,
                                  icon: const Icon(Icons.skip_next_rounded),
                                  iconSize: 24,
                                  color: colorController.color5(),
                                  onPressed: operations.skipNext,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10,),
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
                            // thumbColor: colorController.color6(),
                            thumbColor: hoverSlider ? colorController.color6() : colorController.color5(),
                            activeTrackColor: colorController.color5(),
                            inactiveTrackColor: colorController.color4(),
                          ),
                          child: Slider(
                            value: songController.nowPlay.value.duration==0 ? 0.0 : c.playProgress.value/1000/songController.nowPlay.value.duration>1 ? 1.0 : c.playProgress.value/1000/songController.nowPlay.value.duration<0 ? 0 : c.playProgress.value/1000/songController.nowPlay.value.duration,
                            onChanged: songController.nowPlay.value.duration==0 ? null : (value){
                              operations.seekChange(value);
                            },
                            onChangeEnd: (value){
                              operations.seekSong(value);
                            },
                          ),
                        ),
                      )
                    ],
                  ),
                  Positioned(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      // mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            songController.nowPlay.value.duration==0 ? "" : convertDuration(c.playProgress.value~/1000),
                            style: TextStyle(
                              fontSize: 12,
                              color: colorController.color5()
                            ),
                          )
                        ),
                        Expanded(child: Container()),
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            songController.nowPlay.value.duration==0 ? "" : convertDuration(songController.nowPlay.value.duration),
                            style: TextStyle(
                              fontSize: 12,
                              color: colorController.color5()
                            ),
                          ),
                        )
                      ],
                    )
                  )
                ]
              )
            ),
            const SizedBox(width: 10,),
            SizedBox(
              width: 230,
              child: Padding(
                padding: const EdgeInsets.only(left: 5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 18,
                  children: [
                    _buildLyricButton(context),
                    const PlayerVolumeButton(),
                    const PlayerModeButton(),
                    PlayerPopupButton(
                      tooltip: 'playqueue'.tr,
                      icon: const Icon(Icons.playlist_play_rounded),
                      iconSize: 24,
                      contentPadding: EdgeInsets.zero,
                      content: const SizedBox(
                        height: 400,
                        width: 300,
                        child: PlayQueue(),
                      ),
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
