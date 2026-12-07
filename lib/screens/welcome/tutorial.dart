import 'package:flutter/material.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';
import 'package:sorty/widgets/tutorial_preview.dart';

/// How Sorty works, in four steps: scan, plan the drop-off, swap, earn points.
/// Shown once the first time someone opens the app, and again from the "?"
/// in the corner of Home.
class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key, required this.onDone, this.firstTime = true});

  /// Called with true when the last button ("Start sorting") was tapped.
  final ValueChanged<bool> onDone;

  /// From Home the last button just closes it.
  final bool firstTime;

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class TutorialStep {
  const TutorialStep(this.icon, this.color, this.title, this.body, this.points);
  final IconData icon;
  final Color color;
  final String title;
  final String body;
  final List<String> points;
}

const List<TutorialStep> tutorialSteps = [
  TutorialStep(
    Icons.photo_camera_outlined,
    Figma.lime,
    'Scan an item',
    'Snap the front and back of something you don’t wear, then add the brand and any damage.',
    [
      'Sorty suggests its next best life: resell, donate, recycle, repair or keep.',
      'You always choose. Go with the pick, or choose another.',
    ],
  ),
  TutorialStep(
    Icons.route_outlined,
    Figma.sky,
    'Plan the drop-off',
    'Accept a suggestion and choose where to take it. It waits in your clear-out bag until you go.',
    [
      'Pick a day and add it to your calendar.',
      'Everything in your bag becomes one trip, with directions.',
    ],
  ),
  TutorialStep(
    Icons.swap_horiz_rounded,
    Figma.mint,
    'Get clothes by swapping',
    'Find new-to-you pieces in Community → Swaps, or tap Find a swap on Home. Post your own there too.',
    [
      'Tap Request swap and offer one of your items back if you like. The owner says yes or no thanks.',
      'Hand over at a partner hub with a code, so no one shares an address.',
    ],
  ),
  TutorialStep(
    Icons.emoji_events_outlined,
    Figma.limeSoft,
    'Earn points, see your impact',
    'Check in with the QR code where you drop it off to earn points.',
    [
      'See what it all adds up to in Settings > Your impact.',
      'Set a weekly goal and collect badges as you go.',
    ],
  ),
];

class _TutorialScreenState extends State<TutorialScreen> {
  final _pages = PageController();
  int _page = 0;
  bool _done = false;

  bool get _last => _page == tutorialSteps.length - 1;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _finish(bool startSorting) {
    if (_done) return;
    _done = true;
    widget.onDone(startSorting);
  }

  void _go(int page) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(page, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Figma.page,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(children: [
            Row(children: [
              Expanded(
                child: Text('How Sorty works', style: Figma.heading(18, color: Figma.forest, weight: FontWeight.w700)),
              ),
              TextButton(
                onPressed: () => _finish(false),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                child: Text(widget.firstTime ? 'Skip' : 'Close', style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700)),
              ),
            ]),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: tutorialSteps.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => _stepPage(i),
              ),
            ),
            const SizedBox(height: 12),
            _dots(),
            const SizedBox(height: 16),
            Row(children: [
              if (_page > 0) ...[
                SizedBox(
                  height: 56,
                  child: OutlinedButton(
                    onPressed: () => _go(_page - 1),
                    style: OutlinedButton.styleFrom(shape: Figma.pill, side: Figma.fieldSide, minimumSize: const Size(96, 56)),
                    child: Text('Back', style: Figma.body(17, color: Figma.ink, weight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: FilledButton(
                    onPressed: () => _last ? _finish(widget.firstTime) : _go(_page + 1),
                    style: primaryButton(),
                    child: Text(
                      !_last ? 'Next' : widget.firstTime ? 'Start sorting' : 'Got it',
                      style: Figma.body(18, color: Colors.white, weight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _stepPage(int i) {
    final step = tutorialSteps[i];
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
            // A picture of where this is in the app, with the spot to tap circled.
            Container(
              width: double.infinity,
              height: (box.maxHeight * 0.5).clamp(220.0, 340.0),
              clipBehavior: Clip.antiAlias,
              decoration: Figma.surface(step.color, radius: 28),
              child: Stack(children: [
                const CornerBlob(size: 110),
                Positioned(
                  left: 14,
                  top: 12,
                  child: ExcludeSemantics(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999)),
                      child: Text('Step ${i + 1} of ${tutorialSteps.length}', style: Figma.body(13, color: Figma.forest, weight: FontWeight.w800)),
                    ),
                  ),
                ),
                Positioned.fill(
                  top: 46,
                  bottom: 12,
                  child: Center(child: TutorialPreview(i)),
                ),
              ]),
            ),
            const SizedBox(height: 8),
            Row(children: [
              const Icon(Icons.touch_app_rounded, size: 18, color: Figma.coralText),
              const SizedBox(width: 6),
              Expanded(child: Text(TutorialPreview.captions[i], style: Figma.body(14, color: Figma.ink, weight: FontWeight.w700))),
            ]),
            const SizedBox(height: 18),
            Semantics(
              header: true,
              label: 'Step ${i + 1} of ${tutorialSteps.length}. ${step.title}',
              excludeSemantics: true,
              child: Text(step.title, style: Figma.heading(30, weight: FontWeight.w700)),
            ),
            const SizedBox(height: 10),
            Text(step.body, style: Figma.body(17, color: Figma.inkSoft)),
            const SizedBox(height: 14),
            for (final p in step.points)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.check_circle, size: 20, color: Figma.forest)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(p, style: Figma.body(15, color: Figma.ink))),
                ]),
              ),
          ]),
        ),
      ),
    );
  }

  Widget _dots() => ExcludeSemantics(
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < tutorialSteps.length; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == _page ? 26 : 10,
              height: 10,
              decoration: BoxDecoration(
                color: i == _page ? Figma.forest : Figma.edge,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
        ]),
      );
}
