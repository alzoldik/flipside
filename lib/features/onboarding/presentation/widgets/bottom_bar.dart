import 'package:flutter/material.dart';

import 'package:flipside/core/widgets/pill_button.dart';
import 'package:flipside/features/onboarding/data/stories.dart';
import 'package:flipside/features/onboarding/logic/flip.dart';
import 'package:flipside/features/onboarding/logic/stage_layout.dart';

/// The dots and the two buttons, which stay while the pages change.
class BottomBar extends StatelessWidget {
  const BottomBar({
    super.key,
    required this.page,
    required this.layout,
    required this.onPage,
    required this.onLogIn,
    required this.onSignUp,
  });

  final ValueNotifier<double> page;
  final StageLayout layout;
  final ValueChanged<int> onPage;
  final VoidCallback onLogIn;
  final VoidCallback onSignUp;

  @override
  Widget build(BuildContext context) {
    final u = layout.unit;
    return SizedBox(
      width: layout.columnWidth,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          25 * u,
          0,
          25 * u,
          layout.padding.bottom + 22 * u,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _dots(),
            SizedBox(height: 8 * u),
            Row(
              spacing: 14 * u,
              children: [
                Expanded(
                  child: PillButton('Log in', filled: false, onTap: onLogIn),
                ),
                Expanded(child: PillButton('Sign up', onTap: onSignUp)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _dots() => ValueListenableBuilder(
    valueListenable: page,
    builder: (context, value, _) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < stories.length; i++)
          Semantics(
            button: true,
            selected: value.round() == i,
            label: 'Page ${i + 1} of ${stories.length}',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onPage(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 5,
                  vertical: 14,
                ),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color.lerp(ink, Colors.white, Flip(value).darkness)!
                        .withValues(
                          alpha:
                              .25 +
                              .75 * (1 - (value - i).abs()).clamp(0.0, 1.0),
                        ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
