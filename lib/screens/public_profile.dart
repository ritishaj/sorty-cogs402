import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/screens/my_sorts.dart';
import 'package:sorty/services/decision_service.dart';
import 'package:sorty/services/profile_service.dart';
import 'package:sorty/services/sort_service.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';
import 'package:sorty/widgets/tap_card.dart';

/// A round photo, or the first letter of the name.
class PersonAvatar extends StatelessWidget {
  const PersonAvatar({super.key, this.profile, this.size = 36});
  final PublicProfile? profile;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = profile;
    final fallback = Container(
      color: Figma.lilac,
      alignment: Alignment.center,
      child: p == null
          ? Icon(Icons.person_outline_rounded, size: size * 0.55, color: Figma.lavenderDark)
          : Text(p.name.characters.first.toUpperCase(), style: Figma.heading(size * 0.45, color: Figma.lavenderDark, weight: FontWeight.w700)),
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: ClipOval(
          child: p?.photoUrl == null
              ? fallback
              : CachedNetworkImage(imageUrl: p!.photoUrl!, fit: BoxFit.cover, placeholder: (_, __) => fallback, errorWidget: (_, __, ___) => fallback),
        ),
      ),
    );
  }
}

/// Someone's public profile and everything they have up for grabs.
class PublicProfileScreen extends StatefulWidget {
  const PublicProfileScreen({super.key, required this.uid, this.listings, this.profiles = const ProfileService(), this.onMessage});
  final String uid;

  /// Up for grabs items; only this person's are shown. Tests pass their own.
  final Stream<List<SortRecord>>? listings;
  final ProfileService profiles;

  /// Starts a chat with them, if offered.
  final VoidCallback? onMessage;

  @override
  State<PublicProfileScreen> createState() => _PublicProfileScreenState();
}

class _PublicProfileScreenState extends State<PublicProfileScreen> {
  late final Future<PublicProfile?> _profile = widget.profiles.get(widget.uid);
  late final Stream<List<SortRecord>> _listings = widget.listings ?? SortService.listedSortRecords();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Figma.page,
      appBar: pageAppBar(),
      body: FutureBuilder<PublicProfile?>(
        future: _profile,
        builder: (context, profileSnap) {
          if (profileSnap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator(color: Figma.lavenderDark));
          }
          final p = profileSnap.data;
          final name = p?.name ?? PublicProfile.anonymous;
          return StreamBuilder<List<SortRecord>>(
            stream: _listings,
            builder: (context, snap) {
              final theirs = (snap.data ?? const <SortRecord>[]).where((r) => r.userId == widget.uid && !r.deleted).toList();
              final open = theirs.where((r) => r.onBoard).toList();
              final handedOver = theirs.where((r) => r.isCompleted).length;
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(gradient: Figma.heroGradient, borderRadius: BorderRadius.circular(24)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        PersonAvatar(profile: p, size: 64),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Semantics(
                              header: true,
                              child: Text(name, style: Figma.heading(26, color: Colors.white, weight: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis),
                            ),
                            if (p?.profileType != null) Text(p!.profileType!, style: Figma.body(14, color: Colors.white, weight: FontWeight.w500)),
                            if (p?.since != null) Text('On Sorty since ${_monthYear(p!.since!)}', style: Figma.body(13, color: Colors.white)),
                          ]),
                        ),
                      ]),
                      if (p?.about != null) ...[
                        const SizedBox(height: 12),
                        Text(p!.about!, style: Figma.body(15, color: Colors.white)),
                      ],
                      if (p == null) ...[
                        const SizedBox(height: 12),
                        Text('This person hasn’t made a public profile.', style: Figma.body(14, color: Colors.white)),
                      ],
                      const SizedBox(height: 14),
                      Row(children: [
                        _stat('${open.length}', 'Up for grabs'),
                        const SizedBox(width: 10),
                        _stat('$handedOver', 'Handed over'),
                      ]),
                      if (widget.onMessage != null) ...[
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: widget.onMessage,
                            style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Figma.lavenderDark, padding: const EdgeInsets.symmetric(vertical: 12)),
                            icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                            label: Text('Message', style: Figma.body(15, color: Figma.lavenderDark, weight: FontWeight.w700)),
                          ),
                        ),
                      ],
                    ]),
                  ),
                  SectionHeading(open.isEmpty ? 'Up for grabs' : 'Up for grabs from ${PublicProfile.firstName(name)}'),
                  if (open.isEmpty) Text('Nothing up for grabs right now.', style: Figma.body(15)),
                  for (final r in open) _itemRow(r),
                ],
              );
            },
          );
        },
      ),
    );
  }

  static const _months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  static String _monthYear(DateTime d) => '${_months[d.month - 1]} ${d.year}';

  Widget _stat(String value, String label) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
          child: Column(children: [
            Text(value, style: Figma.heading(20, color: Colors.white, weight: FontWeight.w700)),
            Text(label, style: Figma.body(13, color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
          ]),
        ),
      );

  Widget _itemRow(SortRecord r) {
    final tags = [
      if (r.size != null) 'Size ${r.size}',
      if (r.colour != null) r.colour!,
      DecisionService.conditionLabel(r.conditionScore),
    ];
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: softCardDecoration(radius: 16),
      child: Row(children: [
        SizedBox(width: 64, height: 64, child: GarmentPhoto(url: r.frontUrl, radius: 12)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.itemType ?? 'Item', style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(tags.join(' · '), style: Figma.body(13), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(r.isClaimed ? 'Claimed' : 'Posted ${SortRecord.ago(r.createdAt)}', style: Figma.body(12, color: Figma.muted)),
          ]),
        ),
      ]),
    );
  }
}

/// Make or change your public profile. Returns the profile to publish.
class PublicProfileSheet extends StatefulWidget {
  const PublicProfileSheet({super.key, required this.initial});
  final PublicProfile initial;
  @override
  State<PublicProfileSheet> createState() => _PublicProfileSheetState();
}

class _PublicProfileSheetState extends State<PublicProfileSheet> {
  late final _name = TextEditingController(text: widget.initial.name);
  late final _about = TextEditingController(text: widget.initial.about);

  @override
  void dispose() {
    _name.dispose();
    _about.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = _name.text.trim();
    final i = widget.initial;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('Your public profile', style: Figma.heading(24)),
            const SizedBox(height: 4),
            Text(
              'People who see your Up for grabs items can see this name, your photo and profile type, and your other items. '
              'Never your email or location.',
              style: Figma.body(14),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              maxLength: PublicProfile.maxName,
              onChanged: (_) => setState(() {}),
              decoration: softInput('Name people see, e.g. your first name'),
            ),
            TextField(
              controller: _about,
              maxLength: PublicProfile.maxAbout,
              maxLines: 3,
              minLines: 2,
              decoration: softInput('A line about you (optional)'),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: name.isEmpty
                  ? null
                  : () => Navigator.pop(
                        context,
                        PublicProfile(uid: i.uid, name: name, photoUrl: i.photoUrl, profileType: i.profileType, about: _about.text.trim(), since: i.since),
                      ),
              style: primaryButton(),
              child: Text('Save and show', style: Figma.body(16, color: Colors.white, weight: FontWeight.w700)),
            ),
          ]),
        ),
      ),
    );
  }
}
