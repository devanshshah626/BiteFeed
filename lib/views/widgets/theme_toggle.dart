import 'package:flutter/material.dart';

final biteFeedThemeMode = ValueNotifier(ThemeMode.system);

class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      tooltip: dark ? 'Switch to light mode' : 'Switch to dark mode',
      icon: Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
      onPressed: () =>
          biteFeedThemeMode.value = dark ? ThemeMode.light : ThemeMode.dark,
    );
  }
}
