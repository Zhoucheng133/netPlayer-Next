import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:net_player_next/variables/color_controller.dart';
import 'package:net_player_next/views/components/dropdown.dart';
import 'package:net_player_next/views/components/message.dart';
import 'package:net_player_next/views/components/player_buttons.dart';
import 'package:net_player_next/views/components/setting_item.dart';
import 'package:net_player_next/views/components/view_head.dart';
import 'package:net_player_next/views/float_lyric/bridge.dart';
import 'package:net_player_next/views/float_lyric/lyric_settings.dart';
import 'package:net_player_next/views/functions/operations.dart';
import 'package:net_player_next/variables/variables.dart';
import 'package:net_player_next/views/functions/requests.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final Controller c = Get.find();
  final ColorController colorController = Get.find();
  bool refreshing = false;

  late SharedPreferences prefs;

  final operations = Operations();
  int cacheSize = 0;
  int settingsTab = 0;

  Future<void> getVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    c.version.value = 'v${packageInfo.version}';
  }

  Future<void> initPref() async {
    prefs = await SharedPreferences.getInstance();
  }

  @override
  void initState() {
    super.initState();
    getVersion();
    initPref();
    if (Platform.isMacOS) {
      getCacheSize();
    }
  }

  Future<void> getCacheSize() async {
    try {
      final Directory tempDir = await getTemporaryDirectory();
      var size = await operations.getDirectorySize(tempDir);
      setState(() {
        cacheSize = size;
      });
    } catch (_) {
      setState(() {
        cacheSize = 0;
      });
    }
  }

  Future<void> refreshLibrary(BuildContext context) async {
    await HttpRequests().refreshLibrary();
    if (context.mounted) showMessage(true, 'refreshSuccess'.tr, context);
    if (context.mounted) await operations.getAllSongs(context);
    if (context.mounted) await operations.getAlbums(context);
    if (context.mounted) await operations.getArtists(context);
    if (context.mounted) await operations.getLovedSongs(context);
    if (context.mounted) operations.nowPlayCheck(context);
    setState(() {
      refreshing = false;
    });
  }

  Future<void> clearController() async {
    final cacheDir = await getTemporaryDirectory();
    if (cacheDir.existsSync()) {
      try {
        cacheDir.deleteSync(recursive: true);
      } catch (_) {}
    }
    getCacheSize();
  }

  void wsSetting(BuildContext context) {
    var portInput = c.wsPort.value;
    var portController = TextEditingController();
    portController.text = portInput.toString();

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final border = OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(10)),
      borderSide: BorderSide(color: colors.onSurface.withAlpha(50), width: 1.5),
    );

    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('wsSettings'.tr),
        content: StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text('port'.tr),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: TextField(
                        autofocus: true,
                        controller: portController,
                        decoration: InputDecoration(
                          enabledBorder: border,
                          focusedBorder: border.copyWith(
                            borderSide: border.borderSide.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                          isCollapsed: true,
                          hintStyle: TextStyle(
                            color: colors.onSurface.withAlpha(100),
                          ),
                          isDense: true,
                          contentPadding: const EdgeInsets.all(10),
                        ),
                        autocorrect: false,
                        enableSuggestions: false,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text('cancel'.tr),
          ),
          ElevatedButton(
            onPressed: () async {
              if (portController.text.isEmpty) {
                return;
              }
              c.wsPort.value = int.parse(portController.text);
              final SharedPreferences prefs =
                  await SharedPreferences.getInstance();
              prefs.setInt('wsPort', int.parse(portController.text));
              if (context.mounted) {
                Navigator.pop(context);
                showDialog(
                  context: context,
                  builder: (BuildContext context) => AlertDialog(
                    title: Text('applyWS'.tr),
                    content: Text('restartNetp'.tr),
                    actions: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text('ok'.tr),
                      ),
                    ],
                  ),
                );
              }
            },
            child: Text('finish'.tr),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTabs(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final labels = ['basicSettings'.tr, 'categoryAdvanced'.tr, 'about'.tr];
    const icons = [
      Icons.settings_rounded,
      Icons.tune_rounded,
      Icons.info_outline_rounded,
    ];

    return SizedBox(
      width: 460,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                for (int i = 0; i < labels.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Semantics(
                    selected: settingsTab == i,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        backgroundColor: settingsTab == i
                            ? colors.primary.withValues(alpha: .13)
                            : Colors.transparent,
                        foregroundColor: settingsTab == i
                            ? colors.primary
                            : colors.onSurfaceVariant,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      icon: Icon(icons[i], size: 16),
                      label: Text(labels[i]),
                      onPressed: () => setState(() => settingsTab = i),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAdvancedSettings(BuildContext context) {
    return ListView(
      children: [
        SettingItem(
          label: 'enableWs'.tr,
          item: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              PlayerTextButton(
                onPressed: () {
                  wsSetting(context);
                },
                child: Text('settings'.tr),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Obx(
                  () => Transform.scale(
                    scale: 0.7,
                    child: Switch(
                      mouseCursor: SystemMouseCursors.basic,
                      activeTrackColor: colorController.accentColor(),
                      splashRadius: 0,
                      value: c.useWs.value,
                      onChanged: (value) {
                        operations.useWs(value, context);
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SettingItem(
          label: 'useNavidromeAPI'.tr,
          item: Obx(
            () => Transform.scale(
              scale: 0.7,
              child: Switch(
                mouseCursor: SystemMouseCursors.basic,
                activeTrackColor: colorController.accentColor(),
                splashRadius: 0,
                value: c.useNavidromeAPI.value,
                onChanged: (value) {
                  operations.toggleNavidromeAPI(value, context);
                },
              ),
            ),
          ),
        ),
        SettingItem(
          label: 'removeMissing'.tr,
          item: Obx(
            () => Transform.scale(
              scale: 0.7,
              child: Switch(
                mouseCursor: SystemMouseCursors.basic,
                activeTrackColor: colorController.accentColor(),
                splashRadius: 0,
                value: c.removeMissing.value,
                onChanged: c.useNavidromeAPI.value
                    ? (value) async {
                        c.removeMissing.value = value;
                        final prefs = await SharedPreferences.getInstance();
                        prefs.setBool("removeMissing", value);
                        if (context.mounted) {
                          operations.nowPlayCheck(context);
                        }
                      }
                    : null,
              ),
            ),
          ),
        ),
        if(Platform.isMacOS) SettingItem(
          label: 'cache'.tr,
          gap: 10.0,
          showDivider: false,
          item: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(
                () => Text(
                  operations.sizeConvert(cacheSize),
                  style: TextStyle(
                    color: colorController.darkMode.value
                        ? Colors.white
                        : Colors.black,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Obx(
                () => PlayerIconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  tooltip: 'refresh'.tr,
                  size: 32,
                  iconSize: 20,
                  color: colorController.accentColor(),
                  onPressed: () => getCacheSize(),
                ),
              ),
              PlayerTextButton(
                onPressed: () async {
                  if (await operations.clearCache(context)) {
                    clearController();
                  }
                },
                child: Text('clear'.tr),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        children: [
          ViewHeader(title: 'settings'.tr, subTitle: '', page: Pages.settings),
          const SizedBox(height: 10),
          _buildSettingsTabs(context),
          const SizedBox(height: 14),
          Expanded(
            child: switch (settingsTab) {
              0 => ListView(
                children: [
                  SettingCategory(
                    label: 'categoryPlayer'.tr,
                    icon: Icons.play_circle_outline_rounded,
                  ),
                  SettingItem(
                    label: 'savePlayed'.tr,
                    item: Obx(
                      () => Transform.scale(
                        scale: 0.7,
                        child: Switch(
                          mouseCursor: SystemMouseCursors.basic,
                          activeTrackColor: colorController.accentColor(),
                          splashRadius: 0,
                          value: c.savePlay.value,
                          onChanged: (value) {
                            operations.savePlay(value);
                          },
                        ),
                      ),
                    ),
                  ),
                  Platform.isWindows
                      ? SettingItem(
                          label: 'playBackground'.tr,
                          item: Obx(
                            () => Transform.scale(
                              scale: 0.7,
                              child: Switch(
                                mouseCursor: SystemMouseCursors.basic,
                                activeTrackColor: colorController.accentColor(),
                                splashRadius: 0,
                                value: c.closeOnRun.value,
                                onChanged: (value) {
                                  operations.closeOnRun(value);
                                },
                              ),
                            ),
                          ),
                        )
                      : Container(),
                  SettingItem(
                    label: 'enableShortcuts'.tr,
                    item: Obx(
                      () => Transform.scale(
                        scale: 0.7,
                        child: Switch(
                          mouseCursor: SystemMouseCursors.basic,
                          activeTrackColor: colorController.accentColor(),
                          splashRadius: 0,
                          value: c.useShortcut.value,
                          onChanged: (value) {
                            operations.useShortcut(value);
                          },
                        ),
                      ),
                    ),
                  ),
                  SettingItem(
                    label: 'enableLyricTranslate'.tr,
                    item: Obx(
                      () => Transform.scale(
                        scale: 0.7,
                        child: Switch(
                          mouseCursor: SystemMouseCursors.basic,
                          activeTrackColor: colorController.accentColor(),
                          splashRadius: 0,
                          value: c.lyricTranslate.value,
                          onChanged: (value) {
                            operations.lyricTranslate(value);
                          },
                        ),
                      ),
                    ),
                  ),
                  SettingItem(
                    label: 'keepScreenOnInLyric'.tr,
                    item: Obx(
                      () => Transform.scale(
                        scale: 0.7,
                        child: Switch(
                          mouseCursor: SystemMouseCursors.basic,
                          activeTrackColor: colorController.accentColor(),
                          splashRadius: 0,
                          value: c.wakeLockLyric.value,
                          onChanged: (value) async {
                            c.wakeLockLyric.value = value;
                            final prefs = await SharedPreferences.getInstance();
                            prefs.setBool("wakeLockLyric", value);
                          },
                        ),
                      ),
                    ),
                  ),
                  SettingItem(
                    label: 'playBarLyricButton'.tr,
                    item: Obx(
                      () => _ChoiceMenu<bool>(
                        value: c.playBarLyricButton.value,
                        choices: const [false, true],
                        label: (value) =>
                            value ? 'showLyric'.tr : 'floatLyric'.tr,
                        onSelected: (value) async {
                          c.playBarLyricButton.value = value;
                          final prefs = await SharedPreferences.getInstance();
                          prefs.setBool("playBarLyricButton", value);
                        },
                      ),
                    ),
                  ),
                  SettingItem(
                    label: 'floatLyric'.tr,
                    showDivider: false,
                    item: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        PlayerTextButton(
                          onPressed: () => showLyricSettings(context),
                          child: Text('settings'.tr),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Obx(
                            () => Transform.scale(
                              scale: 0.7,
                              child: Switch(
                                mouseCursor: SystemMouseCursors.basic,
                                activeTrackColor: colorController.accentColor(),
                                splashRadius: 0,
                                value: c.showFloatLyric.value,
                                onChanged: (value) {
                                  c.showFloatLyric.value = value;
                                  if (value) {
                                    FFIBridge.show();
                                    prefs.setBool("showFloatLyric", true);
                                  } else {
                                    FFIBridge.hideFloatLyric();
                                    prefs.setBool("showFloatLyric", false);
                                  }
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SettingCategory(
                    label: 'categoryAppearance'.tr,
                    icon: Icons.palette_outlined,
                  ),
                  SettingItem(
                    label: 'darkMode'.tr,
                    gap: 10.0,
                    item: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Obx(
                          () => PlayerTextButton(
                            onPressed: () =>
                                colorController.darkModePanel(context),
                            child: Text(
                              colorController.autoDark.value
                                  ? "auto".tr
                                  : colorController.darkMode.value
                                  ? "on".tr
                                  : "off".tr,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SettingItem(
                    label: 'theme'.tr,
                    gap: 10.0,
                    item: Obx(
                      () => Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (
                            int index = 0;
                            index < ColorController.accents.length;
                            index++
                          )
                            _AccentSwatch(
                              color: ColorController.accents[index],
                              label: ColorController.accentNames[index].tr,
                              selected:
                                  colorController.accentIndex.value == index,
                              onTap: () {
                                colorController.setAccent(index);
                                final accent = ColorController.accents[index];
                                FFIBridge.updateStrokeColor(
                                  (accent.r * 255.0).round().clamp(0, 255),
                                  (accent.g * 255.0).round().clamp(0, 255),
                                  (accent.b * 255.0).round().clamp(0, 255),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                  SettingItem(
                    label: 'lang'.tr,
                    gap: 10.0,
                    showDivider: false,
                    item: Obx(
                      () => _ChoiceMenu<String>(
                        value: c.lang.value.name,
                        choices: supportedLocales
                            .map((item) => item.name)
                            .toList(),
                        label: (name) => name,
                        onSelected: (name) {
                          if (name == c.lang.value.name) return;
                          final index = supportedLocales.indexWhere(
                            (item) => item.name == name,
                          );
                          if (index < 0) return;
                          c.changeLanguage(index);
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text('restartTitle'.tr),
                              content: Text('restartToApply'.tr),
                              actions: [
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text('ok'.tr),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  SettingCategory(
                    label: 'categoryNetwork'.tr,
                    icon: Icons.dns_outlined,
                  ),
                  SettingItem(
                    label: 'autoLogin'.tr,
                    item: Obx(
                      () => Transform.scale(
                        scale: 0.7,
                        child: Switch(
                          mouseCursor: SystemMouseCursors.basic,
                          activeTrackColor: colorController.accentColor(),
                          splashRadius: 0,
                          value: c.autoLogin.value,
                          onChanged: (value) {
                            operations.autoLogin(value);
                          },
                        ),
                      ),
                    ),
                  ),
                  SettingItem(
                    label: 'serviceUrl'.tr,
                    gap: 10.0,
                    item: Obx(
                      () => PlayerTextButton(
                        onPressed: () async {
                          try {
                            final url = Uri.parse(c.userInfo.value.url!);
                            await launchUrl(url);
                          } catch (_) {
                            return;
                          }
                        },
                        color: colorController.darkMode.value
                            ? Colors.white
                            : Colors.black,
                        child: Text(
                          c.userInfo.value.url ?? '',
                          softWrap: false,
                          overflow: TextOverflow.fade,
                        ),
                      ),
                    ),
                  ),
                  SettingItem(
                    label: 'refreshLibrary'.tr,
                    gap: 10.0,
                    showDivider: false,
                    item: PlayerTextButton(
                      onPressed: refreshing
                          ? null
                          : () {
                              setState(() {
                                refreshing = true;
                              });
                              refreshLibrary(context);
                            },
                      child: Text('refresh'.tr),
                    ),
                  ),
                ],
              ),
              1 => _buildAdvancedSettings(context),
              _ => const _AboutSettings(),
            },
          ),
        ],
      ),
    );
  }
}

class _AboutSettings extends StatelessWidget {
  const _AboutSettings();

  @override
  Widget build(BuildContext context) {
    final c = Get.find<Controller>();
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset('assets/icon.png', width: 100),
            const SizedBox(height: 10),
            const Text(
              'netPlayer',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 3),
            Obx(
              () => Text(
                c.version.value,
                style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
              ),
            ),
            const SizedBox(height: 20),
            InkWell(
              mouseCursor: SystemMouseCursors.click,
              onTap: () => launchUrl(
                Uri.parse('https://github.com/Zhoucheng133/netPlayer-Next'),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const FaIcon(FontAwesomeIcons.github, size: 15),
                  const SizedBox(width: 5),
                  Text('projectURL'.tr, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            InkWell(
              mouseCursor: SystemMouseCursors.click,
              onTap: () => showLicensePage(
                applicationName: 'netPlayer',
                applicationVersion: c.version.value,
                context: context,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const FaIcon(FontAwesomeIcons.certificate, size: 15),
                  const SizedBox(width: 5),
                  Text('license'.tr, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceMenu<T> extends StatelessWidget {
  const _ChoiceMenu({
    required this.value,
    required this.choices,
    required this.label,
    required this.onSelected,
  });

  final T value;
  final List<T> choices;
  final String Function(T) label;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      type: MaterialType.transparency,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: colors.outlineVariant.withValues(alpha: .65)),
        ),
        child: DropdownButtonHideUnderline(
          child: CustomDropdownButton<T>(
            focusColor: Colors.transparent,
            customHeight: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            isDense: true,
            borderRadius: BorderRadius.circular(12),
            icon: const Icon(Icons.expand_more_rounded, size: 19),
            style: Theme.of(context).textTheme.bodyMedium,
            value: value,
            items: [
              for (final item in choices)
                DropdownMenuItem<T>(value: item, child: Text(label(item))),
            ],
            onChanged: (item) {
              if (item != null) onSelected(item);
            },
          ),
        ),
      ),
    );
  }
}

class _AccentSwatch extends StatelessWidget {
  const _AccentSwatch({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Tooltip(
        message: label,
        child: InkResponse(
          onTap: onTap,
          radius: 18,
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Container(
              width: 26,
              height: 26,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? color : Colors.transparent,
                  width: 2,
                ),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                child: selected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 13,
                        color: Colors.white,
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
