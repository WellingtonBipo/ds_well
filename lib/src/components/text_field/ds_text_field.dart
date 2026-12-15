import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoTextField, CupertinoIcons;
import 'package:easy_mask/easy_mask.dart';

import 'package:ds_well/src/components/button/ds_button.dart';
import 'package:ds_well/src/components/icon_button/ds_icon_button.dart';
import 'package:ds_well/src/components/loading/ds_loading.dart';
import 'package:ds_well/src/components/shimmer/ds_shimmer.dart';
import 'package:ds_well/src/components/text/ds_text.dart';
import 'package:ds_well/src/components/text/ds_text_style.dart';
import 'package:ds_well/src/theme/ds_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:utils_well/utils_well.dart';

class const DsTextField({
  final String? label,
  final String? hintText,
  final String? text,
  final FocusNode? focusNode,
  final TextEditingController? controller,
  final ValueChanged<String>? onChanged,
  final ValueChanged<String>? onSubmitted,
  final TextInputType? keyboardType,
  final Iterable<String>? autofillHints,
  final bool? obscureTextInitial,
  final TextCapitalization? textCapitalization,
  final List<DsTextFieldInputFormatter>? inputFormatters,
  final void Function()? onTap,
  final int? minLines,
  final int? maxLines = 1,
  final bool enabled = true,
  final bool readOnly = false,
  final bool enableSuggestions = true,
  final bool loading = false,
  final bool isSearch = false,
  final Future<Null> Function(String v)? onDebounce,
  final int debounceMilliseconds = 500,
  super.key,
}) extends StatefulWidget {
  static final kLabelStyle = DsTextStyle.subHeadline.medium;

  static const kTextStyle = DsTextStyle.body;

  static const kPadding = DsButton.kPadding;

  @override
  State<DsTextField> createState() => _DsTextFieldState();
}

class _DsTextFieldState extends State<DsTextField> {
  late final _obscureController = ValueNotifier(widget.obscureTextInitial);

  late final _debounce = Debouncer(
    milliseconds: widget.debounceMilliseconds,
    action: () => widget.onDebounce?.call(_controller.text),
  );

  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? _TextEditingController(widget.text);
  }

  @override
  void dispose() {
    if (_controller is _TextEditingController) _controller.dispose();
    _debounce.cancel();
    _obscureController.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    widget.onChanged?.call(value);
    _debounce.run();
  }

  @override
  Widget build(BuildContext context) {
    final theme = DsTheme.of(context);
    final textField = ValueListenableBuilder(
      valueListenable: _obscureController,
      builder: (context, obscureText, _) {
        final decoration = DsButton.kDecoration(
          context,
          .outlined,
          .enabled,
          null,
        );
        return Stack(
          children: [
            CupertinoTextField(
              focusNode: widget.focusNode,
              controller: _controller,
              placeholder: widget.hintText,
              readOnly: widget.readOnly || !widget.enabled || widget.loading,
              enabled: !widget.loading,
              onTap: widget.onTap,
              keyboardType: widget.keyboardType,
              keyboardAppearance: theme.brightness,
              onChanged: _onChanged,
              onSubmitted: widget.onSubmitted,
              enableSuggestions: widget.enableSuggestions,
              autocorrect: widget.enableSuggestions,
              autofillHints: widget.autofillHints,
              textCapitalization: widget.textCapitalization ?? .sentences,
              inputFormatters: widget.inputFormatters,
              minLines: widget.minLines,
              maxLines: widget.maxLines,
              obscureText: obscureText ?? false,
              prefix: !widget.isSearch
                  ? null
                  : Padding(
                      padding: .only(left: _prefixPaddingLeft),
                      child: Icon(
                        CupertinoIcons.search,
                        color: _Suffix._iconColor(context),
                      ),
                    ),
              suffix: widget.readOnly || !widget.enabled || widget.loading
                  ? null
                  : _Suffix(() => this),
              padding: DsTextField.kPadding.copyWith(
                left: widget.isSearch
                    ? _prefixPaddingLeft
                    : DsTextField.kPadding.left,
              ),
              style: _ts(
                theme.components.text.grades.primary,
              ),
              placeholderStyle: _ts(
                theme.components.text.grades.primary.withAlpha(150),
              ),
              decoration: decoration.boxDecoration,
            ),
            if (widget.loading)
              Positioned.fill(
                child: Container(
                  alignment: Alignment.centerLeft,
                  padding: DsTextField.kPadding * 1.1,
                  child: DsShimmer(
                    child: SizedBox(
                      width: double.infinity,
                      height: double.infinity,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: theme.components.text.grades.primary,
                          borderRadius: BorderRadius.circular(100),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );

    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          DsText(widget.label, style: DsTextField.kLabelStyle),
          const SizedBox(height: 5),
        ],
        Flexible(child: textField),
      ],
    );
  }

  TextStyle _ts(Color color) => .new(
    fontSize: DsTextField.kTextStyle.fontSize,
    fontWeight: DsTextField.kTextStyle.fontWeight,
    color: widget.loading
        ? const Color.fromARGB(0, 0, 0, 0)
        : widget.enabled
        ? color
        : color.withAlpha(100),
  );

  double get _prefixPaddingLeft => DsTextField.kPadding.left * 0.8;
}

class _Suffix extends StatelessWidget {
  const _Suffix(this._parent);

  final _DsTextFieldState Function() _parent;

  static Color _iconColor(BuildContext context) =>
      DsTheme.of(context).components.text.grades.primary.withAlpha(190);

  static EdgeInsets get padding {
    const p = DsTextField.kPadding;
    return EdgeInsets.only(
      top: p.top - 2,
      bottom: p.bottom - 2,
      left: 6,
      right: 6,
    );
  }

  @override
  Widget build(BuildContext context) {
    final parent = _parent();
    return ListenableBuilder(
      listenable: Listenable.merge([
        parent._controller,
        parent._obscureController,
      ]),
      builder: (context, _) {
        final showClear = parent._controller.text.isNotEmpty;
        final obscureText = parent._obscureController.value;
        if (!showClear && obscureText == null) return const SizedBox.shrink();
        final color = _iconColor(context);
        const style = DsTextField.kTextStyle;
        final fontSize = style.fontSize;
        final textScaler = MediaQuery.textScalerOf(context);
        return Padding(
          padding: .only(right: DsTextField.kPadding.right - padding.right),
          child: Row(
            children: [
              if (showClear)
                DsIconButton(
                  size: textScaler.scale(fontSize * 1.25),
                  color: color,
                  icon: CupertinoIcons.clear_thick_circled,
                  padding: padding,
                  onTap: () {
                    parent._controller.clear();
                    parent._onChanged('');
                  },
                ),
              if (obscureText != null)
                DsIconButton(
                  size: textScaler.scale(fontSize * 1.5),
                  color: color,
                  icon: obscureText
                      ? CupertinoIcons.eye_slash_fill
                      : CupertinoIcons.eye_fill,
                  padding: padding,
                  onTap: () => parent._obscureController.value = !obscureText,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _TextEditingController([String? text]) extends TextEditingController {
  this : super(text: text);
}

final _anyNotNumbers = RegExp('(?![0-9]).');

sealed class DsTextFieldInputFormatter extends TextInputMask {
  DsTextFieldInputFormatter(dynamic mask) : super(mask: mask);

  factory DsTextFieldInputFormatter.custom(List<String> masks) =
      _DsTextFieldInputFormatterCustom;

  factory DsTextFieldInputFormatter.not(
    Iterable<String> values,
  ) = _DsTextFieldInputFormatterNot;

  factory DsTextFieldInputFormatter.onlyNumbers({
    String textWhenEmpty = '',
    bool canStartWithZero = true,
  }) => _DsTextFieldInputFormatterOnlyNumbers(
    textWhenEmpty: textWhenEmpty,
    canStartWithZero: canStartWithZero,
  );

  factory DsTextFieldInputFormatter.date(
    Iterable<DsTextFieldInputFormatterDateMaskLayout> layout,
  ) = _DsTextFieldInputFormatterDate;

  factory DsTextFieldInputFormatter.phone({bool? emptyIsValid}) =
      _DsTextFieldInputFormatterPhone;

  String? format(String? text) => null;
  String? unFormat(String? text) => null;
  bool isValid(String? text) => true;
}

class _DsTextFieldInputFormatterCustom extends DsTextFieldInputFormatter {
  _DsTextFieldInputFormatterCustom(super.masks);
}

class _DsTextFieldInputFormatterOnlyNumbers extends DsTextFieldInputFormatter {
  _DsTextFieldInputFormatterOnlyNumbers({
    required this.textWhenEmpty,
    required this.canStartWithZero,
  }) : super('');

  final String textWhenEmpty;
  final bool canStartWithZero;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text;
    if (textWhenEmpty.isNotEmpty && text.isEmpty) text = textWhenEmpty;
    if (!canStartWithZero) {
      final number = int.tryParse(text);
      if (number != null) text = number.toString();
    }
    if (text.contains(_anyNotNumbers)) return oldValue;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _DsTextFieldInputFormatterDate extends DsTextFieldInputFormatter {
  _DsTextFieldInputFormatterDate(this.layout) : super(layout._chars);

  final Iterable<DsTextFieldInputFormatterDateMaskLayout> layout;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => TextInputMask(mask: mask).formatEditUpdate(oldValue, newValue);
}

enum DsTextFieldInputFormatterDateMaskLayout {
  dd('99'),
  mm('99'),
  yyyy('9999'),
  ;

  const DsTextFieldInputFormatterDateMaskLayout(this._chars);
  final String _chars;

  static Layouts get ddmmyyyy => [dd, mm, yyyy];
  static Layouts get mmddyyyy => [mm, dd, yyyy];
  static Layouts get yyyymmdd => [yyyy, mm, dd];
  static Layouts get yyyyddmm => [yyyy, dd, mm];
}

typedef Layouts = Iterable<DsTextFieldInputFormatterDateMaskLayout>;

extension DsTextFieldInputFormatterDateMaskLayoutParser
    on Iterable<DsTextFieldInputFormatterDateMaskLayout> {
  String get _chars => map((e) => e._chars).join('/');
}

class _DsTextFieldInputFormatterNot extends DsTextFieldInputFormatter {
  _DsTextFieldInputFormatterNot(this.values) : super('');

  final Iterable<String> values;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    for (final value in values) {
      if (newValue.text.contains(value)) return oldValue;
    }
    return newValue;
  }
}

class _DsTextFieldInputFormatterPhone extends DsTextFieldInputFormatter {
  _DsTextFieldInputFormatterPhone({this.emptyIsValid})
    : super('(99) 99999-9999');

  final bool? emptyIsValid;

  @override
  String? format(String? text) {
    return formatEditUpdate(
      TextEditingValue(),
      TextEditingValue(text: text ?? ''),
    ).text;
  }

  @override
  String? unFormat(String? text) => text?.replaceAll(_anyNotNumbers, '') ?? '';

  @override
  bool isValid(String? text) {
    if (text == null && (emptyIsValid ?? true)) return true;
    final raw = unFormat(text);
    if (raw == null) return false;
    if ((emptyIsValid ?? true) && raw.isEmpty) return true;
    return raw.length == 11;
  }
}

@DsThemePreview(group: 'DsTextField')
Widget dsTextFieldPreview() {
  return Column(
    spacing: 15,
    children: [
      DsTextField(label: 'Label'),
      DsTextField(hintText: 'Hint text'),
      DsTextField(text: 'readOnly', readOnly: true),
      DsTextField(text: 'disabled', enabled: false),
      DsTextField(text: 'loading', loading: true),
      DsTextField(
        hintText: 'obscureText',
        obscureTextInitial: true,
        controller: .new(text: 'password'),
      ),
      DsTextField(
        isSearch: true,
        hintText: 'Search',
        onDebounce: (v) async {
          DsLoading.show(true);
          await Future.delayed(const Duration(milliseconds: 1000));
          DsLoading.show(false);
        },
      ),
    ],
  );
}

// cSpell: ignore yyyyddmm
