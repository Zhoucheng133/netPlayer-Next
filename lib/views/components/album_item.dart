import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:net_player_next/variables/album_controller.dart';
import 'package:net_player_next/variables/color_controller.dart';
import 'package:net_player_next/variables/song_controller.dart';
import 'package:net_player_next/variables/variables.dart';
import 'package:net_player_next/views/functions/infos.dart';
import 'package:net_player_next/views/functions/operations.dart';

class AlbumHeader extends StatefulWidget {
  const AlbumHeader({super.key});

  @override
  State<AlbumHeader> createState() => _AlbumHeaderState();
}

class _AlbumHeaderState extends State<AlbumHeader> {

  final Controller c = Get.find();
  final ColorController colorController=Get.find();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 10,),
        SizedBox(
          height: 35,
          child: Obx(()=>
            Row(
              children: [
                SizedBox(
                  width: 50,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Text(
                      'no.'.tr,
                      style: TextStyle(
                        color: colorController.darkMode.value ? Colors.white : Colors.black,
                      ),
                    ),
                  )
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Text(
                      'albumTitle'.tr,
                      style: TextStyle(
                        color: colorController.darkMode.value ? Colors.white : Colors.black,
                      ),
                    ),
                  )
                ),
                SizedBox(
                  width: 150,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Text(
                      'artist'.tr,
                      style: TextStyle(
                        color: colorController.darkMode.value ? Colors.white : Colors.black,
                      ),
                    )
                  ),
                ),
                SizedBox(
                  width: 70,
                  child: Center(
                    child: Text(
                      'songCount'.tr,
                      style: TextStyle(
                        color: colorController.darkMode.value ? Colors.white : Colors.black,
                      ),
                    )
                  ),
                ),
                SizedBox(
                  width: 50,
                  child: Center(
                    child: Icon(
                      Icons.favorite_border_rounded,
                      size: 18,
                      color: colorController.darkMode.value ? Colors.white : Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Obx(()=>
          Container(
            height: 2,
            decoration: BoxDecoration(
              color: colorController.color4(),
              borderRadius: BorderRadius.circular(2)
            ),
          ),
        )
      ],
    );
  }
}

// 专辑Item
class AlbumItem extends StatefulWidget {
  final int index;
  final AlbumItemClass data;
  final VoidCallback clearSearch;
  const AlbumItem({super.key,  required this.data, required this.index, required this.clearSearch});

  @override
  State<AlbumItem> createState() => _AlbumItemState();
}

class _AlbumItemState extends State<AlbumItem> {
  
  bool hover=false;
  final Controller c = Get.find();
  final ColorController colorController=Get.find();
  final Infos infos=Infos();
  final SongController songController=Get.find();
  final Operations operations=Operations();

  bool isLoved(){
    for (var val in songController.lovedAlbums) {
      if(val.id==widget.data.id){
        return true;
      }
    }
    return false;
  }

  Future<void> showAlbumMenu(BuildContext context, TapDownDetails details) async {
    final tapPosition = details.globalPosition;
    var val=await showMenu(
      color: colorController.darkMode.value ? colorController.selectedColor() : Colors.white,
      context: context, 
      position: RelativeRect.fromLTRB(
        tapPosition.dx,
        tapPosition.dy,
        tapPosition.dx,
        tapPosition.dy,
      ),
      items: [
        PopupMenuItem(
          value: "artist",
          enabled: widget.data.artistId.isNotEmpty,
          height: 35,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.mic_rounded,
                size: 18,
                color: colorController.darkMode.value ? Colors.white : Colors.black,
              ),
              const SizedBox(width: 5,),
              Text(
                "showArtist".tr,
                style: TextStyle(
                  color: colorController.darkMode.value ? Colors.white : Colors.black,
                ),
              )
            ],
          ),
        ),
        PopupMenuItem(
          value: isLoved() ? "delove" : "love",
          height: 35,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                isLoved() ? Icons.heart_broken_rounded : Icons.favorite_rounded,
                size: 18,
                color: colorController.darkMode.value ? Colors.white : Colors.black,
              ),
              const SizedBox(width: 5,),
              Text(
                isLoved() ? "delove".tr : "love".tr,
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
                "albumInfo".tr,
                style: TextStyle(
                  color: colorController.darkMode.value ? Colors.white : Colors.black,
                ),
              )
            ],
          ),
        )
      ]
    );

    if(val=='artist'){
      c.page.value=Pages.artist;
      c.pageId.value=widget.data.artistId;
    }else if(val=='info' && context.mounted){
      infos.albumInfo(context, widget.data);
    }else if(val=='delove'){
      if(context.mounted) operations.deloveSong(context, widget.data.id);
    }else if(val=='love'){
      if(context.mounted) operations.loveSong(context, widget.data.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: (){
        c.childCount.value=widget.data.songCount;
        if(c.page.value!=Pages.album){
          c.page.value=Pages.album;
        }
        c.pageId.value=widget.data.id;
        widget.clearSearch();
      },
      onSecondaryTapDown: (val) => showAlbumMenu(context, val),
      child: MouseRegion(
        onEnter: (_){
          setState(() {
            hover=true;
          });
        },
        onExit: (_){
          setState(() {
            hover=false;
          });
        },
        child: Obx(()=>
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            color: hover ? colorController.backgroundColor() : colorController.darkMode.value ? colorController.color2() : Colors.white,
            height: 40,
            width: double.infinity,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 50,
                  child: Center(
                    child: Text(
                      (widget.index+1).toString(),
                      style: TextStyle(
                        fontSize: 13,
                        color: colorController.darkMode.value ? Colors.white : Colors.black,
                      ),
                    )
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Text(
                      widget.data.title,
                      style: TextStyle(
                        fontSize: 13,
                        color: colorController.darkMode.value ? Colors.white : Colors.black,
                      ),
                      overflow: TextOverflow.fade,
                      softWrap: false,
                    ),
                  )
                ),
                SizedBox(
                  width: 150,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Text(
                      widget.data.artist,
                      style: TextStyle(
                        fontSize: 13,
                        color: colorController.darkMode.value ? Colors.white : Colors.black,
                      ),
                      overflow: TextOverflow.fade,
                      softWrap: false,
                    ),
                  ),
                ),
                SizedBox(
                  width: 70,
                  child: Center(
                    child: Text(
                      widget.data.songCount.toString(),
                      style: TextStyle(
                        fontSize: 13,
                        color: colorController.darkMode.value ? Colors.white : Colors.black,
                      ),
                      overflow: TextOverflow.fade,
                      softWrap: false,
                    ),
                  ),
                ),
                SizedBox(
                  width: 50,
                  child: Center(
                    child: isLoved() ? const Icon(
                      Icons.favorite_rounded,
                      color: Colors.red,
                      size: 16,
                    ) : Container(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}