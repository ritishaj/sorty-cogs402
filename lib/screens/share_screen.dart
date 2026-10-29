import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sorty/services/share_helper.dart';
import 'package:sorty/theme/figma.dart';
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Figma.ink),
      ),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Figma.lavender,
                borderRadius: BorderRadius.circular(24),
                image: photo != null ? DecorationImage(image: localPhoto(photo!), fit: BoxFit.cover) : null,
              ),
              child: photo == null ? Image.asset('assets/img/person.png', fit: BoxFit.contain) : null,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Builder(
              builder: (btnContext) => Material(
                color: Figma.pink,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _share(btnContext),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(children: [
                      const Icon(Icons.camera_alt_outlined, size: 34, color: Figma.ink),
                      const SizedBox(width: 6),
                      const Icon(Icons.facebook, size: 34, color: Figma.ink),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text('share on your socials', style: Figma.body(17, color: Figma.ink)),
                          Text('tag @dreamstill', style: Figma.body(17, color: Figma.ink)),
                        ]),
                      ),
                    ]),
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
