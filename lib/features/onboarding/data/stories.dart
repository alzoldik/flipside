import 'dart:ui';

/// What one page of the onboarding says, and its colours.
class Story {
  const Story({
    required this.title,
    required this.text,
    required this.note,
    required this.background,
    required this.tray,
    required this.floor,
  });

  final String title;
  final String text;

  /// The small print, or on the first page the hint to swipe.
  final String note;
  final Color background;

  /// The edge of the phone that everything stands on, and its inside.
  final Color tray;
  final Color floor;
}

const ink = Color(0xFF17122B);

/// Behind the phone while the first page turns over.
const night = Color(0xFF2A1A5E);

const stories = [
  Story(
    title: 'Welcome to Flipside',
    text: 'Your money has another side. Save it, grow it and keep it safe.',
    note: 'Swipe to flip',
    background: Color(0xFFDCD6FF),
    tray: Color(0xFF6B4DF6),
    floor: Color(0xFF3A2592),
  ),
  Story(
    title: 'Watch small sums grow',
    text:
        'Pick a goal, choose a pace, and see every bit you put aside '
        'climb a little higher.',
    note: 'Investments can go down as well as up.',
    background: Color(0xFFFF9466),
    tray: Color(0xFFB72C55),
    floor: Color(0xFF64163A),
  ),
  Story(
    title: 'Start with spare change',
    text:
        'Every time you pay, we round up and drop the coins into your jar. '
        'No minimum, no fuss.',
    note: 'Pause or change your round-ups at any time.',
    background: Color(0xFF7FE3C4),
    tray: Color(0xFF11806F),
    floor: Color(0xFF0B4D4B),
  ),
  Story(
    title: 'Locked up tight',
    text:
        'Face unlock, an alert for every payment, and one button that '
        'freezes it all.',
    note: 'Flipside is a design concept, not a bank.',
    background: Color(0xFFF7A9D4),
    tray: Color(0xFF4636D9),
    floor: Color(0xFF241A86),
  ),
];
