import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:net_player_next/variables/song_controller.dart';
import 'package:net_player_next/views/components/album_item.dart';
import 'package:net_player_next/views/components/artist_item.dart';
import 'package:net_player_next/views/components/empty.dart';
import 'package:net_player_next/views/components/message.dart';
import 'package:net_player_next/views/components/song_item.dart';
import 'package:net_player_next/views/components/song_skeleton.dart';
import 'package:net_player_next/views/components/view_head.dart';
import 'package:net_player_next/views/functions/operations.dart';
import 'package:net_player_next/variables/variables.dart';
import 'package:scroll_to_index/scroll_to_index.dart';

class LovedView extends StatefulWidget {
  const LovedView({super.key});

  @override
  State<LovedView> createState() => _LovedViewState();
}

class _LovedViewState extends State<LovedView> {

  final operations=Operations();
  final Controller c = Get.find();
  final controller=AutoScrollController();
  final SongController songController=Get.find();
  TextEditingController inputController = TextEditingController();
  String searchKeyWord='';

  String mode="song";
  
  void changeMode(String mode){
    setState(() {
      this.mode=mode;
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      operations.getLovedSongs(context);
    });
    inputController.addListener((){
      setState(() {
        searchKeyWord=inputController.text;
      });
    });
  }

  bool isPlay(int index){
    if(index==songController.nowPlay.value.index && songController.nowPlay.value.playFrom==Pages.loved){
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
    await operations.checkLovedSongPlay(context);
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
          Obx(() => LovedHeader(
            controller: inputController,
            type: mode,
            count: switch (mode) {
              'song' => songController.lovedSongs.length,
              'album' => songController.lovedAlbums.length,
              _ => songController.lovedArtists.length,
            },
            changeType: (val) => changeMode(val),
            refresh: () => refresh(context),
            locate: locateSong,
          )),
          mode=='song' ? const SongHeader() : mode=='album' ? const AlbumHeader() : const ArtistHeader(),
          Expanded(
            child: Obx(()=>
              c.loading.value ? const SongSkeleton(lovedInclude: true,) : mode=='song' ? (() {
                final filtered = songController.lovedSongs.where((item) =>
                  searchKeyWord.isEmpty ||
                  item.title.toLowerCase().contains(searchKeyWord.toLowerCase()) ||
                  item.artist.toLowerCase().contains(searchKeyWord.toLowerCase())
                ).toList();
                return filtered.isEmpty ? const Empty() : ListView.builder(
                  controller: controller,
                  itemCount: songController.lovedSongs.length,
                  itemBuilder: (BuildContext context, int index){
                    return AutoScrollTag(
                      key: ValueKey(index),
                      controller: controller,
                      index: index,
                      child: searchKeyWord.isEmpty ? Obx(()=>
                        SongItem(
                          index: index, 
                          song: songController.lovedSongs[index], 
                          isplay: isPlay(index),
                          from: Pages.loved,
                        )
                      ) : Obx(()=>
                        songController.lovedSongs[index].title.toLowerCase().contains(searchKeyWord.toLowerCase()) ||  songController.lovedSongs[index].artist.toLowerCase().contains(searchKeyWord.toLowerCase()) ? 
                        SongItem(
                          index: index, 
                          isplay: isPlay(index), 
                          from: Pages.loved,
                          song: songController.lovedSongs[index], 
                        ) : Container()
                      )
                    );
                  }
                );
              })() : mode=='album' ? (() {
                final filtered = songController.lovedAlbums.where((item) =>
                  searchKeyWord.isEmpty ||
                  item.title.toLowerCase().contains(searchKeyWord.toLowerCase()) ||
                  item.artist.toLowerCase().contains(searchKeyWord.toLowerCase())
                ).toList();
                return filtered.isEmpty ? const Empty() : ListView.builder(
                  controller: controller,
                  itemCount: songController.lovedAlbums.length,
                  itemBuilder: (BuildContext context, int index){
                    return AutoScrollTag(
                      key: ValueKey(index),
                      controller: controller,
                      index: index,
                      child: searchKeyWord.isEmpty ? Obx(()=>
                        AlbumItem(
                          index: index, 
                          data: songController.lovedAlbums[index], 
                          clearSearch: (){},
                        )
                      ) : Obx(()=>
                        songController.lovedAlbums[index].title.toLowerCase().contains(searchKeyWord.toLowerCase()) ||  songController.lovedAlbums[index].artist.toLowerCase().contains(searchKeyWord.toLowerCase()) ? 
                        AlbumItem(
                          index: index, 
                          data: songController.lovedAlbums[index], 
                          clearSearch: (){
                            setState(() {
                              searchKeyWord="";
                            });
                          },
                        ) : Container()
                      )
                    ); 
                  }
                );
              })() : (() {
                final filtered = songController.lovedArtists.where((item) =>
                  searchKeyWord.isEmpty ||
                  item['name'].toLowerCase().contains(searchKeyWord.toLowerCase())
                ).toList();
                return filtered.isEmpty ? const Empty() : ListView.builder(
                  controller: controller,
                  itemCount: songController.lovedArtists.length,
                  itemBuilder: (BuildContext context, int index){
                    return AutoScrollTag(
                      key: ValueKey(index),
                      controller: controller,
                      index: index,
                      child: searchKeyWord.isEmpty ? Obx(()=>
                        ArtistItem(
                          id: songController.lovedArtists[index]['id'],
                          index: index, 
                          name: songController.lovedArtists[index]['name'],
                          albumCount: null,
                        )
                      ) : Obx(()=>
                        songController.lovedArtists[index]["name"].toLowerCase().contains(searchKeyWord.toLowerCase())? 
                        ArtistItem(
                          index: index, 
                          id: songController.lovedArtists[index]['id'],
                          name: songController.lovedArtists[index]['name'],
                          albumCount: null,
                        ) : Container()
                      )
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