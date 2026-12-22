import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'package:flipside/features/auth/data/auth_service.dart';
import 'package:flipside/features/auth/presentation/auth_sheet.dart';
import 'package:flipside/features/onboarding/data/stories.dart';
import 'package:flipside/features/onboarding/logic/stage_layout.dart';
import 'package:flipside/features/onboarding/presentation/painters/stage_painter.dart';
import 'package:flipside/features/onboarding/presentation/widgets/bottom_bar.dart';
import 'package:flipside/features/onboarding/presentation/widgets/story_page.dart';

/// Four pages on both sides of one phone. The position of the swipe drives the
/// flip, so it follows the finger.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.authService});

  final AuthService authService;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final _controller = PageController();
  final _page = ValueNotifier(0.0);
  final _time = ValueNotifier(0.0);
  late final Ticker _ticker = createTicker(
    (elapsed) => _time.value = elapsed.inMicroseconds / 1e6,
  );
  late final _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  bool _still = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_follow);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _ticker.stop();
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _spin.dispose();
    _controller.dispose();
    _page.dispose();
    _time.dispose();
    super.dispose();
  }

  void _follow() {
    final page = _controller.page ?? 0;
    // Without animations, only whole pages are shown.
    final next = (_still ? page.roundToDouble() : page).clamp(
      0.0,
      stories.length - 1.0,
    );
    if (next.round() != _page.value.round()) HapticFeedback.selectionClick();
    _page.value = next;
  }

  void _goTo(int index) {
    if (_still) return _controller.jumpToPage(index);
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeInOutCubic,
    );
  }

  Future<void> _openAuth({required bool signUp}) async {
    final done = await showAuthSheet(
      context,
      service: widget.authService,
      signUp: signUp,
    );
    // A happy turn for whoever got in.
    if (done && mounted && !_still) _spin.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: AnnotatedRegion(
        value: SystemUiOverlayStyle.dark,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final layout = StageLayout(constraints.biggest, (
              top: padding.top,
              bottom: padding.bottom,
            ), textScale: MediaQuery.textScalerOf(context).scale(16) / 16);
            return Stack(
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: StagePainter(
                        page: _page,
                        time: _time,
                        spin: _spin,
                        layout: layout,
                      ),
                    ),
                  ),
                ),
                PageView.builder(
                  controller: _controller,
                  physics: const _FlipPhysics(),
                  itemCount: stories.length,
                  itemBuilder: (context, index) =>
                      StoryPage(index: index, page: _page, layout: layout),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: BottomBar(
                    page: _page,
                    layout: layout,
                    onPage: _goTo,
                    onLogIn: () => _openAuth(signUp: false),
                    onSignUp: () => _openAuth(signUp: true),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Settles more slowly than usual, so the flip can be seen.
class _FlipPhysics extends PageScrollPhysics {
  const _FlipPhysics({super.parent});

  @override
  _FlipPhysics applyTo(ScrollPhysics? ancestor) =>
      _FlipPhysics(parent: buildParent(ancestor));

  @override
  SpringDescription get spring =>
      SpringDescription.withDampingRatio(mass: 1, stiffness: 42, ratio: 1.02);
}
