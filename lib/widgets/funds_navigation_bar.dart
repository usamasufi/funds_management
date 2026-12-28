import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

class FundsNavigationBar extends StatelessWidget {
  const FundsNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const _tabs = [
    ('Home', Icons.home_outlined),
    ('Donate', Icons.volunteer_activism_outlined),
    ('Expense', Icons.receipt_long_outlined),
    ('History', Icons.history_rounded),
    ('Settings', Icons.settings_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: DecoratedBox(
              decoration: const ShapeDecoration(
                shape: StadiumBorder(),
                shadows: [
                  BoxShadow(
                    color: Color(0x260a2119),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(48),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                  child: Material(
                    color: const Color(0xac152520),
                    shape: const StadiumBorder(
                      side: BorderSide(color: Colors.white30),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final idleWidth = (constraints.maxWidth / 6.3).clamp(
                            48.0,
                            68.0,
                          );
                          return Row(
                            children: [
                              for (var index = 0; index < _tabs.length; index++)
                                SizedBox(
                                  width: index == selectedIndex
                                      ? constraints.maxWidth - idleWidth * 4
                                      : idleWidth,
                                  child: Semantics(
                                    button: true,
                                    selected: index == selectedIndex,
                                    label: _tabs[index].$1,
                                    onTap: () => onDestinationSelected(index),
                                    excludeSemantics: true,
                                    child: Tooltip(
                                      message: _tabs[index].$1,
                                      child: AnimatedContainer(
                                        duration: duration,
                                        decoration: ShapeDecoration(
                                          color: index == selectedIndex
                                              ? const Color(0x40ffffff)
                                              : Colors.transparent,
                                          shape: const StadiumBorder(),
                                        ),
                                        child: Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            customBorder: const StadiumBorder(),
                                            onTap: () =>
                                                onDestinationSelected(index),
                                            child: SizedBox(
                                              height: 48,
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    _tabs[index].$2,
                                                    size: 23,
                                                    color: Colors.white,
                                                  ),
                                                  if (index ==
                                                      selectedIndex) ...[
                                                    const SizedBox(width: 5),
                                                    Flexible(
                                                      child: Text(
                                                        _tabs[index].$1,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
