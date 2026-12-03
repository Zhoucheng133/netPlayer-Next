import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:net_player_next/variables/color_controller.dart';

/// 通用空状态占位提示。
class Empty extends StatelessWidget {
  final IconData icon;
  final String? title;
  final String? message;
  final bool compact;

  const Empty({
    super.key,
    this.icon = Icons.inbox_rounded,
    this.title,
    this.message,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final accent = Get.find<ColorController>().accentColor();
      return _PlaceholderLayout(
        icon: icon,
        accent: accent,
        title: title ?? 'emptyTitle'.tr,
        message: message ?? 'emptyTip'.tr,
        compact: compact,
      );
    });
  }
}

/// 搜索页专用的占位提示。
///
/// [hasSearched] 为 false 时提示用户输入关键词，
/// 为 true 时表示搜索已完成但没有匹配的结果。
class SearchPlaceholder extends StatelessWidget {
  final bool hasSearched;
  final String keyword;

  const SearchPlaceholder({
    super.key,
    required this.hasSearched,
    required this.keyword,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final accent = Get.find<ColorController>().accentColor();
      if (!hasSearched) {
        return _PlaceholderLayout(
          icon: Icons.travel_explore_rounded,
          accent: accent,
          title: 'searchIdleTitle'.tr,
          message: 'searchIdleTip'.tr,
        );
      }
      return _PlaceholderLayout(
        icon: Icons.search_off_rounded,
        accent: accent,
        title: 'searchNoResultTitle'.tr,
        message: 'searchNoResultTip'.tr,
        keyword: keyword,
      );
    });
  }
}

class NoPlaylist extends StatelessWidget {
  const NoPlaylist({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final accent = Get.find<ColorController>().accentColor();
      return _PlaceholderLayout(
        icon: Icons.queue_music_rounded,
        accent: accent,
        title: 'noplaylist'.tr,
        compact: true,
      );
    });
  }
}

class _PlaceholderLayout extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String? message;
  final String? keyword;
  final bool compact;

  const _PlaceholderLayout({
    required this.icon,
    required this.accent,
    required this.title,
    this.message,
    this.keyword,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final colors = theme.colorScheme;

    final badgeSize = compact ? 46.0 : 84.0;
    final badgeRadius = compact ? 14.0 : 26.0;
    final iconSize = compact ? 19.0 : 34.0;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 24,
          vertical: compact ? 8 : 20,
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) => Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, (1 - value) * 8),
              child: child,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: badgeSize,
                height: badgeSize,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(badgeRadius),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      accent.withAlpha(dark ? 54 : 34),
                      accent.withAlpha(dark ? 14 : 8),
                    ],
                  ),
                  border: Border.all(color: accent.withAlpha(dark ? 70 : 46)),
                ),
                child: Icon(icon, size: iconSize, color: accent),
              ),
              SizedBox(height: compact ? 10 : 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: compact ? 12 : 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: .1,
                  color: colors.onSurface,
                ),
              ),
              if (message != null) ...[
                const SizedBox(height: 6),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: compact ? 170 : 330),
                  child: Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: compact ? 11 : 12.5,
                      height: 1.5,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
              if (keyword != null && keyword!.isNotEmpty) ...[
                const SizedBox(height: 14),
                _KeywordPill(keyword: keyword!, accent: accent),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _KeywordPill extends StatelessWidget {
  final String keyword;
  final Color accent;

  const _KeywordPill({required this.keyword, required this.accent});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(maxWidth: 280),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: accent.withAlpha(18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: accent.withAlpha(45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_rounded, size: 13, color: accent),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              '“$keyword”',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
