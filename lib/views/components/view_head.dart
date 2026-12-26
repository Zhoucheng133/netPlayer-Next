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
    final ColorController colorController=Get.find<ColorController>();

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
        onBack: isDetail ? () => c.pageId.value = '' : null,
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
                child: c.fullRandom.value ? IconButton.filled(
                  padding: EdgeInsets.zero,
                  alignment: Alignment.center,
                  constraints: const BoxConstraints.tightFor(
                    width: 32,
                    height: 32,
                  ),
                  tooltip: 'shuffleAllSongs'.tr,
                  onPressed: () => Operations().fullRandomPlaySwitcher(context),
                  style: IconButton.styleFrom(
                    backgroundColor: colorController.accentColor(),
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                  icon: const Icon(
                    Icons.shuffle_rounded,
                  ),
                ) : IconButton.outlined(
                  padding: EdgeInsets.zero,
                  alignment: Alignment.center,
                  constraints: const BoxConstraints.tightFor(
                    width: 32,
                    height: 32,
                  ),
                  tooltip: 'shuffleAllSongs'.tr,
                  onPressed: () => Operations().fullRandomPlaySwitcher(context),
                  icon: const Icon(
                    Icons.shuffle_rounded,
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
  final VoidCallback? onBack;
  final Widget? titleAction;
  final bool anchorActionToTitle;
  final Widget? countNote;
  final List<Widget> actions;

  const _HeaderLayout({
    required this.title,
    this.subTitle = '',
    this.onBack,
    this.titleAction,
    this.anchorActionToTitle = false,
    this.countNote,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final colors = Get.find<ColorController>();
    final backSize = MediaQuery.textScalerOf(context).scale(20);

    const accentWidth = 4.0;
    const accentGap = 8.0;
    const actionGap = 15.0;
    final titleStyle = DefaultTextStyle.of(context).style.copyWith(
      fontSize: 20,
      fontWeight: FontWeight.bold,
      color: dark ? Colors.white : Colors.black,
    );

    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Obx(
              () => Container(
                width: accentWidth,
                height: 20,
                decoration: BoxDecoration(
                  color: colors.accentColor(),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(width: accentGap),
            if (onBack != null) ...[
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: onBack,
                style: IconButton.styleFrom(
                  iconSize: backSize,
                  minimumSize: Size.zero,
                  fixedSize: Size.square(MediaQuery.textScalerOf(context).scale(28)),
                ),
              ),
              const SizedBox(width: 5),
            ],
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: titleStyle,
              ),
            ),
          ],
        ),
        if (subTitle.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    subTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: dark ? Colors.grey.shade400 : Colors.grey.shade700,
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
    );

    // Anchor the category controls to the title while leaving space for the count below.
    final Widget titleColumn;
    if (anchorActionToTitle) {
      final titleWidth = TextPainter.computeWidth(
        text: TextSpan(text: title, style: titleStyle),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        locale: Localizations.localeOf(context),
        maxLines: 1,
      );
      const categoryOffset = 72.0;
      titleColumn = SizedBox(
        width:
            accentWidth + accentGap + titleWidth + categoryOffset - actionGap,
        child: heading,
      );
    } else {
      titleColumn = IntrinsicWidth(child: heading);
    }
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
          Expanded(
            child: Row(
              children: [
                Flexible(child: titleColumn),
                if (titleAction != null) ...[
                  const SizedBox(width: actionGap),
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
  final key = switch (type) {
    'album' => 'totalAlbums',
    'artist' => 'totalArtists',
    _ => 'totalSongs',
  };
  return key.trParams({'count': count.toString()});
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
      titleAction: _CategoryButtons(
        type: type,
        changeType: changeType,
        searching: true,
      ),
      anchorActionToTitle: true,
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
      titleAction: _CategoryButtons(type: type, changeType: changeType),
      anchorActionToTitle: true,
      actions: [
        _HeaderSearchField(controller: controller),
        Visibility(
          visible: type == 'song',
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: Obx(
            () => IconButton(
              tooltip: 'locate'.tr,
              onPressed: songController.nowPlay.value.playFrom == Pages.loved
                  ? locate
                  : null,
              icon: const Icon(Icons.my_location_rounded),
            ),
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

class _CategoryButtons extends StatelessWidget {
  final String type;
  final ValueChanged<String> changeType;
  final bool searching;

  const _CategoryButtons({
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

  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    focusNode.addListener(_updateInputFocus);
  }

  void _updateInputFocus() {
    appController.onInput.value = focusNode.hasFocus;
    setState(() {});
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
      borderSide: BorderSide(color: colors.onSurface.withAlpha(0), width: 1.5),
    );

    final background = colors.surfaceContainerHigh;
    final hoverColor = theme.inputDecorationTheme.hoverColor ?? theme.hoverColor;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        width: 180,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          borderRadius: border.borderRadius,
          color: _hovered && !focusNode.hasFocus
              ? Color.alphaBlend(hoverColor, background)
              : background,
        ),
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
            filled: false,
            enabledBorder: border,
            focusedBorder: border.copyWith(
              borderSide: border.borderSide.copyWith(color: colors.onSurface),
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
      ),
    );
  }
}
