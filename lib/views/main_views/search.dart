import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:net_player_next/variables/album_controller.dart';
import 'package:net_player_next/variables/song_controller.dart';
import 'package:net_player_next/views/components/album_item.dart';
import 'package:net_player_next/views/components/empty.dart';
import 'package:net_player_next/views/components/message.dart';
import 'package:net_player_next/views/components/song_item.dart';
import 'package:net_player_next/views/components/artist_item.dart';
import 'package:net_player_next/views/components/view_head.dart';
import 'package:net_player_next/views/functions/operations.dart';
import 'package:net_player_next/variables/variables.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {

  TextEditingController controller=TextEditingController();
  final SongController songController=Get.find();
  final operations=Operations();
  String type='song';

  List<SongItemClass> songList=[];
  List<AlbumItemClass> albumList=[];
  List artistList=[];

  String nowSearch='';
  int searchRequest = 0;
  bool hasSearched=false;

  void changeType(String val){
    setState(() {
      type=val;
    });
  }

  bool isPlay(int index){
    if(index==songController.nowPlay.value.index && songController.nowPlay.value.playFrom==Pages.search && songController.nowPlay.value.fromId==nowSearch){
      return true;
    }
    return false;
  }

  Future<void> search(BuildContext context) async {
    final query = controller.text.trim();
    if (query.isEmpty) return;
    final request = ++searchRequest;
    final data = await operations.getSearch(context, query);
    if (!mounted || request != searchRequest) return;

    try {
      final songs = (data['songs'] as List? ?? [])
          .map((item) => SongItemClass.fromJson(item)..fromId = query)
          .toList();
      final albums = (data['albums'] as List? ?? [])
          .map((item) => AlbumItemClass.fromJson(item))
          .toList();
      final artists = data['artists'] as List? ?? [];
      setState(() {
        nowSearch = query;
        hasSearched = true;
        songList = songs;
        albumList = albums;
        artistList = artists;
      });
    } catch (_) {
      if (context.mounted) showMessage(false, 'searchFail'.tr, context);
    }
  }

  @override
  void initState() {
    super.initState();
    controller.addListener((){
      if(controller.text.isEmpty){
        setState(() {
          searchRequest++;
          nowSearch='';
          hasSearched=false;
          songList=[];
          albumList=[];
          artistList=[];
        });
      }
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = switch (type) {
      'song' => songList.length,
      'album' => albumList.length,
      _ => artistList.length,
    };
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        children: [
          SearchHeader(
            controller: controller, 
            type: type,
            count: count,
            changeType: (value) => changeType(value), 
            search: ()=>search(context),
          ),
          type=='song' ? const SongHeader() : 
          type=='album' ? const AlbumHeader() :
          const ArtistHeader(),

          Expanded(
            child: count == 0
                ? SearchPlaceholder(
                    hasSearched: hasSearched,
                    keyword: nowSearch,
                  )
                : ListView.builder(
              itemCount: count,
              itemBuilder: (context, index) => switch (type) {
                'song' => Obx(() => SongItem(
                  index: index,
                  song: songList[index],
                  isplay: isPlay(index),
                  from: Pages.search,
                  list: songList,
                )),
                'album' => AlbumItem(
                  index: index,
                  clearSearch: () {},
                  data: albumList[index],
                ),
                _ => ArtistItem(
                  id: artistList[index]['id'],
                  name: artistList[index]['name'],
                  albumCount: artistList[index]['albumCount'],
                  index: index,
                ),
              },
            ),
          )
        ],
      )
    );
  }
}
