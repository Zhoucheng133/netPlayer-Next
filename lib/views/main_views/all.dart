import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:net_player_next/variables/song_controller.dart';
import 'package:net_player_next/views/components/empty.dart';
import 'package:net_player_next/views/components/message.dart';
import 'package:net_player_next/views/components/song_item.dart';
import 'package:net_player_next/views/components/song_skeleton.dart';
import 'package:net_player_next/views/components/view_head.dart';
import 'package:net_player_next/views/functions/operations.dart';
import 'package:net_player_next/variables/variables.dart';
import 'package:scroll_to_index/scroll_to_index.dart';

class AllView extends StatefulWidget {
  const AllView({super.key});

  @override
  State<AllView> createState() => _AllViewState();
}

class _AllViewState extends State<AllView> {

  final operations=Operations();
  final Controller c = Get.find();
  final AutoScrollController controller=AutoScrollController();
  final SongController songController=Get.find();
  TextEditingController inputController = TextEditingController();

  String searchKeyWord='';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final start = DateTime.now();
      await operations.getAllSongs(context);
      final elapsed = DateTime.now().difference(start);
      const minDuration = Duration(milliseconds: 200);
      if (elapsed < minDuration) {
        await Future.delayed(minDuration - elapsed);
      }
      c.loading.value=false;
    });
    inputController.addListener((){
      setState(() {
        searchKeyWord=inputController.text;
      });
    });
  }

  bool isPlay(int index){
    if(index==songController.nowPlay.value.index && songController.nowPlay.value.playFrom==Pages.all){
      return true;
    }
    return false;
  }

  void locateSong(){
    controller.scrollToIndex(songController.nowPlay.value.index, preferPosition: AutoScrollPosition.middle);
  }

  Future<void> refresh(BuildContext context) async {
    final start = DateTime.now();
    c.loading.value=true;
    await operations.checkAllSongPlay(context);
    final elapsed = DateTime.now().difference(start);
    const minDuration = Duration(milliseconds: 200);
    if (elapsed < minDuration) {
      await Future.delayed(minDuration - elapsed);
    }
    c.loading.value=false;
    if(context.mounted) showMessage(true, 'updateOk'.tr, context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        children: [
          Obx(() => ViewHeader(title: 'allSongs'.tr, subTitle: 'totalSongs'.trParams({'count': songController.allSongs.length.toString()}), page: Pages.all, locate: ()=>locateSong(), refresh: ()=>refresh(context), controller: inputController,),),
          const SongHeader(),
          Expanded(
            child: Obx(()=>
              c.loading.value ? const SongSkeleton() : (() {
                final filtered = songController.allSongs.where((item) =>
                  searchKeyWord.isEmpty ||
                  item.title.toLowerCase().contains(searchKeyWord.toLowerCase()) ||
                  item.artist.toLowerCase().contains(searchKeyWord.toLowerCase())
                ).toList();
                return filtered.isEmpty ? const Empty() : ListView.builder(
                  controller: controller,
                  itemCount: songController.allSongs.length,
                  itemBuilder: (BuildContext context, int index){
                    return AutoScrollTag(
                      key: ValueKey(index),
                      controller: controller,
                      index: index,
                      child: searchKeyWord.isEmpty ? Obx(() => SongItem(
                          index: index, 
                          song: songController.allSongs[index],
                          isplay: isPlay(index), 
                          from: Pages.all, 
                        )
                      ) : Obx(()=>
                        songController.allSongs[index].title.toLowerCase().contains(searchKeyWord.toLowerCase()) || songController.allSongs[index].artist.toLowerCase().contains(searchKeyWord.toLowerCase()) ? 
                        SongItem(
                          index: index, 
                          isplay: isPlay(index), 
                          from: Pages.all,
                          song: songController.allSongs[index],
                        ) : Container()
                      ),
                    );
                  }
                );
              })()
            ),
          )
        ],
      )
    );
  }
}