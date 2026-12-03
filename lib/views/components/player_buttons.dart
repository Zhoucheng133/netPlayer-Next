import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_popup/flutter_popup.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:net_player_next/variables/color_controller.dart';
import 'package:net_player_next/variables/song_controller.dart';
import 'package:net_player_next/variables/variables.dart';
import 'package:net_player_next/views/functions/operations.dart';
import 'package:shared_preferences/shared_preferences.dart';

ButtonStyle _playerButtonStyle(double size) => IconButton.styleFrom(
  minimumSize: Size.square(size),
  fixedSize: Size.square(size),
  padding: EdgeInsets.zero,
  visualDensity: VisualDensity.standard,
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  disabledMouseCursor: SystemMouseCursors.forbidden,
);

class PlayerIconButton extends StatelessWidget {
  const PlayerIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 32,
    this.iconSize = 18,
    this.color,
    this.waitDuration = const Duration(seconds: 1)
  });

  final Widget icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final Color? color;
  final Duration waitDuration;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      preferBelow: false,
      message: tooltip,
      waitDuration: waitDuration,
      child: IconButton(
        style: _playerButtonStyle(size),
        icon: icon,
        iconSize: iconSize,
        color: color,
        onPressed: onPressed,
      ),
    );
  }
}

class PlayerTextButton extends StatelessWidget {
  const PlayerTextButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.color,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    this.minimumSize = const Size(0, 0),
    this.textStyle,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final Size minimumSize;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final colors = Get.find<ColorController>();
    return Obx(() {
      final buttonColor = colors.accentColor();
      return TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: buttonColor,
          disabledForegroundColor: buttonColor,
          overlayColor: buttonColor.withAlpha(20),
          padding: padding,
          minimumSize: minimumSize,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: textStyle ?? Theme.of(context).textTheme.bodyMedium,
        ),
        child: child,
      );
    });
  }
}

class PlayerFavoriteButton extends StatelessWidget {
  const PlayerFavoriteButton({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    final songs = Get.find<SongController>();
    final colors = Get.find<ColorController>();
    return Obx(() {
      final id = songs.nowPlay.value.id;
      final loved = songs.lovedSongs.any((song) => song.id == id);
      return PlayerIconButton(
        tooltip: loved ? 'delove'.tr : 'love'.tr,
        icon: Icon(
          loved ? Icons.favorite_rounded : Icons.favorite_border_outlined,
        ),
        color: loved ? Colors.red : colors.accentColor(),
        size: size,
        onPressed: () {
          if (loved) {
            Operations().deloveSong(context, id);
          } else {
            Operations().loveSong(context, id);
          }
        },
      );
    });
  }
}

class PlayerPopupButton extends StatelessWidget {
  const PlayerPopupButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.content,
    this.contentPadding = const EdgeInsets.all(8),
    this.size = 32,
    this.iconSize = 18,
    this.color,
  });

  final Widget icon;
  final String tooltip;
  final Widget content;
  final EdgeInsets contentPadding;
  final double size;
  final double iconSize;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = Get.find<ColorController>();
    return Obx(() {
      final background = colors.darkMode.value ? colors.selectedColor() : Colors.white;
      final foreground = color ?? colors.accentColor();
      return CustomPopup(
        backgroundColor: background,
        arrowColor: background,
        contentPadding: contentPadding,
        content: content,
        child: Builder(
          builder: (context) => PlayerIconButton(
            icon: icon,
            tooltip: tooltip,
            size: size,
            iconSize: iconSize,
            color: foreground,
            onPressed: () =>
                context.findAncestorStateOfType<CustomPopupState>()!.show(),
          ),
        ),
      );
    });
  }
}

class PlayerVolumeButton extends StatelessWidget {
  const PlayerVolumeButton({super.key, this.size = 32});

  final double size;

  static IconData _volumeIcon(int volume) {
    if (volume == 0) return FontAwesomeIcons.volumeXmark;
    return volume > 50
        ? FontAwesomeIcons.volumeHigh
        : FontAwesomeIcons.volumeLow;
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<Controller>();
    final colors = Get.find<ColorController>();
    final operations = Operations();

    void setVolume(int volume) {
      controller.volume.value = volume;
      controller.handler.customAction('setVolume', {'volume': volume});
    }

    return Obx(
      () => PlayerPopupButton(
        icon: FaIcon(_volumeIcon(controller.volume.value)),
        tooltip: 'adjustVolume'.tr,
        size: size,
        iconSize: 14,
        content: Listener(
          onPointerSignal: (event) {
            if (event is PointerScrollEvent) {
              setVolume(
                (controller.volume.value + event.scrollDelta.dy * 0.1)
                    .clamp(0, 100)
                    .toInt(),
              );
              operations.saveVolume();
            }
          },
          child: SizedBox(
            height: 35,
            child: Obx(() {
              final volume = controller.volume.value;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PlayerIconButton(
                    icon: FaIcon(_volumeIcon(volume)),
                    tooltip: volume == 0 ? 'unmute'.tr : 'mute'.tr,
                    size: 35,
                    iconSize: 14,
                    color: colors.accentColor(),
                    onPressed: () {
                      if (volume > 0) {
                        controller.lastVolume = volume;
                        setVolume(0);
                      } else {
                        setVolume(controller.lastVolume);
                      }
                      operations.saveVolume();
                    },
                  ),
                  Transform.translate(
                    offset: const Offset(-10, 0),
                    child: SizedBox(
                      width: 100,
                      child: SliderTheme(
                        data: SliderThemeData(
                          overlayShape: const RoundSliderOverlayShape(overlayRadius: 15),
                          trackHeight: 2,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 6,
                            elevation: 0,
                            pressedElevation: 2,
                          ),
                          mouseCursor: WidgetStateProperty.all(SystemMouseCursors.basic),
                          thumbColor: colors.accentColor(),
                          activeTrackColor: colors.accentColor(),
                          inactiveTrackColor: colors.selectedColor(),
                        ),
                        child: Slider(
                          value: volume / 100,
                          onChanged: (value) => setVolume((value * 100).toInt()),
                          onChangeEnd: (_) => operations.saveVolume(),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 35,
                    child: Text(
                      '$volume%',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

class PlayerModeButton extends StatelessWidget {
  const PlayerModeButton({super.key, this.size = 32});

  final double size;

  static const _modes = [
    (value: 'list', label: 'loop', icon: Icons.repeat_rounded),
    (value: 'repeat', label: 'single', icon: Icons.repeat_one_rounded),
    (value: 'random', label: 'shuffle', icon: Icons.shuffle_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<Controller>();
    final colors = Get.find<ColorController>();
    return Obx(() {
      final disabled = controller.fullRandom.value;
      final mode = controller.playMode.value;
      final icon = disabled
          ? Icons.shuffle
          : _modes
                .firstWhere(
                  (item) => item.value == mode,
                  orElse: () => _modes.last,
                )
                .icon;
      return Tooltip(
        message: disabled ? 'nowFullShuffle'.tr : 'playMode'.tr,
        waitDuration: const Duration(seconds: 1),
        child: PopupMenuButton<String>(
          enabled: !disabled,
          tooltip: '',
          icon: Icon(icon, color: disabled ? Theme.of(context).brightness==Brightness.dark ? Colors.grey[600] : Colors.grey[400] : null),
          iconColor: colors.accentColor(),
          iconSize: 18,
          style: _playerButtonStyle(size),
          color: colors.darkMode.value ? colors.selectedColor() : Colors.white,
          onSelected: (value) async {
            controller.playMode.value = value;
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('playMode', value);
          },
          itemBuilder: (context) => [
            for (final item in _modes)
              PopupMenuItem(
                value: item.value,
                height: 40,
                child: Row(
                  children: [
                    Icon(item.icon, size: 18),
                    const SizedBox(width: 5),
                    Text(item.label.tr),
                  ],
                ),
              ),
          ],
        ),
      );
    });
  }
}
