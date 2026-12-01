import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sorty/services/share_helper.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';
import 'package:sorty/widgets/local_photo.dart';

/// Socials (Figma: "share on your socials, tag @dreamstill").
class ShareScreen extends StatelessWidget {
  const ShareScreen({super.key, this.photo, this.decision, this.itemType});
  final XFile? photo;
  final String? decision;
  final String? itemType;

  String get _caption {
    final item = (itemType ?? 'piece of clothing').toLowerCase();
    final verb = switch (decision) {
      'Resell' => 'giving my $item a second life by reselling it',
      'Donate' => 'donating my $item so someone else can wear it',
      'Recycle' => 'recycling my $item instead of binning it',
      'Repair' => 'repairing my $item instead of replacing it',
      _ => 'sorting my $item',
    };
    return 'I’m $verb with Sorty ♻️ @dreamstill #sorty #circularfashion';
  }

  Future<void> _share(BuildContext context) =>
      shareOrCopy(context, text: _caption, files: photo != null ? [photo!] : null);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Figma.page,
      appBar: pageAppBar(),
      body: SafeArea(
        child: Column(children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: PageHeader('Share it', subtitle: 'Show friends what you gave a second life', icon: Icons.ios_share_rounded),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Figma.lilac,
                boxShadow: softShadow,
                borderRadius: BorderRadius.circular(24),
                image: photo != null ? DecorationImage(image: localPhoto(photo!), fit: BoxFit.cover) : null,
              ),
              child: photo == null ? Image.asset('assets/img/person.png', fit: BoxFit.contain) : null,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Builder(
              // `main`'s purple banner, as one big share button.
              builder: (btnContext) => Material(
                color: Colors.transparent,
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: Figma.heroGradient,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Figma.lavenderDark.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))],
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _share(btnContext),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.ios_share_rounded, size: 28, color: Colors.white),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Share on your socials', style: Figma.body(18, color: Colors.white, weight: FontWeight.w700)),
                            Text('Tag @dreamstill', style: Figma.body(15, color: Colors.white)),
                          ]),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: Colors.white),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
