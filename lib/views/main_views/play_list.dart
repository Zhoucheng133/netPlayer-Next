import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:net_player_next/variables/playlist_controller.dart';
import 'package:net_player_next/variables/song_controller.dart';
import 'package:net_player_next/views/components/empty.dart';
import 'package:net_player_next/views/components/message.dart';
import 'package:net_player_next/views/components/song_item.dart';
import 'package:net_player_next/views/components/song_skeleton.dart';
import 'package:net_player_next/views/components/view_head.dart';
import 'package:net_player_next/views/functions/operations.dart';
import 'package:net_player_next/variables/variables.dart';
import 'package:scroll_to_index/scroll_to_index.dart';

class PlayListView extends StatefulWidget {
  const PlayListView({super.key});

  @override
  State<PlayListView> createState() => _PlayListViewState();
}

class _PlayListViewState extends State<PlayListView> {
  
  final Controller c = Get.find();
  final operations=Operations();
  final AutoScrollController controller=AutoScrollController();
  final SongController songController=Get.find();
  final PlaylistController playlistController=Get.find();
  List<SongItemClass> list=[];
  String listId='';
  TextEditingController inputController = TextEditingController();
  String searchKeyWord='';
  late Worker listener;

  @override
  void initState() {
    super.initState();
    listener=ever(c.pageId, (newVal)=>pageIdListener(newVal));
    inputController.addListener((){
      setState(() {
        searchKeyWord=inputController.text;
      });
    });
  }

  @override
  void dispose() {
    listener.dispose();
    super.dispose();
  }
  

  Future<void> pageIdListener(String newId) async {
    if(c.page.value==Pages.playList){
      c.childCount.value=playlistController.playLists.where((item)=>item.id==newId).first.songCount;
      c.loading.value=true;
      final start = DateTime.now();
      list=[];
      setState(() {
        name=playlistController.playLists.firstWhere((item)=>item.id==newId).name;
        length=playlistController.playLists.firstWhere((item)=>item.id==newId).songCount;
        listId=newId;
      });
      var temp=await operations.getPlayList(context, newId);
      setState(() {
        list=temp.map((item)=>SongItemClass.fromJson(item)).toList();
        for (var item in list) {
          item.fromId=listId;
        }
      });
      final elapsed = DateTime.now().difference(start);
      const minDuration = Duration(milliseconds: 200);
      if (elapsed < minDuration) {
        await Future.delayed(minDuration - elapsed);
      }
      c.loading.value=false;
    }
  }

  String name='';
  int length=0;

  bool isPlay(int index){
    if(index==songController.nowPlay.value.index && songController.nowPlay.value.playFrom==Pages.playList && songController.nowPlay.value.fromId==listId){
      return true;
    }
    return false;
  }

  void locateSong(){
    controller.scrollToIndex(songController.nowPlay.value.index, preferPosition: AutoScrollPosition.middle);
  }

  Future<void> silentRefresh() async {
    var tmpList=await operations.getPlayList(context, listId);
    setState(() {
      list=tmpList.map((item)=>SongItemClass.fromJson(item)).toList();
    });
    if(songController.nowPlay.value.playFrom==Pages.playList && songController.nowPlay.value.fromId==listId){
      int index=list.indexWhere((item) => item.id==songController.nowPlay.value.id);
      if(index!=-1){
        songController.nowPlay.value.index=index;
        songController.nowPlay.value.list=list;
        songController.nowPlay.refresh();
      }else{
        c.handler.stop();
        songController.nowPlay.value=NowPlay(
          id: '', 
          title: '', 
          artist: '', 
          duration: 0, 
          fromId: '', 
          album: '', 
          albumId: '', 
          artistId: '', 
          created: '', 
          list: [], 
          playFrom: Pages.none, 
          index: 0
        );
      }
    }
  }

  Future<void> refresh(BuildContext context) async {
    c.childCount.value=playlistController.playLists.where((item)=>item.id==c.pageId.value).first.songCount;
    final start = DateTime.now();
    c.loading.value=true;
    var tmpList=await operations.getPlayList(context, listId);
    setState(() {
      list=tmpList.map((item)=>SongItemClass.fromJson(item)).toList();
    });
    final elapsed = DateTime.now().difference(start);
    const minDuration = Duration(milliseconds: 200);
    if (elapsed < minDuration) {
      await Future.delayed(minDuration - elapsed);
    }
    c.loading.value=false;
    if(songController.nowPlay.value.playFrom==Pages.playList && songController.nowPlay.value.fromId==listId){
      int index=list.indexWhere((item) => item.id==songController.nowPlay.value.id);
      if(index!=-1){
        songController.nowPlay.value.index=index;
        songController.nowPlay.value.list=list;
        songController.nowPlay.refresh();
      }else{
        c.handler.stop();
        songController.nowPlay.value=NowPlay(
          id: '', 
          title: '', 
          artist: '', 
          duration: 0, 
          fromId: '', 
          album: '', 
          albumId: '', 
          artistId: '', 
          created: '', 
          list: [], 
          playFrom: Pages.none, 
          index: 0
        );
      }
    }
    if(context.mounted) showMessage(true, 'updateOk'.tr, context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        children: [
          Obx(()=>ViewHeader(title: name, subTitle: 'totalSongs'.trParams({'count': length.toString()}), page: Pages.playList, id: c.pageId.value, locate: locateSong, refresh: ()=>refresh(context), controller: inputController,),),
          const SongHeader(),
          Expanded(
            child: Obx(()=>
              c.loading.value ? SongSkeleton(count: c.childCount.value,) : (() {
                final filteredList = list.where((item) => 
                  searchKeyWord.isEmpty || 
                  item.title.toLowerCase().contains(searchKeyWord.toLowerCase()) || 
                  item.artist.toLowerCase().contains(searchKeyWord.toLowerCase())
                ).toList();
                return filteredList.isEmpty ? const Empty() : ListView.builder(
                  controller: controller,
                  itemCount: list.length,
                  itemBuilder: (BuildContext context, int index){
                    return AutoScrollTag(
                      key: ValueKey(index), 
                      controller: controller, 
                      index: index,
                      child: searchKeyWord.isEmpty ? Obx(()=>
                        SongItem(
                          index: index, 
                          song: list[index], 
                          isplay: isPlay(index), 
                          from: Pages.playList, 
                          list: list, 
                          refresh: ()=>silentRefresh(),
                        ),
                      ): list[index].title.toLowerCase().contains(searchKeyWord.toLowerCase()) || list[index].artist.toLowerCase().contains(searchKeyWord.toLowerCase()) ? 
                      Obx(()=>SongItem(
                        index: index, 
                        song: list[index], 
                        isplay: isPlay(index), 
                        from: Pages.playList, 
                        list: list, 
                        refresh: ()=>silentRefresh(),
                      )) : Container()
                    );
                  }
                );
              })(),
            ),
          )
        ],
      )
    );
  }
}