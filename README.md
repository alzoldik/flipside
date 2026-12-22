<h1 align="center">Flipside</h1>

<p align="center">
  The onboarding of a money app, on a phone that flips over.<br>
  Built with Flutter, and drawn entirely in code.
</p>

<p align="center">
  <img src="docs/demo.gif" width="300" alt="A city fills the screen. A swipe tilts the screen back and turns it over into a tray with growing piles of coins. More swipes turn it to a coin machine and to a safe, and then back to the city">
</p>

The first page fills the screen. Swipe, and the screen turns out to be the front
of a phone. It tilts back, turns over, and becomes a tray with a small world on
it. Every swipe turns it again, and something new grows on the other side.

- The flip follows the finger, in both directions.
- Everything in 3D is drawn in Dart with a `CustomPainter`. There are no
  pictures, 3D files or animation packages.
- **Log in** and **Sign up** open a sheet that checks an email, loads, fails and
  succeeds.
- Works on small phones, tablets and with reduced motion.

## Run it

```
flutter pub get
flutter run
```

Nothing is sent anywhere: `DemoAuthService` stands in for a server. Use
`offline@example.com` to see a failed connection.

## How it works

| Part | What it does |
| --- | --- |
| `core/solid` | Boxes, cylinders and other solids, and the painter that turns, sorts, shades and outlines them |
| `features/onboarding/logic/flip.dart` | Turns one number, the position of the swipe, into every angle, size and color |
| `features/onboarding/logic/stage_layout.dart` | Sizes and places for each screen |
| `features/onboarding/presentation/worlds` | What stands on each side of the phone |
| `features/onboarding/data/stories.dart` | Texts and colors |
| `features/auth` | The sheet, the email rule and the demo service |

To add a page, add a `Story` and a world.

## Tests

```
flutter analyze
flutter test
```

## Good to know

- To run on your own iPhone, choose your team under Signing & Capabilities in
  Xcode.
- It was tried in the iOS simulator, and not yet on a real phone or on Android.

## Credits

The idea of a screen that flips into a tray comes from the onboarding of a real
finance app. The name, texts, drawings, colors and code here are new. Flipside
is a design concept, not a bank.

The font is [Hanken Grotesk](https://github.com/marcologous/hanken-grotesk),
under the [Open Font License](assets/fonts/OFL.txt).
