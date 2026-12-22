import 'package:flutter/material.dart';

import 'package:flipside/features/onboarding/data/stories.dart';
import 'package:flipside/features/onboarding/logic/flip.dart';
import 'package:flipside/features/onboarding/logic/stage_layout.dart';

/// The words of one page. The pages slide with the finger, and the words of the
/// second one rise together with the sheet.
class StoryPage extends StatelessWidget {
  const StoryPage({
    super.key,
    required this.index,
    required this.page,
    required this.layout,
  });

  final int index;
  final ValueNotifier<double> page;
  final StageLayout layout;

  @override
  Widget build(BuildContext context) {
    final words = index == 0 ? _welcome() : _story();
    return AnimatedBuilder(
      animation: page,
      child: words,
      builder: (context, child) {
        final flip = Flip(page.value);
        // Between the first two pages nothing slides: one fades, one rises.
        final hold = page.value < 1 ? (page.value - index) : 0.0;
        final rise = index == 1 && page.value < 1
            ? layout.sheetTop(flip.sheet) - layout.sheetTop(1)
            : 0.0;
        return Transform.translate(
          offset: Offset(hold * layout.size.width, rise),
          child: Opacity(opacity: flip.textOpacity(index), child: child),
        );
      },
    );
  }

  double get _u => layout.unit;

  Widget _column(List<Widget> children, CrossAxisAlignment align) => Align(
    alignment: Alignment.topCenter,
    child: SizedBox(
      width: layout.columnWidth,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 25 * _u),
        child: Column(crossAxisAlignment: align, children: children),
      ),
    ),
  );

  Widget _title(TextAlign align) => Text(
    stories[index].title,
    textAlign: align,
    style: TextStyle(
      fontSize: 42 * _u,
      height: 1.14,
      letterSpacing: -1.1 * _u,
      fontWeight: FontWeight.w400,
    ),
  );

  Widget _text(TextAlign align) => Text(
    stories[index].text,
    textAlign: align,
    style: TextStyle(fontSize: 16 * _u, height: 1.45),
  );

  Widget _welcome() => Padding(
    padding: EdgeInsets.only(
      top: layout.padding.top + layout.size.height * .075,
    ),
    child: _column([
      SizedBox(width: 280 * _u, child: _title(TextAlign.center)),
      SizedBox(height: 14 * _u),
      SizedBox(width: 300 * _u, child: _text(TextAlign.center)),
      SizedBox(height: 6 * _u),
      Text.rich(
        TextSpan(
          text: stories[index].note,
          children: [
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Icon(Icons.arrow_forward_rounded, size: 18 * _u),
            ),
          ],
        ),
        style: TextStyle(fontSize: 16 * _u, fontWeight: FontWeight.w700),
      ),
    ], CrossAxisAlignment.center),
  );

  Widget _story() => Padding(
    padding: EdgeInsets.only(top: layout.sheetTop(1) + 26 * _u),
    child: _column([
      _title(TextAlign.start),
      SizedBox(height: 14 * _u),
      _text(TextAlign.start),
      SizedBox(height: 16 * _u),
      Text(
        stories[index].note,
        style: TextStyle(
          fontSize: 13 * _u,
          height: 1.4,
          color: const Color(0xFF6A6679),
        ),
      ),
    ], CrossAxisAlignment.start),
  );
}
