import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:net_player_next/variables/color_controller.dart';
import 'package:net_player_next/variables/song_controller.dart';
import 'package:net_player_next/variables/variables.dart';
import 'package:net_player_next/views/functions/operations.dart';

class ViewHeader extends StatelessWidget {
  final String title;
  final String subTitle;
  final Pages page;
  final String? id;
  final VoidCallback? locate;
  final VoidCallback? refresh;
  final TextEditingController? controller;

  const ViewHeader({
    super.key,
    required this.title,
    required this.subTitle,
    required this.page,
    this.id,
    this.locate,
    this.refresh,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final c = Get.find<Controller>();
    final songs = Get.find<SongController>();

    return Obx(() {
      final isDetail =
          c.pageId.value.isNotEmpty &&
          (page == Pages.album || page == Pages.artist);
      final showWarning =
          page == Pages.all &&
          songs.allSongs.length >= 500 &&
          c.authorization.isEmpty;
      final nowPlaying = songs.nowPlay.value;
      final canLocate =
          nowPlaying.playFrom == page &&
          (page != Pages.playList || nowPlaying.fromId == id);

      return _HeaderLayout(
        title: title,
        subTitle: subTitle,
        leading: isDetail
            ? BackButton(onPressed: () => c.pageId.value = '')
            : null,
        countNote: showWarning
            ? Tooltip(
                message: 'overCountTip'.tr,
                child: const Icon(
                  Icons.warning_rounded,
                  size: 14,
                  color: Colors.orange,
                ),
              )
            : null,
        titleAction: page == Pages.all
            ? Semantics(
                toggled: c.fullRandom.value,
                child: IconButton.filled(
                  tooltip: 'shuffleAllSongs'.tr,
                  onPressed: () => Operations().fullRandomPlaySwitcher(context),
                  icon: Icon(
                    c.fullRandom.value
                        ? Icons.stop_rounded
                        : Icons.shuffle_rounded,
                  ),
                ),
              )
            : null,
        actions: [
          if (controller case final input?)
            _HeaderSearchField(controller: input),
          if (locate != null)
            IconButton(
              tooltip: 'locate'.tr,
              onPressed: canLocate ? locate : null,
              icon: const Icon(Icons.my_location_rounded),
            ),
          if (!isDetail && refresh != null)
            IconButton(
              tooltip: 'refresh'.tr,
              onPressed: refresh,
              icon: const Icon(Icons.refresh_rounded),
            ),
        ],
      );
    });
  }
}

class _HeaderLayout extends StatelessWidget {
  final String title;
  final String subTitle;
  final Widget? leading;
  final Widget? titleAction;
  final Widget? countNote;
  final List<Widget> actions;

  const _HeaderLayout({
    required this.title,
    this.subTitle = '',
    this.leading,
    this.titleAction,
    this.countNote,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final colors = Get.find<ColorController>();
    final scaler = MediaQuery.textScalerOf(context);
    final titleHeight = math.max(28.0, scaler.scale(20) * 1.4);
    final subTitleHeight = math.max(18.0, scaler.scale(13) * 1.4);

    final heading = IntrinsicWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: titleHeight,
            child: Row(
              children: [
                Obx(
                  () => Container(
                    width: 4,
                    height: 20,
                    decoration: BoxDecoration(
                      color: colors.baseColor.value,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: dark ? Colors.white : Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: subTitleHeight,
            child: Row(
              children: [
                if (subTitle.isNotEmpty)
                  Flexible(
                    child: Text(
                      subTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: dark
                            ? Colors.grey.shade400
                            : Colors.grey.shade700,
                      ),
                    ),
                  ),
                if (countNote != null) ...[
                  const SizedBox(width: 6),
                  countNote!,
                ],
              ],
            ),
          ),
        ],
      ),
    );

    return IconButtonTheme(
      data: IconButtonThemeData(
        style: IconButton.styleFrom(
          iconSize: 19,
          minimumSize: const Size.square(34),
          fixedSize: const Size.square(34),
          padding: EdgeInsets.zero,
          visualDensity: VisualDensity.standard,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 10)],
          Expanded(
            child: Row(
              children: [
                Flexible(child: heading),
                if (titleAction != null) ...[
                  const SizedBox(width: 10),
                  titleAction!,
                ],
              ],
            ),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(width: 8),
            Row(spacing: 4, children: actions),
          ],
        ],
      ),
    );
  }
}

String _countSubtitle(String type, int count) {
  final total = 'total'.tr.trimRight();
  final unit = '${type}Total'.tr;
  return '$total $count$unit';
}

class SearchHeader extends StatelessWidget {
  final TextEditingController controller;
  final String type;
  final int count;
  final ValueChanged<String> changeType;
  final VoidCallback search;

  const SearchHeader({
    super.key,
    required this.controller,
    required this.type,
    required this.count,
    required this.changeType,
    required this.search,
  });

  @override
  Widget build(BuildContext context) {
    return _HeaderLayout(
      title: 'search'.tr,
      subTitle: _countSubtitle(type, count),
      titleAction: _HeaderTypeButtons(
        type: type,
        changeType: changeType,
        searching: true,
      ),
      actions: [
        _HeaderSearchField(controller: controller, onEditingComplete: search),
      ],
    );
  }
}

class LovedHeader extends StatelessWidget {
  final TextEditingController controller;
  final String type;
  final int count;
  final ValueChanged<String> changeType;
  final VoidCallback locate;
  final VoidCallback refresh;

  const LovedHeader({
    super.key,
    required this.controller,
    required this.type,
    required this.count,
    required this.changeType,
    required this.locate,
    required this.refresh,
  });

  @override
  Widget build(BuildContext context) {
    final songController = Get.find<SongController>();
    return _HeaderLayout(
      title: 'loved'.tr,
      subTitle: _countSubtitle(type, count),
      titleAction: _HeaderTypeButtons(type: type, changeType: changeType),
      actions: [
        _HeaderSearchField(controller: controller),
        if (type == 'song')
          Obx(
            () => IconButton(
              tooltip: 'locate'.tr,
              onPressed: songController.nowPlay.value.playFrom == Pages.loved
                  ? locate
                  : null,
              icon: const Icon(Icons.my_location_rounded),
            ),
          ),
        IconButton(
          tooltip: 'refresh'.tr,
          onPressed: refresh,
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    );
  }
}

class _HeaderTypeButtons extends StatelessWidget {
  final String type;
  final ValueChanged<String> changeType;
  final bool searching;

  const _HeaderTypeButtons({
    required this.type,
    required this.changeType,
    this.searching = false,
  });

  @override
  Widget build(BuildContext context) {
    const types = [
      ('song', Icons.music_note_rounded, 'songs', 'searchSong'),
      ('album', Icons.album_rounded, 'albums', 'searchAlbum'),
      ('artist', Icons.mic_rounded, 'artists', 'searchArtist'),
    ];

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        for (final (value, icon, label, searchLabel) in types)
          IconButton.outlined(
            tooltip: (searching ? searchLabel : label).tr,
            isSelected: value == type,
            onPressed: () {
              if (value != type) changeType(value);
            },
            icon: Icon(icon),
          ),
      ],
    );
  }
}

class _HeaderSearchField extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback? onEditingComplete;

  const _HeaderSearchField({required this.controller, this.onEditingComplete});

  @override
  State<_HeaderSearchField> createState() => _HeaderSearchFieldState();
}

class _HeaderSearchFieldState extends State<_HeaderSearchField> {
  final appController = Get.find<Controller>();
  final focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    focusNode.addListener(_updateInputFocus);
  }

  void _updateInputFocus() {
    appController.onInput.value = focusNode.hasFocus;
  }

  @override
  void dispose() {
    if (focusNode.hasFocus) appController.onInput.value = false;
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final controller = widget.controller;
    final border = OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(20)),
      borderSide: BorderSide(color: colors.primary.withAlpha(0), width: 1.5),
    );

    return SizedBox(
      width: 180,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        textInputAction: widget.onEditingComplete == null
            ? TextInputAction.done
            : TextInputAction.search,
        onEditingComplete: widget.onEditingComplete,
        style: theme.textTheme.bodyMedium,
        decoration: InputDecoration(
          hintText: 'search'.tr,
          isDense: true,
          filled: true,
          fillColor: colors.surfaceContainerHigh,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: border.borderSide.copyWith(color: colors.primary),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 9,
          ),
          prefixIcon: const Icon(Icons.search_rounded, size: 18),
          prefixIconConstraints: const BoxConstraints(minWidth: 32),
          suffixIconConstraints: const BoxConstraints(
            maxHeight: 34,
            maxWidth: 34,
          ),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return IconButton(
                tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                icon: const Icon(Icons.close_rounded, size: 17),
                onPressed: () {
                  controller.clear();
                  focusNode.requestFocus();
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
