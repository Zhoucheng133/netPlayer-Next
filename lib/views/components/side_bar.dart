import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:net_player_next/variables/color_controller.dart';
import 'package:net_player_next/variables/song_controller.dart';
import 'package:net_player_next/views/components/sidebar_items.dart';
import 'package:net_player_next/views/functions/operations.dart';
import 'package:net_player_next/variables/variables.dart';

class SideBar extends StatefulWidget {
  const SideBar({super.key});

  @override
  State<SideBar> createState() => _SideBarState();
}

class _SideBarState extends State<SideBar> {

  final Controller c = Get.find();
  final ColorController colorController=Get.find();
  final SongController songController=Get.find();
  final operations=Operations();

  Future<void> addPlayListHandler(BuildContext context) async {
    var newListName=TextEditingController();
    await showDialog(
      context: context, 
      builder: (BuildContext context)=>AlertDialog(
        title: Text('addPlayList'.tr),
        content: TextField(
          autofocus: true,
          controller: newListName,
          decoration: InputDecoration(
            isCollapsed: true,
            hintText: "newListPlaceholder".tr,
            hintStyle: TextStyle(
              color: colorController.color4()
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: colorController.color4().withAlpha(100), width: 2.0),
              borderRadius: BorderRadius.circular(10),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: colorController.baseColor.value, width: 2.0),
              borderRadius: BorderRadius.circular(10),
            ),
            contentPadding: const EdgeInsets.all(10)
          ),
          onEditingComplete: (){
            operations.addPlayList(context, newListName.text);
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
              operations.addPlayList(context, newListName.text);
            }, 
            child: Text('finish'.tr)
          )
        ],
      )
    );
  }

  Future<void> logoutHandler() async {
    await showDialog(
      context: context, 
      builder: (BuildContext context)=>AlertDialog(
        title: Text('logoutTitle'.tr),
        content: Text('logoutContent'.tr),
        actions: [
          TextButton(
            onPressed: (){
              Navigator.pop(context);
            }, 
            child: Text('cancel'.tr)
          ),
          ElevatedButton(
            onPressed: (){
              operations.logout();
              Navigator.pop(context);
            }, 
            child: Text('logout'.tr)
          )
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        children: [
          SideBarItem(name: 'albums'.tr, icon: Icons.album_rounded, page: Pages.album),
          SideBarItem(name: 'artists'.tr, icon: Icons.mic_rounded, page: Pages.artist),
          SideBarItem(name: 'loved'.tr, icon: Icons.favorite_rounded, page: Pages.loved),
          SideBarItem(name: 'allSongs'.tr, icon: Icons.queue_music_rounded, page: Pages.all),
          SideBarItem(name: 'search'.tr, icon: Icons.search_rounded, page: Pages.search),
          PlayListLabel(addPlayListHandler: () => addPlayListHandler(context),),
          const PlayListPart(),
          AccountPart(logoutHandler: () => logoutHandler(),),
        ],
      ),
    );
  }
}
