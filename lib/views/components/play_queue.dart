import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:net_player_next/variables/song_controller.dart';
import 'package:net_player_next/variables/variables.dart';
import 'package:net_player_next/views/components/player_buttons.dart';
import 'package:net_player_next/views/components/queue_item.dart';

class PlayQueue extends StatefulWidget {
  const PlayQueue({super.key});

  @override
  State<PlayQueue> createState() => _PlayQueueState();
}

class _PlayQueueState extends State<PlayQueue> {

  final SongController songController=Get.find();
  final Controller c=Get.find();
  late final controller = ScrollController(
    keepScrollOffset: false,
    onAttach: (_) => WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) locateSong();
    }),
  );

  void locateSong({bool animate = false}) {
    if (!controller.hasClients) return;
    final position = controller.position;
    final index = songController.nowPlay.value.index;
    final offset = (index + 0.5) * QueueItem.height - position.viewportDimension / 2;
    final target = offset
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();
    if (animate) {
      controller.animateTo(
        target,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      controller.jumpTo(target);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      ()=> c.fullRandom.value ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.block_rounded),
            const SizedBox(height: 10,),
            Text(
              'queueNotAvaliable'.tr,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ) : Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 15, right: 15, top: 10,),
            child: SizedBox(
              height: 30,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      'playqueue'.tr,
                      style: const TextStyle(
                        fontSize: 16
                      ),
                    )
                  ),
                  PlayerIconButton(
                    icon: const Icon(Icons.my_location_rounded), 
                    tooltip: 'locate'.tr, 
                    onPressed: () => locateSong(animate: true),
                    size: 34,
                  )
                ],
              )
            ),
          ),
          const SizedBox(height: 10,),
          Expanded(
            child: ListView.builder(
              controller: controller,
              itemCount: songController.nowPlay.value.list.length,
              padding: EdgeInsets.zero,
              itemExtent: QueueItem.height,
              itemBuilder: (_, index) => QueueItem(index: index),
            ),
          ),
          const SizedBox(height: 10,),
        ],
      ),
    );
  }
}
