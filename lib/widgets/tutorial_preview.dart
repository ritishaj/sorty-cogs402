import 'package:flutter/material.dart';
import 'package:sorty/theme/figma.dart';

/// A small drawing of the screen each tutorial step talks about, with the
/// tab and the button to tap circled, so people know where to find it.
/// Drawn rather than a screenshot, so it follows the app's look and wording.
class TutorialPreview extends StatelessWidget {
  const TutorialPreview(this.step, {super.key});

  /// 0 scan, 1 plan the drop-off, 2 swap, 3 points and impact.
  final int step;

  static const _tabs = [
    (Icons.home_rounded, 'Home'),
    (Icons.people_rounded, 'Community'),
    (Icons.photo_camera_rounded, 'Sort'),
    (Icons.checkroom, 'Closet'),
    (Icons.person_rounded, 'Profile'),
  ];

  /// Which tab each step lives under.
  static const _tabFor = [2, 3, 1, 0];

  /// What the caption under the phone says.
  static const captions = [
    'Sort tab → add front and back photos → Scan now',
    'Closet tab → Your clear-out bag → Plan your drop-off',
    'Community tab → Swaps → Request swap',
    'Home → tap your points',
  ];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Where to find it: ${captions[step]}',
      excludeSemantics: true,
      child: FittedBox(
        child: SizedBox(
          width: 220,
          height: 330,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Figma.page,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Figma.ink, width: 5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(21),
              child: Column(children: [
                // Clipped, never overflowing, whatever the text size.
                Expanded(
                  child: ClipRect(
                    child: OverflowBox(
                      alignment: Alignment.topCenter,
                      maxHeight: double.infinity,
                      child: SizedBox(
                        width: 210,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 14, 12, 6),
                          child: switch (step) {
                            0 => _scan(),
                            1 => _plan(),
                            2 => _swap(),
                            _ => _points(),
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                _navBar(_tabFor[step]),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navBar(int selected) => Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          for (var i = 0; i < _tabs.length; i++)
            Expanded(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                _maybeCircled(
                  i == selected,
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: i == selected ? Figma.lime : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Icon(_tabs[i].$1, size: 16, color: i == selected ? Figma.forest : Figma.edge),
                  ),
                ),
                const SizedBox(height: 2),
                Text(_tabs[i].$2,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: TextStyle(fontSize: 7, color: i == selected ? Figma.forest : Figma.edge, fontWeight: i == selected ? FontWeight.w800 : FontWeight.w500)),
              ]),
            ),
        ]),
      );

  // ── The four screens ──────────────────────────────────────────────────

  Widget _scan() => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        _title('Sort your clothes'),
        _line('Step 1 of 2 · Photos of both sides'),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _photoBox('Front')),
          const SizedBox(width: 8),
          Expanded(child: _photoBox('Back')),
        ]),
        const SizedBox(height: 10),
        _field('Brand'),
        const SizedBox(height: 6),
        _field('Is there any damage?'),
        const SizedBox(height: 14),
        _tapHere(_button('Scan now')),
      ]);

  Widget _plan() => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        _title('Your clear-out bag'),
        _line('3 items · 2 stops · one trip'),
        const SizedBox(height: 10),
        _stop(1, 'Donate · Kits Thrift', Figma.decision('Donate')),
        const SizedBox(height: 6),
        _stop(2, 'Recycle · Textile bin', Figma.decision('Recycle')),
        const SizedBox(height: 10),
        _tapHere(radius: 14, _card(Figma.limeSoft, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _bold('Plan your drop-off'),
          _line('Pick a day · get directions'),
        ]))),
      ]);

  Widget _swap() => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        _title('Community'),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999), border: Border.all(color: Figma.outline)),
          child: Row(children: [
            Expanded(child: Center(child: _line('Feed'))),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 3),
                decoration: BoxDecoration(color: Figma.lime, borderRadius: BorderRadius.circular(999)),
                child: Center(child: _bold('Swaps')),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 10),
        _card(Colors.white, Row(children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: Figma.pinkSoft, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.checkroom, color: Figma.pinkText, size: 24),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _bold('Denim jacket'),
              _line('Maya · Size M'),
              const SizedBox(height: 6),
              _tapHere(_button('Request swap', small: true)),
            ]),
          ),
        ])),
        const SizedBox(height: 8),
        _card(Colors.white, Row(children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: Figma.sky, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.checkroom, color: Figma.skyText, size: 24),
          ),
          const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_bold('Wool sweater'), _line('Jordan · Size L')])),
        ])),
      ]);

  Widget _points() => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.eco_outlined, size: 16, color: Figma.forest),
          const SizedBox(width: 4),
          const Expanded(child: Text('Sorty', style: TextStyle(fontSize: 16, color: Figma.forest, fontWeight: FontWeight.w800))),
          _tapHere(Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(color: Figma.lime, borderRadius: BorderRadius.circular(999)),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.stars_rounded, size: 12, color: Figma.forest),
              SizedBox(width: 2),
              Text('150', style: TextStyle(fontSize: 10, color: Figma.forest, fontWeight: FontWeight.w800)),
            ]),
          )),
          const SizedBox(width: 6),
          const Icon(Icons.help_outline_rounded, size: 14, color: Figma.forest),
        ]),
        const SizedBox(height: 8),
        _title('Welcome back!'),
        const SizedBox(height: 8),
        _card(Figma.forest, const Text('Clear out, swap in', style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w800))),
        const SizedBox(height: 8),
        _card(Figma.mint, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _bold('Like 3 jeans kept out of landfill'),
          _line('3 pieces reused · 150 points'),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: const LinearProgressIndicator(value: 0.6, minHeight: 5, backgroundColor: Colors.white, valueColor: AlwaysStoppedAnimation(Figma.forest)),
          ),
        ])),
        const SizedBox(height: 14),
        _line('Full impact: Settings › Your impact'),
      ]);

  // ── Pieces ───────────────────────────────────────────────────────────

  Widget _title(String t) => Text(t, style: const TextStyle(fontSize: 15, color: Figma.ink, fontWeight: FontWeight.w800));
  Widget _bold(String t) => Text(t, style: const TextStyle(fontSize: 9.5, color: Figma.ink, fontWeight: FontWeight.w800));
  Widget _line(String t) => Text(t, style: const TextStyle(fontSize: 8.5, color: Figma.inkSoft));

  Widget _card(Color color, Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12), border: Border.all(color: Figma.outline)),
        child: child,
      );

  Widget _field(String hint) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(color: Figma.field, borderRadius: BorderRadius.circular(8)),
        child: _line(hint),
      );

  Widget _photoBox(String label) => Container(
        height: 62,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Figma.outline)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.add_a_photo_outlined, size: 18, color: Figma.forest),
          const SizedBox(height: 2),
          _line(label),
        ]),
      );

  Widget _stop(int n, String what, Color color) => _card(Colors.white, Row(children: [
        CircleAvatar(radius: 8, backgroundColor: Figma.forest, child: Text('$n', style: const TextStyle(fontSize: 8, color: Colors.white, fontWeight: FontWeight.w800))),
        const SizedBox(width: 6),
        Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Expanded(child: _bold(what)),
      ]));

  Widget _button(String label, {bool small = false}) => Container(
        width: small ? null : double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: small ? 4 : 7),
        decoration: BoxDecoration(color: Figma.forest, borderRadius: BorderRadius.circular(999)),
        child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: small ? 8.5 : 10, color: Colors.white, fontWeight: FontWeight.w800)),
      );

  /// A coral ring round the thing to tap.
  Widget _tapHere(Widget child, {double radius = 999}) => _maybeCircled(true, child, radius: radius);

  Widget _maybeCircled(bool on, Widget child, {double radius = 999}) => !on
      ? child
      : Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Figma.coral, width: 2),
          ),
          child: child,
        );
}
