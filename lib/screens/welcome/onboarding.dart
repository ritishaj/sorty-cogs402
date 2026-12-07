import 'package:flutter/material.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';

/// What onboarding ended with.
class OnboardingResult {
  const OnboardingResult({this.frequency, this.startSorting = false});

  /// The step 3 answer, or null if they skipped.
  final String? frequency;

  /// "Start sorting" was tapped, so open the Sort tab.
  final bool startSorting;
}

/// Three short steps shown once, right after sign-up (wireframes 13–15).
///
/// Why it looks like this (interview codes): a 3-step intro to get familiar
/// with the app (P7); "Sorty is for…" framing so people see themselves (P5);
/// branding from the start (P6); slow decluttering, not one big day (P5);
/// choosing nudges straight away so they feel personal, changeable later
/// (P5, P6, P7, P8).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  final ValueChanged<OnboardingResult> onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _Step {
  const _Step(this.icon, this.color, this.title, this.body);
  final IconData icon;
  final Color color;
  final String title;
  final String body;
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _steps = [
    _Step(Icons.checkroom_outlined, Figma.lime, 'Clear out what you don’t wear. Swap in what you will.',
        'Sorty helps you pass clothes on slowly, not in one big day, and find new-to-you pieces from other people on Sorty.'),
    _Step(Icons.route_outlined, Figma.sky, 'Get a plan you can actually follow.',
        'Your stops, a day to go and a calendar reminder, all in one place.'),
    _Step(Icons.notifications_active_outlined, Figma.limeSoft, 'Make it yours.',
        'Pick how often Sorty nudges you to clear out. You can change this anytime in Settings.'),
  ];

  final _pages = PageController();
  int _page = 0;
  String _frequency = NudgeFrequency.seasonal;
  bool _done = false;

  bool get _last => _page == _steps.length - 1;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _finish(OnboardingResult result) {
    if (_done) return;
    _done = true;
    widget.onDone(result);
  }

  void _next() {
    if (_last) {
      _finish(OnboardingResult(frequency: _frequency, startSorting: true));
      return;
    }
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _pages.jumpToPage(_page + 1);
    } else {
      _pages.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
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
            // Branding from the start, and a way out on every step.
            Row(children: [
              Expanded(
                child: Text.rich(TextSpan(children: [
                  TextSpan(text: 'Sorty ', style: Figma.heading(18, color: Figma.forest, weight: FontWeight.w700)),
                  TextSpan(text: 'by DreamStill', style: Figma.body(14, color: Figma.inkSoft, weight: FontWeight.w600)),
                ])),
              ),
              TextButton(
                onPressed: () => _finish(const OnboardingResult()),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                child: Text('Skip', style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700)),
              ),
            ]),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: _steps.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => _stepPage(i),
              ),
            ),
            const SizedBox(height: 12),
            _dots(),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton(
                onPressed: _next,
                style: primaryButton(),
                child: Text(_last ? 'Start sorting' : 'Next', style: Figma.body(18, color: Colors.white, weight: FontWeight.w800)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _stepPage(int i) {
    final step = _steps[i];
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
            // Stand-in for the wireframe's illustration.
            ExcludeSemantics(
              child: Container(
                width: double.infinity,
                height: (box.maxHeight * 0.42).clamp(150.0, 260.0),
                clipBehavior: Clip.antiAlias,
                decoration: Figma.surface(step.color, radius: 28),
                child: Stack(children: [
                  const CornerBlob(size: 110),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Icon(step.icon, size: 52, color: Figma.forest),
                    ),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 28),
            Semantics(
              header: true,
              label: 'Step ${i + 1} of ${_steps.length}. ${step.title}',
              excludeSemantics: true,
              child: Text(step.title, style: Figma.heading(30, weight: FontWeight.w700)),
            ),
            const SizedBox(height: 10),
            Text(step.body, style: Figma.body(17, color: Figma.inkSoft)),
            if (i == _steps.length - 1) ...[
              const SizedBox(height: 18),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final f in NudgeFrequency.all)
                  ChoiceChip(
                    label: Text(NudgeFrequency.label(f)),
                    selected: _frequency == f,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _frequency = f),
                    labelStyle: Figma.body(15, color: Figma.ink, weight: FontWeight.w700),
                    selectedColor: Figma.lime,
                    backgroundColor: Colors.white,
                    side: Figma.chipSide(_frequency == f),
                  ),
              ]),
              const SizedBox(height: 8),
              Text(NudgeFrequency.describe(_frequency), style: Figma.body(14, color: Figma.inkSoft)),
            ],
          ]),
        ),
      ),
    );
  }

  Widget _dots() => ExcludeSemantics(
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < _steps.length; i++)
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
