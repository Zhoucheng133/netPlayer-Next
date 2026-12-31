import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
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

class PlayerPopupButton extends StatefulWidget {
  const PlayerPopupButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.content,
    this.contentPadding = const EdgeInsets.all(6),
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
  State<PlayerPopupButton> createState() => _PlayerPopupButtonState();
}

class _PlayerPopupButtonState extends State<PlayerPopupButton>
    with SingleTickerProviderStateMixin {
  final _menu = MenuController();
  late final AnimationController _animation;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      reverseDuration: const Duration(milliseconds: 160),
    );
    _scale = _animation.drive(CurveTween(curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  void _toggle() {
    if (!_menu.isOpen) {
      _menu.open();
    } else if (_animation.status == AnimationStatus.reverse) {
      _animation.forward();
    } else {
      _menu.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Get.find<ColorController>();
    return RawMenuAnchor(
      controller: _menu,
      consumeOutsideTaps: true,
      onOpen: () => _animation.forward(),
      onCloseRequested: (hideOverlay) {
        if (_animation.status == AnimationStatus.reverse) return;
        _animation.reverse().then((_) => hideOverlay());
      },
      overlayBuilder: (context, info) {
        final anchor = info.anchorRect;
        final above = anchor.center.dy >= info.overlaySize.height / 2;
        const margin = 8.0;
        const gap = 4.0;
        final insets = EdgeInsets.fromLTRB(
          margin,
          above ? margin : anchor.bottom + gap,
          margin,
          above ? info.overlaySize.height - anchor.top + gap : margin,
        );
        return Obx(() {
          final background = colors.darkMode.value
              ? colors.selectedColor()
              : Colors.white;
          return Padding(
            padding: insets,
            child: CustomSingleChildLayout(
              delegate: _PopupLayout(anchor.center - insets.topLeft, above, _scale),
              child: ScaleTransition(
                scale: _scale,
                alignment: Alignment.topLeft,
                child: TapRegion(
                  groupId: info.tapRegionGroupId,
                  onTapOutside: (_) => _menu.close(),
                  child: Material(
                    elevation: 8,
                    color: background,
                    borderRadius: BorderRadius.circular(10),
                    clipBehavior: Clip.antiAlias,
                    child: Padding(
                      padding: widget.contentPadding,
                      child: widget.content,
                    ),
                  ),
                ),
              ),
            ),
          );
        });
      },
      child: Obx(() {
        final accent = colors.accentColor();
        return PlayerIconButton(
          icon: widget.icon,
          tooltip: widget.tooltip,
          size: widget.size,
          iconSize: widget.iconSize,
          color: widget.color ?? accent,
          onPressed: _toggle,
        );
      }),
    );
  }
}

class _PopupLayout extends SingleChildLayoutDelegate {
  _PopupLayout(this.origin, this.above, this.scale) : super(relayout: scale);

  final Offset origin;
  final bool above;
  final Animation<double> scale;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final left = (origin.dx - childSize.width / 2)
        .clamp(0.0, size.width - childSize.width)
        .toDouble();
    final target = Offset(left, above ? size.height - childSize.height : 0);
    // Move the scaled top-left corner from the button to the clamped position.
    return Offset.lerp(origin, target, scale.value)!;
  }

  @override
  bool shouldRelayout(_PopupLayout oldDelegate) =>
      origin != oldDelegate.origin ||
      above != oldDelegate.above ||
      scale != oldDelegate.scale;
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
