import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

class DesktopNavigation extends StatelessWidget {
  const DesktopNavigation({
    super.key,
    required this.shell,
    required this.compose,
  });

  final StatefulNavigationShell shell;
  final VoidCallback compose;

  @override
  Widget build(BuildContext context) {
    const labels = ['Feed', 'Explore', 'Profile'];
    const icons = [
      Icons.dynamic_feed_outlined,
      Icons.map_outlined,
      Icons.person_outline,
    ];
    const ink = Color(0xff15382c);
    const paper = Color(0xfff6f7ed);

    return SizedBox(
      width: 216,
      child: Material(
        color: ink,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 32, 18, 16),
            children: [
              Row(
                children: [
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.restaurant_menu,
                    size: 23,
                    color: Color(0xffffb69d),
                  ),
                  const SizedBox(width: 9),
                  Text(
                    'BiteFeed',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(color: paper),
                  ),
                ],
              ),
              const SizedBox(height: 34),
              for (var index = 0; index < labels.length; index++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Semantics(
                    selected: shell.currentIndex == index,
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      selected: shell.currentIndex == index,
                      selectedTileColor: const Color(0xff315548),
                      selectedColor: paper,
                      iconColor: const Color(0xffc3dacf),
                      textColor: const Color(0xffe2ece6),
                      leading: Icon(icons[index], size: 21),
                      title: Text(labels[index]),
                      onTap: () {
                        if (index == 2) {
                          context.push('/profile');
                        } else {
                          shell.goBranch(
                            index,
                            initialLocation: index == shell.currentIndex,
                          );
                        }
                      },
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xfff9c6b1),
                  foregroundColor: const Color(0xff452216),
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: compose,
                icon: const Icon(Icons.edit_outlined, size: 19),
                label: const Text('Write review'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
