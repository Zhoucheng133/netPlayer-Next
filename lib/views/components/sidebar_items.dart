import 'package:auto_size_text/auto_size_text.dart';
import 'package:clipboard/clipboard.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:net_player_next/variables/color_controller.dart';
import 'package:net_player_next/variables/playlist_controller.dart';
import 'package:net_player_next/variables/song_controller.dart';
import 'package:net_player_next/views/components/empty.dart';
import 'package:net_player_next/views/components/message.dart';
import 'package:net_player_next/views/functions/operations.dart';
import 'package:net_player_next/variables/variables.dart';
import 'package:skeletons_forked/skeletons_forked.dart';

class _PlaybackSourceIcon extends StatelessWidget {
  final Pages page;
  final String? playlistId;
  final IconData icon;

  const _PlaybackSourceIcon({
    required this.page,
    required this.icon,
    this.playlistId,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<Controller>();
    final songs = Get.find<SongController>();
    final colors = Theme.of(context).colorScheme;

    return Obx(() {
      final nowPlay = songs.nowPlay.value;
      final source = nowPlay.playFrom == Pages.random ? Pages.all : nowPlay.playFrom;
      final playingHere = controller.isPlay.value &&
          nowPlay.id.isNotEmpty &&
          source == page &&
          (page != Pages.playList || nowPlay.fromId == playlistId);

      return Icon(
        playingHere ? Icons.equalizer_rounded : icon,
        size: 16,
        color: playingHere ? colors.primary : colors.onSurface,
        semanticLabel: playingHere ? 'nowPlaying'.tr : null,
      );
    });
  }
}

class SideBarItem extends StatefulWidget {
  final String name;
  final IconData icon;
  final Pages page;

  const SideBarItem({super.key, required this.name, required this.icon, required this.page});

  @override
  State<SideBarItem> createState() => _SideBarItemState();
}

class _SideBarItemState extends State<SideBarItem> {

  final Controller c = Get.find();
  final ColorController colorController=Get.find();
  bool onHover=false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, top: 5),
      child: Obx(
        ()=> TweenAnimationBuilder(
          tween: ColorTween(end: c.page.value==widget.page ? colorController.color3() :  onHover ? colorController.color2() : colorController.color1(),),
          duration: const Duration(milliseconds: 200), 
          builder: (_, value, __) {
            return Material(
              clipBehavior: Clip.antiAlias,
              color: value,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                hoverColor: Colors.transparent,
                focusColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: (){
                  c.page.value=widget.page;
                  c.pageId.value='';
                },
                child: MouseRegion(
                  onEnter: (_){
                    setState(() {
                      onHover=true;
                    });
                  },
                  onExit: (_){
                    setState(() {
                      onHover=false;
                    });
                  },
                  child: SizedBox(
                    height: 35,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Row(
                        children: [
                          _PlaybackSourceIcon(page: widget.page, icon: widget.icon),
                          const SizedBox(width: 5,),
                          Flexible(
                            child: Text(
                              widget.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colorController.darkMode.value ? Colors.white : Colors.black,
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }
        ),
      ),
    );
  }
}

class PlayListLabel extends StatelessWidget {
  final VoidCallback addPlayListHandler;

  const PlayListLabel({super.key, required this.addPlayListHandler});

  @override
  Widget build(BuildContext context) {
    final colors = Get.find<ColorController>();
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 10, top: 8),
      child: Obx(() {
        final foreground = colors.darkMode.value ? Colors.white70 : Colors.black87;
        final actionStyle = IconButton.styleFrom(
          foregroundColor: foreground,
          fixedSize: const Size.square(32),
          minimumSize: Size.zero,
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 10, end: 2),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 2,
                children: [
                  Text(
                    'playLists'.tr,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: foreground,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        style: actionStyle,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        tooltip: 'refresh'.tr,
                        onPressed: () => Operations().getAllPlayLists(
                          context,
                          showOkFlash: true,
                        ),
                      ),
                      IconButton(
                        style: actionStyle,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        tooltip: 'addPlayList'.tr,
                        onPressed: addPlayListHandler,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Divider(height: 6, thickness: 1, color: colors.color3()),
          ],
        );
      }),
    );
  }
}

class AccountPart extends StatefulWidget {
  final VoidCallback logoutHandler;
  const AccountPart({super.key, required this.logoutHandler});

  @override
  State<AccountPart> createState() => _AccountPartState();
}

class _AccountPartState extends State<AccountPart> {

  final Controller c = Get.find();
  final ColorController colorController=Get.find();

  var hoverSetting=false;
  var hoverLogout=false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, top: 5, bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Obx(
              ()=> TweenAnimationBuilder(
                tween: ColorTween(end: c.page.value==Pages.settings ? colorController.color3() : hoverSetting ? colorController.color2() : colorController.color1(),),
                duration: const Duration(milliseconds: 200),
                builder: (_, value, __) {
                  return Material(
                    borderRadius: BorderRadius.circular(10),
                    color: value,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      hoverColor: Colors.transparent,
                      focusColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      onTap: (){
                        c.page.value=Pages.settings;
                        c.pageId.value='';
                      },
                      child: Tooltip(
                        message: 'settings'.tr,
                        waitDuration: const Duration(seconds: 1),
                        child: MouseRegion(
                          onEnter: (_){
                            setState(() {
                              hoverSetting=true;
                            });
                          },
                          onExit: (_){
                            setState(() {
                              hoverSetting=false;
                            });
                          },
                          child: SizedBox(
                            height: 35,
                            child: Center(
                              child: Icon(
                                Icons.settings_rounded,
                                size: 16,
                                color: colorController.darkMode.value ? Colors.white : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }
              ),
            )
          ),
          const SizedBox(width: 10,),
          Expanded(
            child: Obx(
              ()=> TweenAnimationBuilder(
                tween: ColorTween(end: hoverLogout ? colorController.color2() : colorController.color1(),),
                duration: const Duration(milliseconds: 200),
                builder: (_, value, __) {
                  return Material(
                    borderRadius: BorderRadius.circular(10),
                    color: value,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      hoverColor: Colors.transparent,
                      focusColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      onTap: (){
                        widget.logoutHandler();
                      },
                      child: Tooltip(
                        message: 'logout'.tr,
                        waitDuration: const Duration(seconds: 1),
                        child: MouseRegion(
                          onEnter: (_){
                            setState(() {
                              hoverLogout=true;
                            });
                          },
                          onExit: (_){
                            setState(() {
                              hoverLogout=false;
                            });
                          },
                          child: SizedBox(
                            height: 35,
                            child: Center(
                              child: Icon(
                                Icons.logout_rounded,
                                size: 16,
                                color: colorController.darkMode.value ? Colors.white : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }
              ),
            )
          )
        ],
      ),
    );
  }
}

class PlayListPart extends StatefulWidget {
  const PlayListPart({super.key});

  @override
  State<PlayListPart> createState() => _PlayListPartState();
}

class _PlayListPartState extends State<PlayListPart> {

  final Controller c = Get.find();
  final PlaylistController playlistController=Get.find();
  final operations=Operations();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      operations.getAllPlayLists(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(left: 10),
        child: Obx(()=>
          playlistController.playLists.isEmpty ? const NoPlaylist() : ListView.builder(
            itemCount: playlistController.playLists.length,
            itemBuilder: (BuildContext context, int index)=>PlayListItem(name: playlistController.playLists[index].name, id: playlistController.playLists[index].id)
          )
        )
      ),
    );
  }
}

class PlayListItem extends StatefulWidget {
  final String name;
  final String id;
  const PlayListItem({super.key, required this.name, required this.id});

  @override
  State<PlayListItem> createState() => _PlayListItemState();
}

class _PlayListItemState extends State<PlayListItem> {

  bool onHover=false;
  final Controller c = Get.find();
  Operations operations=Operations();
  final ColorController colorController=Get.find();
  final PlaylistController playlistController=Get.find();

  Future<void> showPlaylistMenu(BuildContext context, TapDownDetails details) async {
    final tapPosition = details.globalPosition;
    var val=await showMenu(
      context: context, 
      color: colorController.darkMode.value ? colorController.color3() : Colors.white,
      position: RelativeRect.fromLTRB(
        tapPosition.dx,
        tapPosition.dy,
        tapPosition.dx,
        tapPosition.dy,
      ),
      items: [
        PopupMenuItem(
          value: "rename",
          height: 35,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.edit_rounded,
                size: 18,
                color: colorController.darkMode.value ? Colors.white : Colors.black,
              ),
              const SizedBox(width: 5,),
              Text(
                "rename".tr,
                style: TextStyle(
                  color: colorController.darkMode.value ? Colors.white : Colors.black,
                ),
              )
            ],
          ),
        ),
        PopupMenuItem(
          value: "del",
          height: 35,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.delete_rounded,
                size: 18,
                color: colorController.darkMode.value ? Colors.white : Colors.black,
              ),
              const SizedBox(width: 5,),
              Text(
                "delete".tr,
                style: TextStyle(
                  color: colorController.darkMode.value ? Colors.white : Colors.black,
                ),
              )
            ],
          ),
        ),
        PopupMenuItem(
          value: "info",
          height: 35,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.info_rounded,
                size: 18,
                color: colorController.darkMode.value ? Colors.white : Colors.black,
              ),
              const SizedBox(width: 5,),
              Text(
                "playlistInfo".tr,
                style: TextStyle(
                  color: colorController.darkMode.value ? Colors.white : Colors.black,
                ),
              )
            ],
          ),
        )
      ]
    );
    if(val=='del' && context.mounted){
      showDialog(
        context: context, 
        builder: (BuildContext context)=>AlertDialog(
          title: Text('deletePlayList'.tr),
          content: Text('deletePlayListContent'.tr),
          actions: [
            TextButton(
              onPressed: (){
                Navigator.pop(context);
              }, 
              child: Text('cancel'.tr)
            ),
            ElevatedButton(
              onPressed: (){
                operations.delPlayList(context, widget.id);
                Navigator.pop(context);
              }, 
              child: Text('delete'.tr)
            )
          ],
        )
      );
    }else if(val=='rename' && context.mounted){
      var newName=TextEditingController();
      showDialog(
        context: context, 
        builder: (BuildContext context)=>AlertDialog(
          title: Text('rename'.tr),
          content: TextField(
            autofocus: true,
            controller: newName,
            decoration: InputDecoration(
              hintText: widget.name,
              hintStyle: TextStyle(
                color: colorController.color4()
              ),
              border: const OutlineInputBorder(),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: colorController.color4().withAlpha(100), width: 2.0),
                borderRadius: BorderRadius.circular(10),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: colorController.color5(), width: 2.0),
                borderRadius: BorderRadius.circular(10),
              ),
              isCollapsed: true,
              contentPadding: const EdgeInsets.all(10),
            ),
            onEditingComplete: (){
              operations.renamePlayList(context, widget.id, newName.text);
              Navigator.pop(context);
            },
          ),
          actions: [
            TextButton(
              onPressed: (){
                Navigator.pop(context);
              },
              child: Text('cancel'.tr)
            ),
            ElevatedButton(
              onPressed: (){
                operations.renamePlayList(context, widget.id, newName.text);
                Navigator.pop(context);
              }, 
              child: Text('finish'.tr),
            )
          ],
        )
      );
    }else if(val=='info' && context.mounted){
      if(playlistController.playLists.isEmpty){
        return;
      }
      PlayListItemClass item=playlistController.playLists.firstWhere((item)=>item.id==widget.id);
      showDialog(
        context: context, 
        builder: (context)=>AlertDialog(
          title: Text('playlistInfo'.tr),
          content: SizedBox(
            width: 300,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    item.id.isNotEmpty ?
                    "${c.userInfo.value.url}/rest/getCoverArt?v=1.12.0&c=netPlayer&f=json&u=${c.userInfo.value.username}&t=${c.userInfo.value.token}&s=${c.userInfo.value.salt}&id=${item.id}" : 
                    "${c.userInfo.value.url}/rest/getCoverArt?v=1.12.0&c=netPlayer&f=json&u=${c.userInfo.value.username}&t=${c.userInfo.value.token}&s=${c.userInfo.value.salt}",
                    width: 100,
                    frameBuilder:(context, child, frame, wasSynchronouslyLoaded){
                      if (wasSynchronouslyLoaded) {
                        return child;
                      }
                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: frame != null ? child : const SkeletonAvatar(
                          style: SkeletonAvatarStyle(
                            width: 100,
                            height: 100
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10,),
                Row(
                  children: [
                    SizedBox(
                      width: 100,
                      child: Text(
                        'playListName'.tr,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                    Expanded(
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: (){
                            FlutterClipboard.copy(item.name).then((_){
                              if(context.mounted){
                                showMessage(true, 'copied'.tr, context);
                              }
                            });
                          },
                          child: Text(
                            item.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                    )
                  ],
                ),
                const SizedBox(height: 5,),
                Row(
                  children: [
                    SizedBox(
                      width: 100,
                      child: Text(
                        'playListCount'.tr,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        // getList['songCount'].toString(),
                        item.songCount.toString()
                      )
                    )
                  ],
                ),
                const SizedBox(height: 5,),
                Row(
                  children: [
                    SizedBox(
                      width: 100,
                      child: Text(
                        'totalDuration'.tr,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        operations.convertDuration(item.duration),
                      )
                    )
                  ],
                ),
                const SizedBox(height: 5,),
                Row(
                  children: [
                    SizedBox(
                      width: 100,
                      child: Text(
                        'playlistId'.tr,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                    Expanded(
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: (){
                            FlutterClipboard.copy(item.id).then((_){
                              if(context.mounted){
                                showMessage(true, 'copied'.tr, context);
                              }
                            });
                          },
                          child: Text(
                            // getList['id'],
                            item.id,
                            maxLines: 2,
                          ),
                        ),
                      )
                    )
                  ],
                ),
                const SizedBox(height: 5,),
                Row(
                  children: [
                    SizedBox(
                      width: 100,
                      child: Text(
                        'created'.tr,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        operations.formatIsoString(item.created),
                      )
                    )
                  ],
                ),
                const SizedBox(height: 5,),
                Row(
                  children: [
                    SizedBox(
                      width: 100,
                      child: Text(
                        'changed'.tr,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        operations.formatIsoString(item.changed),
                      )
                    )
                  ],
                ),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: ()=>Navigator.pop(context), 
              child: Text("ok".tr)
            )
          ],
        )
      );
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Obx(
        ()=> TweenAnimationBuilder(
          tween: ColorTween(end: c.page.value==Pages.playList && c.pageId.value==widget.id ? colorController.color3() :  onHover ? colorController.color2() : colorController.color1()),
          duration: const Duration(milliseconds: 200), 
          builder: (_, value, __) {
            return Material(
              clipBehavior: Clip.antiAlias,
              color: value,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                hoverColor: Colors.transparent,
                focusColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: (){
                  c.page.value=Pages.playList;
                  c.pageId.value=widget.id;
                },
                child: MouseRegion(
                  onEnter: (_){
                    setState(() {
                      onHover=true;
                    });
                  },
                  onExit: (_){
                    setState(() {
                      onHover=false;
                    });
                  },
                  child: SizedBox(
                    height: 35,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Row(
                        children: [
                          _PlaybackSourceIcon(
                            page: Pages.playList,
                            playlistId: widget.id,
                            icon: Icons.playlist_play_rounded,
                          ),
                          const SizedBox(width: 5,),
                          Expanded(
                            child: AutoSizeText(
                              widget.name,
                              style: TextStyle(
                                fontSize: 14,
                                color: colorController.darkMode.value ? Colors.white : Colors.black,
                              ),
                              maxLines: 1,
                              minFontSize: 12,
                              maxFontSize: 14,
                              overflow: TextOverflow.ellipsis,
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }
        ),
      ),
    );
  }
}
