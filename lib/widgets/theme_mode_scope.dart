import 'package:flutter/widgets.dart';

class ThemeModeScope extends InheritedWidget {
  const ThemeModeScope({
    super.key,
    required this.seedColor,
    required this.onSeedColorChanged,
    required super.child,
  });

  final Color seedColor;
  final ValueChanged<Color> onSeedColorChanged;

  static ThemeModeScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeModeScope>();
    assert(scope != null, 'ThemeModeScope is missing above this context.');
    return scope!;
  }

  @override
  bool updateShouldNotify(ThemeModeScope oldWidget) =>
      seedColor != oldWidget.seedColor;
}
