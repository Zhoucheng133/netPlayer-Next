import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:get/get.dart';
import 'package:net_player_next/variables/color_controller.dart';
import 'package:net_player_next/variables/lyric_controller.dart';
import 'package:net_player_next/variables/song_controller.dart';
import 'package:net_player_next/variables/variables.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef _Close = Void Function();
typedef _Settings = Void Function(Int32, Int32);
typedef _WindowState = Void Function(Int32, Int32, Int32);
typedef _Show =
    Void Function(Pointer<Utf8>, Double, Int32, Int32, Int32, Int32);

class FFIBridge {
  // One preference keeps the lock flag and signed desktop coordinates together.
  static const _windowKey = 'floatLyricWindow';
  static (int, int, int)? _pendingWindow;

  static final _library = DynamicLibrary.open(
    Platform.isMacOS ? 'libFloatLyric.dylib' : 'libFloatLyric.dll',
  );

  static final _show = _library
      .lookupFunction<
        _Show,
        void Function(Pointer<Utf8>, double, int, int, int, int)
      >('ShowFloatLyric');
  static final _hide = _library
      .lookupFunction<Void Function(), void Function()>('HideFloatLyric');
  static final _update = _library
      .lookupFunction<
        Void Function(Pointer<Utf8>),
        void Function(Pointer<Utf8>)
      >('UpdateLyric');
  static final _setLabels = _library
      .lookupFunction<
        Void Function(Pointer<Utf8>, Pointer<Utf8>),
        void Function(Pointer<Utf8>, Pointer<Utf8>)
      >('SetFloatLyricLabels');
  static final updateStrokeColor = _library
      .lookupFunction<
        Void Function(Int32, Int32, Int32),
        void Function(int, int, int)
      >('UpdateStrokeColor');

  // The native panel can outlive any individual play bar or settings page.
  static final _closed = NativeCallable<_Close>.listener(() {
    _saveVisibility(false);
  })..keepIsolateAlive = false;
  static final _changed = NativeCallable<_Settings>.listener((
    int fontSize,
    int opacity,
  ) async {
    final controller = Get.find<LyricController>();
    controller.fontSize.value = fontSize;
    controller.opacity.value = opacity;
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt('fontSize', fontSize);
    prefs.setInt('opacity', opacity);
  })..keepIsolateAlive = false;
  static final _windowChanged = NativeCallable<_WindowState>.listener((
    int locked,
    int centerX,
    int top,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_windowKey, ['$locked', '$centerX', '$top']);
  })..keepIsolateAlive = false;

  static void _registerCallbacks() {
    _library.lookupFunction<
      Void Function(Pointer<NativeFunction<_Close>>),
      void Function(Pointer<NativeFunction<_Close>>)
    >('RegisterCloseCallback')(_closed.nativeFunction);
    _library.lookupFunction<
      Void Function(Pointer<NativeFunction<_Settings>>),
      void Function(Pointer<NativeFunction<_Settings>>)
    >('RegisterSettingsCallback')(_changed.nativeFunction);
    _library.lookupFunction<
      Void Function(Pointer<NativeFunction<_WindowState>>),
      void Function(Pointer<NativeFunction<_WindowState>>)
    >('RegisterWindowStateCallback')(_windowChanged.nativeFunction);
  }

  static Future<void> _saveVisibility(bool visible) async {
    Get.find<Controller>().showFloatLyric.value = visible;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('showFloatLyric', visible);
  }

  static void restore(SharedPreferences prefs) {
    final saved = prefs.getStringList(_windowKey)?.map(int.tryParse).toList();
    _pendingWindow = switch (saved) {
      [int locked, int x, int y]
          when (locked == 0 || locked == 1) &&
              x == x.toSigned(32) &&
              y == y.toSigned(32) =>
        (locked, x, y),
      _ => null,
    };
    final controller = Get.find<LyricController>();
    controller.fontSize.value = (prefs.getInt('fontSize') ?? 30).clamp(12, 120);
    controller.opacity.value = (prefs.getInt('opacity') ?? 50).clamp(0, 100);
    final visible = prefs.getBool('showFloatLyric') ?? false;
    Get.find<Controller>().showFloatLyric.value = visible;
    if (visible) _showCurrent();
  }

  static void setVisible(bool visible) {
    if (visible) {
      _showCurrent();
    } else {
      _hide();
    }
    _saveVisibility(visible);
  }

  static void _sendLabels() {
    using((arena) {
      _setLabels(
        'fontSize'.tr.toNativeUtf8(allocator: arena),
        'opacity'.tr.toNativeUtf8(allocator: arena),
      );
    });
  }

  static String? _status(Controller c) =>
      c.lyric.length == 1 && c.lyric.first.isStatus
      ? c.lyric.first.lyric
      : null;

  static void updateLanguage() {
    _sendLabels();
    final status = _status(Get.find<Controller>());
    if (status != null) updateLyric(status);
  }

  static void _showCurrent() {
    _registerCallbacks();
    if (_pendingWindow case (final locked, final x, final y)) {
      _library.lookupFunction<_WindowState, void Function(int, int, int)>(
        'RestoreFloatLyricWindow',
      )(locked, x, y);
      _pendingWindow = null;
    }
    _sendLabels();
    final c = Get.find<Controller>();
    final settings = Get.find<LyricController>();
    final color = Get.find<ColorController>().baseColor.value;
    final song = Get.find<SongController>().nowPlay.value;
    final index = c.lyricLine.value - 1;
    final content = index >= 0 && index < c.lyric.length
        ? c.lyric[index].lyric
        : _status(c) ?? '${song.artist} - ${song.title}';
    using((arena) {
      _show(
        content.toNativeUtf8(allocator: arena),
        settings.opacity.value.toDouble(),
        settings.fontSize.value,
        (color.r * 255).round().clamp(0, 255),
        (color.g * 255).round().clamp(0, 255),
        (color.b * 255).round().clamp(0, 255),
      );
    });
  }

  static void updateLyric(String text) {
    if (Get.find<Controller>().showFloatLyric.value) {
      using((arena) => _update(text.toNativeUtf8(allocator: arena)));
    }
  }
}
