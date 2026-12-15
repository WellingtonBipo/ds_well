part of 'ds_theme.dart';

class const DsThemeWidget({
  final DsTheme? theme,
  final DsThemeMode? mode,
  final Widget Function(BuildContext context)? builder,
  final Widget? child,
  super.key,
}) extends StatefulWidget {
  @override
  State<DsThemeWidget> createState() => _DsThemeWidgetState();
}

class _DsThemeWidgetState extends State<DsThemeWidget> {
  late final _Notifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = _Notifier(this).._init();
    if (_notifier._parent == null) loadingNotifier.addListener(_setState);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _notifier._listenPlatformBrightness(
      () => MediaQuery.platformBrightnessOf(context),
    );
  }

  @override
  void dispose() {
    _notifier.dispose();
    if (_notifier._parent == null) loadingNotifier.removeListener(_setState);
    super.dispose();
  }

  void _setState() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return _InheritedNotifier(
      notifier: _notifier,
      child: DsLoading.overlay(
        show: _notifier._parent == null && loadingNotifier.value,
        child: widget.builder != null
            ? Builder(builder: widget.builder!)
            : widget.child ?? const SizedBox(),
      ),
    );
  }
}

class const _InheritedNotifier({
  required super.notifier,
  required super.child,
}) extends InheritedNotifier {}

class _Notifier(final _DsThemeWidgetState _state) extends ChangeNotifier {
  //
  late DsThemeMode _mode;

  Brightness? _brightness;

  late var _theme = DsThemeEffective();

  late final _parent = _state.context
      .findAncestorStateOfType<_DsThemeWidgetState>();

  void _init() {
    final parent = _parent;
    _mode = _state.widget.mode ?? parent?._notifier._mode ?? .system;
    _brightness = parent != null
        ? null
        : PlatformDispatcher.instance.platformBrightness;
    parent?._notifier.addListener(_setTheme);
    if (parent == null) _setModeFromCache();
    _setTheme();
  }

  @override
  void dispose() {
    final parent = _parent;
    parent?._notifier.removeListener(_setTheme);
    super.dispose();
  }

  Future<void> _setModeFromCache() async {
    if (_state.widget.mode != null) return;
    final storage = await SharedPreferences.getInstance();
    final modeText = storage.getString('ds_well_appearance_mode');
    final mode = DsThemeMode.values.getByNameOrNull(modeText);
    if (mode != null) _setMode(mode);
  }

  void _setMode(DsThemeMode mode) {
    if (_mode == mode) return;
    _mode = mode;
    _setTheme();
    SharedPreferences.getInstance().then(
      (s) => s.setString('ds_well_appearance_mode', mode.name),
    );
  }

  void _listenPlatformBrightness(Brightness Function() brightness) {
    if (_parent != null) return;
    final b = brightness();
    if (_brightness == b) return;
    _brightness = b;
    _setTheme(false);
    addPostFrameCallback(notifyListeners);
  }

  void _setTheme([bool notify = true]) {
    final parent = _parent;

    final brightness = switch (_mode) {
      DsThemeMode.system =>
        _brightness ??
            parent?._notifier._brightness ??
            PlatformDispatcher.instance.platformBrightness,
      DsThemeMode.light => Brightness.light,
      DsThemeMode.dark => Brightness.dark,
    };

    _theme = DsThemeEffective(
      isSystemMode: _mode.isSystem,
      brightness: brightness,
    ).mergeWith(_state.widget.theme);

    if (notify) notifyListeners();
  }
}
