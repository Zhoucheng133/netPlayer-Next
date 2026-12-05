import 'package:flutter/material.dart';

class CustomDropdownButton<T> extends DropdownButton<T> {
  final double? customHeight;

  @override
  double? get itemHeight => customHeight;

  CustomDropdownButton({
    super.key,
    required super.items,
    super.selectedItemBuilder,
    super.value,
    super.hint,
    super.disabledHint,
    required super.onChanged,
    super.onTap,
    super.elevation = 8,
    super.style,
    super.underline,
    super.icon,
    super.iconDisabledColor,
    super.iconEnabledColor,
    super.iconSize = 24.0,
    super.isDense = false,
    super.isExpanded = false,
    super.itemHeight = kMinInteractiveDimension,
    super.menuWidth,
    super.focusColor,
    super.focusNode,
    super.autofocus = false,
    super.dropdownColor,
    super.menuMaxHeight,
    super.enableFeedback,
    super.alignment = AlignmentDirectional.centerStart,
    super.borderRadius,
    super.padding,
    super.barrierDismissible = true,
    super.mouseCursor,
    super.dropdownMenuItemMouseCursor,
    this.customHeight,
  });
}

/// A [FormField] that contains a [CustomDropdownButton].
///
/// This mirrors [DropdownButtonFormField] but builds its own button so that
/// [customHeight] can be used as the dropdown item height, bypassing the
/// `itemHeight >= kMinInteractiveDimension` assertion in the framework.
class CustomDropdownButtonFormField<T> extends DropdownButtonFormField<T> {
  final List<DropdownMenuItem<T>>? _items;
  final DropdownButtonBuilder? _selectedItemBuilder;
  final Widget? _hint;
  final Widget? _disabledHint;
  final VoidCallback? _onTap;
  final int _elevation;
  final TextStyle? _style;
  final Widget? _icon;
  final Color? _iconDisabledColor;
  final Color? _iconEnabledColor;
  final double _iconSize;
  final bool _isDense;
  final bool _isExpanded;
  final double? _itemHeight;
  final Color? _focusColor;
  final FocusNode? _focusNode;
  final bool _autofocus;
  final Color? _dropdownColor;
  final double? _menuMaxHeight;
  final bool? _enableFeedback;
  final AlignmentGeometry _alignment;
  final BorderRadius? _borderRadius;
  final EdgeInsetsGeometry? _padding;

  /// The height of each dropdown menu item.
  ///
  /// Unlike [DropdownButtonFormField.itemHeight], this value is not constrained
  /// to [kMinInteractiveDimension], so it can be smaller than 48.
  final double? customHeight;

  // These parameters must be captured locally because [DropdownButtonFormField]
  // does not expose them as fields; only its builder closure uses them.
  // ignore: use_super_parameters
  CustomDropdownButtonFormField({
    super.key,
    required List<DropdownMenuItem<T>>? items,
    DropdownButtonBuilder? selectedItemBuilder,
    @Deprecated(
      'Use initialValue instead. '
      'This will set the initial value for the form field. '
      'This feature was deprecated after v3.33.0-1.0.pre.',
    )
    T? value,
    T? initialValue,
    Widget? hint,
    Widget? disabledHint,
    required super.onChanged,
    VoidCallback? onTap,
    int elevation = 8,
    TextStyle? style,
    Widget? icon,
    Color? iconDisabledColor,
    Color? iconEnabledColor,
    double iconSize = 24.0,
    bool isDense = true,
    bool isExpanded = false,
    double? itemHeight,
    Color? focusColor,
    FocusNode? focusNode,
    bool autofocus = false,
    Color? dropdownColor,
    super.decoration,
    super.onSaved,
    super.validator,
    super.errorBuilder,
    super.forceErrorText,
    super.autovalidateMode,
    double? menuMaxHeight,
    bool? enableFeedback,
    AlignmentGeometry alignment = AlignmentDirectional.centerStart,
    BorderRadius? borderRadius,
    EdgeInsetsGeometry? padding,
    super.barrierDismissible = true,
    super.mouseCursor,
    super.dropdownMenuItemMouseCursor,
    this.customHeight,
  }) : _items = items,
       _selectedItemBuilder = selectedItemBuilder,
       _hint = hint,
       _disabledHint = disabledHint,
       _onTap = onTap,
       _elevation = elevation,
       _style = style,
       _icon = icon,
       _iconDisabledColor = iconDisabledColor,
       _iconEnabledColor = iconEnabledColor,
       _iconSize = iconSize,
       _isDense = isDense,
       _isExpanded = isExpanded,
       _itemHeight = itemHeight,
       _focusColor = focusColor,
       _focusNode = focusNode,
       _autofocus = autofocus,
       _dropdownColor = dropdownColor,
       _menuMaxHeight = menuMaxHeight,
       _enableFeedback = enableFeedback,
       _alignment = alignment,
       _borderRadius = borderRadius,
       _padding = padding,
       super(
         items: items,
         selectedItemBuilder: selectedItemBuilder,
         initialValue: initialValue ?? value,
         hint: hint,
         disabledHint: disabledHint,
         onTap: onTap,
         elevation: elevation,
         style: style,
         icon: icon,
         iconDisabledColor: iconDisabledColor,
         iconEnabledColor: iconEnabledColor,
         iconSize: iconSize,
         isDense: isDense,
         isExpanded: isExpanded,
         focusColor: focusColor,
         focusNode: focusNode,
         autofocus: autofocus,
         dropdownColor: dropdownColor,
         menuMaxHeight: menuMaxHeight,
         enableFeedback: enableFeedback,
         alignment: alignment,
         borderRadius: borderRadius,
         padding: padding,
       );

  @override
  FormFieldBuilder<T> get builder => (FormFieldState<T> field) {
    InputDecoration effectiveDecoration = decoration.applyDefaults(
      InputDecorationTheme.of(field.context),
    );

    final bool showSelectedItem =
        _items != null &&
        _items
            .where((DropdownMenuItem<T> item) => item.value == field.value)
            .isNotEmpty;
    final bool isDropdownEnabled =
        onChanged != null && _items != null && _items.isNotEmpty;

    // If decoration hintText is provided, use it as the default value for
    // both hint and disabledHint.
    final Widget? decorationHint = effectiveDecoration.hintText != null
        ? Text(effectiveDecoration.hintText!)
        : null;
    final Widget? effectiveHint = _hint ?? decorationHint;
    final Widget? effectiveDisabledHint = _disabledHint ?? effectiveHint;
    final bool isHintOrDisabledHintAvailable = isDropdownEnabled
        ? effectiveHint != null
        : effectiveHint != null || effectiveDisabledHint != null;
    final bool isEmpty = !showSelectedItem && !isHintOrDisabledHintAvailable;

    if (field.errorText != null || effectiveDecoration.hintText != null) {
      final errorWidgetBuilder = errorBuilder;
      final Widget? error =
          field.errorText != null && errorWidgetBuilder != null
          ? errorWidgetBuilder(field.context, field.errorText!)
          : null;
      final String? errorText = error == null ? field.errorText : null;
      // Clear the decoration hintText because DropdownButton has its own hint
      // logic.
      final String? hintText = effectiveDecoration.hintText != null ? '' : null;

      effectiveDecoration = effectiveDecoration.copyWith(
        error: error,
        errorText: errorText,
        hintText: hintText,
      );
    }

    // An unfocusable Focus widget so that this widget can detect if its
    // descendants have focus or not.
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      child: Builder(
        builder: (context) => InputDecorator(
          decoration: effectiveDecoration,
          isEmpty: isEmpty,
          isFocused: Focus.of(context).hasFocus,
          child: DropdownButtonHideUnderline(
            child: CustomDropdownButton<T>(
              items: _items,
              selectedItemBuilder: _selectedItemBuilder,
              value: field.value,
              hint: effectiveHint,
              disabledHint: effectiveDisabledHint,
              onChanged: onChanged == null ? null : field.didChange,
              onTap: _onTap,
              elevation: _elevation,
              style: _style,
              icon: _icon,
              iconDisabledColor: _iconDisabledColor,
              iconEnabledColor: _iconEnabledColor,
              iconSize: _iconSize,
              isDense: _isDense,
              isExpanded: _isExpanded,
              customHeight: customHeight ?? _itemHeight,
              focusColor: _focusColor,
              focusNode: _focusNode,
              autofocus: _autofocus,
              dropdownColor: _dropdownColor,
              menuMaxHeight: _menuMaxHeight,
              enableFeedback: _enableFeedback,
              alignment: _alignment,
              borderRadius: _borderRadius,
              padding: _padding,
            ),
          ),
        ),
      ),
    );
  };
}