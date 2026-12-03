import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sorty/data/clear_out.dart';
import 'package:sorty/services/community_posts.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';

/// Community → Tips and Events, styled after `main`'s Community page but
/// stored in Firebase. Posts are reviewed before everyone sees them.

const _months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];

Widget _pendingChip() => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: Figma.card(Figma.cream, radius: 10),
      child: Text('Waiting for review', style: Figma.body(12, color: Figma.orangeText, weight: FontWeight.w600)),
    );

Future<bool> _confirmDelete(BuildContext context, String what) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('Delete your $what?', style: Figma.heading(22)),
      content: Text('It will be removed for everyone.', style: Figma.body(15, color: Figma.ink)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Keep it', style: Figma.body(15, color: Figma.ink))),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: FilledButton.styleFrom(backgroundColor: Figma.ink),
          child: Text('Delete', style: Figma.body(15, color: Colors.white, weight: FontWeight.w600)),
        ),
      ],
    ),
  );
  return yes == true;
}

Widget _sheetFrame(BuildContext context, List<Widget> children) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(
              child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Figma.outline, borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 14),
            ...children,
          ]),
        ),
      ),
    );

InputDecoration _input(String hint) => InputDecoration(
      hintText: hint,
      hintStyle: Figma.body(15, color: Figma.muted),
      filled: true,
      fillColor: const Color(0xFFF6F3F7),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );

// ---------------------------------------------------------------------------
// Tips
// ---------------------------------------------------------------------------

class TipsSection extends StatelessWidget {
  const TipsSection({super.key, required this.stream, required this.uid, required this.posts});
  final Stream<List<Tip>> stream;
  final String uid;
  final CommunityPosts posts;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Tip>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Padding(padding: const EdgeInsets.only(top: 24), child: Text('Couldn’t load tips. Check your connection.', style: Figma.body(15), textAlign: TextAlign.center));
        }
        if (!snapshot.hasData) {
          return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator(color: Figma.lavenderDark)));
        }
        final tips = snapshot.data!;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Care, repair and sustainability tips from Sorty users. Tips are checked before everyone can see them.', style: Figma.body(14)),
          const SizedBox(height: 14),
          if (tips.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text('No tips yet. Be the first to share one!', style: Figma.body(15), textAlign: TextAlign.center),
            ),
          for (final t in tips) ...[
            Reveal(child: TipCard(tip: t, uid: uid, posts: posts, onDelete: () => _delete(context, t))),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 72), // room for the Share a tip button
        ]);
      },
    );
  }

  Future<void> _delete(BuildContext context, Tip t) async {
    if (!await _confirmDelete(context, 'tip')) return;
    final ok = await posts.deleteTip(t.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Tip deleted.' : 'Couldn’t delete. Check your connection.')));
    }
  }
}

/// Pastel card colours and matching icon colours, used in turn for events
/// and initiatives (as on `main`).
const List<(Color, Color)> communityTints = [
  (Figma.lilac, Figma.lavenderDark),
  (Figma.mint, Color(0xFF4C8059)),
  (Figma.cream, Figma.orangeText),
  (Figma.sky, Color(0xFF4376BA)),
];

/// An icon that fits what the event is about.
IconData eventIcon(String title) {
  final t = title.toLowerCase();
  if (t.contains('swap')) return Icons.swap_horiz_rounded;
  if (t.contains('repair') || t.contains('mend') || t.contains('fix')) return Icons.build_outlined;
  if (t.contains('workshop') || t.contains('class')) return Icons.design_services_outlined;
  if (t.contains('clean')) return Icons.eco_outlined;
  return Icons.event_outlined;
}

/// One tip, as on `main`: an initial in a tinted square, the author, a heart
/// with the number of likes, and the tip. Approved tips can be liked.
class TipCard extends StatefulWidget {
  const TipCard({super.key, required this.tip, required this.uid, required this.posts, this.onDelete});
  final Tip tip;
  final String uid;
  final CommunityPosts posts;
  final VoidCallback? onDelete;

  @override
  State<TipCard> createState() => _TipCardState();
}

class _TipCardState extends State<TipCard> {
  /// Shown straight away; the live data catches up.
  bool? _liked;

  @override
  void didUpdateWidget(TipCard old) {
    super.didUpdateWidget(old);
    if (old.tip.likedBy != widget.tip.likedBy) _liked = null;
  }

  Future<void> _toggle(bool liked) async {
    setState(() => _liked = !liked);
    final ok = await widget.posts.setLike(tipId: widget.tip.id, uid: widget.uid, liked: !liked);
    if (!ok && mounted) {
      setState(() => _liked = liked);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Couldn’t save your like. Check your connection.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tip = widget.tip;
    final mine = tip.userId == widget.uid;
    final storedLike = tip.likedBy.contains(widget.uid);
    final liked = _liked ?? storedLike;
    final likes = tip.likes + (liked == storedLike ? 0 : (liked ? 1 : -1));
    final tint = communityTints[tip.authorName.hashCode.abs() % communityTints.length].$2;
    final d = tip.createdAt;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      decoration: softCardDecoration(radius: 16),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: tint.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(12)),
          child: Text(tip.authorName.isEmpty ? '?' : tip.authorName[0].toUpperCase(), style: Figma.body(17, color: tint, weight: FontWeight.w700)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(mine ? '${tip.authorName} (you)' : tip.authorName, style: Figma.body(15, color: Figma.ink, weight: FontWeight.w700)),
              ),
              if (d != null) Text('${_months[d.month - 1][0]}${_months[d.month - 1].substring(1).toLowerCase()} ${d.day}', style: Figma.body(13, color: Figma.muted)),
            ]),
            if (tip.pending) ...[const SizedBox(height: 4), _pendingChip()],
            const SizedBox(height: 4),
            Text(tip.text, style: Figma.body(15, color: Figma.ink).copyWith(height: 1.35)),
            const SizedBox(height: 2),
            Row(children: [
              if (!tip.pending)
                Semantics(
                  container: true,
                  button: true,
                  toggled: liked,
                  label: liked ? 'Unlike this tip, $likes likes' : 'Like this tip, $likes likes',
                  excludeSemantics: true,
                  // Same action, so screen readers can use it (excludeSemantics drops the child's).
                  onTap: () => _toggle(liked),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _toggle(liked),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(liked ? Icons.favorite_rounded : Icons.favorite_border_rounded, size: 20, color: liked ? const Color(0xFFC2416B) : Figma.inkSoft),
                        const SizedBox(width: 4),
                        Text('$likes', style: Figma.body(14, color: Figma.inkSoft, weight: FontWeight.w600)),
                      ]),
                    ),
                  ),
                ),
              const Spacer(),
              if (mine && widget.onDelete != null)
                IconButton(
                  tooltip: 'Delete your tip',
                  onPressed: widget.onDelete,
                  icon: const Icon(Icons.delete_outline, color: Figma.orangeText),
                ),
            ]),
          ]),
        ),
      ]),
    );
  }
}

Future<void> showShareTipSheet(BuildContext context, {required CommunityPosts posts, required String uid, required String? profileName}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => _ShareTipSheet(posts: posts, uid: uid, name: authorNameFor(profileName), messenger: ScaffoldMessenger.of(context)),
  );
}

/// Owns its text field, so it's only cleaned up once the sheet has gone.
class _ShareTipSheet extends StatefulWidget {
  const _ShareTipSheet({required this.posts, required this.uid, required this.name, required this.messenger});
  final CommunityPosts posts;
  final String uid;
  final String name;
  final ScaffoldMessengerState messenger;
  @override
  State<_ShareTipSheet> createState() => _ShareTipSheetState();
}

class _ShareTipSheetState extends State<_ShareTipSheet> {
  final _controller = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _share() async {
    setState(() => _sending = true);
    final ok = await widget.posts.shareTip(uid: widget.uid, authorName: widget.name, text: _controller.text.trim());
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
      widget.messenger.showSnackBar(const SnackBar(content: Text('Thanks! Your tip will show for everyone once it’s been checked.')));
    } else {
      setState(() => _sending = false);
      widget.messenger.showSnackBar(const SnackBar(content: Text('Couldn’t share your tip. Check your connection.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final length = _controller.text.trim().length;
    final ready = length >= PostLimits.tipMin && !_sending;
    return _sheetFrame(context, [
      Text('Share a tip', style: Figma.heading(24)),
      const SizedBox(height: 4),
      Text('Clothing care, repair tricks, sustainability wins. It’s shown as “${widget.name}” once it’s been checked.', style: Figma.body(14)),
      const SizedBox(height: 14),
      TextField(
        controller: _controller,
        maxLines: 4,
        maxLength: PostLimits.tipMax,
        autofocus: true,
        onChanged: (_) => setState(() {}),
        style: Figma.body(16, color: Figma.ink),
        decoration: _input('e.g. Wash dark jeans inside out in cold water…'),
      ),
      if (length > 0 && length < PostLimits.tipMin) Text('Write at least ${PostLimits.tipMin} characters.', style: Figma.body(13, color: Figma.orangeText)),
      const SizedBox(height: 8),
      SizedBox(
        width: double.infinity,
        height: 50,
        child: FilledButton(
          onPressed: ready ? _share : null,
          style: FilledButton.styleFrom(backgroundColor: Figma.lavenderDark, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
          child: Text(_sending ? 'Sharing…' : 'Share', style: Figma.body(16, color: Colors.white, weight: FontWeight.w600)),
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Events
// ---------------------------------------------------------------------------

/// The demo DreamStill swap (also on Home), shown first and marked as a sample.
CommunityEvent sampleSwapEvent(DateTime now) {
  final e = upcomingSwapEvent(now);
  return CommunityEvent(id: e.id, userId: '', title: e.title, description: e.details, place: e.place, startsAt: e.start, status: 'approved', sample: true);
}

class EventsSection extends StatelessWidget {
  const EventsSection({super.key, required this.stream, required this.uid, required this.posts});
  final Stream<List<CommunityEvent>> stream;
  final String uid;
  final CommunityPosts posts;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CommunityEvent>>(
      stream: stream,
      builder: (context, snapshot) {
        final now = DateTime.now();
        // Past events drop off the list.
        final posted = (snapshot.data ?? const <CommunityEvent>[]).where((e) => e.startsAt.isAfter(now.subtract(const Duration(hours: 6)))).toList();
        final all = [sampleSwapEvent(now), ...posted]..sort((a, b) => a.startsAt.compareTo(b.startsAt));
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Clothing swaps, repair cafés and workshops. Events are checked before everyone can see them.', style: Figma.body(14)),
          const SizedBox(height: 14),
          for (final (i, e) in all.indexed) ...[
            Reveal(child: _EventCard(event: e, mine: e.userId == uid && !e.sample, onDelete: () => _delete(context, e), tint: communityTints[i % communityTints.length])),
            const SizedBox(height: 12),
          ],
          if (snapshot.hasError)
            Text('Couldn’t load posted events. Check your connection.', style: Figma.body(14), textAlign: TextAlign.center),
          if (!snapshot.hasData && !snapshot.hasError)
            const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator(color: Figma.lavenderDark))),
          const SizedBox(height: 72), // room for the Submit event button
        ]);
      },
    );
  }

  Future<void> _delete(BuildContext context, CommunityEvent e) async {
    if (!await _confirmDelete(context, 'event')) return;
    final ok = await posts.deleteEvent(e.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Event deleted.' : 'Couldn’t delete. Check your connection.')));
    }
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event, required this.mine, required this.onDelete, required this.tint});
  final CommunityEvent event;
  final bool mine;
  final VoidCallback onDelete;
  final (Color, Color) tint;

  void _addToCalendar() => launchUrl(
        googleCalendarUrl(
          title: event.title,
          start: event.startsAt,
          end: event.startsAt.add(const Duration(hours: 2)),
          details: event.description,
          location: event.place,
        ),
        mode: LaunchMode.externalApplication,
      );

  @override
  Widget build(BuildContext context) {
    final link = event.link != null && isWebLink(event.link!) ? event.link! : null;
    final d = event.startsAt;
    final card = Padding(
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        Container(
          width: 54,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
          child: Column(children: [
            Icon(eventIcon(event.title), size: 18, color: tint.$2),
            Text('${d.day}', style: Figma.heading(24, weight: FontWeight.w700)),
            Text(_months[d.month - 1], style: Figma.body(12, color: Figma.ink, weight: FontWeight.w700)),
          ]),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(event.title, style: Figma.body(17, color: Figma.ink, weight: FontWeight.w700)),
            Text('${shortDate(d)}, ${shortTime(d)}', style: Figma.body(14, color: Figma.ink)),
            if (event.place.isNotEmpty) Text(event.place, style: Figma.body(13), maxLines: 2, overflow: TextOverflow.ellipsis),
            if (event.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(event.description, style: Figma.body(13), maxLines: 3, overflow: TextOverflow.ellipsis),
            ],
            const SizedBox(height: 6),
            Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              if (event.sample) const TagChip('Sample event'),
              if (event.pending) _pendingChip(),
              if (link != null) Text('Tap for details', style: Figma.body(13, color: Figma.lavenderDark, weight: FontWeight.w600)),
            ]),
          ]),
        ),
        Column(children: [
          IconButton(
            tooltip: 'Add ${event.title} to your calendar',
            onPressed: _addToCalendar,
            icon: const Icon(Icons.event_available_outlined, color: Figma.ink),
          ),
          if (mine)
            IconButton(
              tooltip: 'Delete your event',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline, color: Figma.orangeText),
            ),
        ]),
      ]),
    );
    return Material(
      color: tint.$1,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        decoration: BoxDecoration(color: tint.$1, borderRadius: BorderRadius.circular(18)),
        child: link == null
            ? card
            : InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication),
                child: card,
              ),
      ),
    );
  }
}

Future<void> showSubmitEventSheet(BuildContext context, {required CommunityPosts posts, required String uid}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => _SubmitEventSheet(posts: posts, uid: uid, messenger: ScaffoldMessenger.of(context)),
  );
}

/// Owns its text fields, so they're only cleaned up once the sheet has gone.
class _SubmitEventSheet extends StatefulWidget {
  const _SubmitEventSheet({required this.posts, required this.uid, required this.messenger});
  final CommunityPosts posts;
  final String uid;
  final ScaffoldMessengerState messenger;
  @override
  State<_SubmitEventSheet> createState() => _SubmitEventSheetState();
}

class _SubmitEventSheetState extends State<_SubmitEventSheet> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _place = TextEditingController();
  final _link = TextEditingController();
  DateTime? _startsAt;
  String? _error;
  bool _sending = false;

  @override
  void dispose() {
    for (final c in [_title, _description, _place, _link]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickWhen() async {
    final now = DateTime.now();
    final date = await showDatePicker(context: context, firstDate: now, lastDate: now.add(const Duration(days: 365)), initialDate: now);
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 11, minute: 0));
    if (time == null || !mounted) return;
    setState(() => _startsAt = DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  Future<void> _submit() async {
    final link = _link.text.trim();
    final problem = _title.text.trim().isEmpty || _description.text.trim().isEmpty || _place.text.trim().isEmpty || _startsAt == null
        ? 'Add a title, description, place, and date and time.'
        : link.isNotEmpty && !isWebLink(link)
            ? 'The link should start with https://'
            : null;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _error = null;
      _sending = true;
    });
    final ok = await widget.posts.submitEvent(
      uid: widget.uid,
      title: _title.text.trim(),
      description: _description.text.trim(),
      place: _place.text.trim(),
      startsAt: _startsAt!,
      link: link.isEmpty ? null : link,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
      widget.messenger.showSnackBar(const SnackBar(content: Text('Thanks! Your event will show for everyone once it’s been checked.')));
    } else {
      setState(() {
        _sending = false;
        _error = 'Couldn’t send your event. Check your connection.';
      });
    }
  }

  Widget _field(TextEditingController c, String hint, int max, {int lines = 1, TextInputType? keyboard}) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: c,
          maxLines: lines,
          maxLength: max,
          keyboardType: keyboard,
          style: Figma.body(16, color: Figma.ink),
          decoration: _input(hint).copyWith(counterText: ''),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return _sheetFrame(context, [
      Text('Submit an event', style: Figma.heading(24)),
      const SizedBox(height: 4),
      Text('Clothing swaps, repair cafés, workshops. It’s checked before it’s listed.', style: Figma.body(14)),
      const SizedBox(height: 14),
      _field(_title, 'Event title', PostLimits.titleMax),
      _field(_description, 'Description', PostLimits.descriptionMax, lines: 3),
      _field(_place, 'Place (address or venue)', PostLimits.placeMax),
      _field(_link, 'Link for details (optional)', PostLimits.linkMax, keyboard: TextInputType.url),
      FilledButton.icon(
        onPressed: _pickWhen,
        icon: const Icon(Icons.calendar_today_outlined, size: 18),
        label: Text(_startsAt == null ? 'Pick date and time' : '${shortDate(_startsAt!)}, ${shortTime(_startsAt!)}', style: Figma.body(15, color: Figma.ink)),
        style: Figma.secondaryButton,
      ),
      if (_error != null) ...[
        const SizedBox(height: 8),
        Text(_error!, style: Figma.body(14, color: Figma.orangeText, weight: FontWeight.w600)),
      ],
      const SizedBox(height: 12),
      SizedBox(
        width: double.infinity,
        height: 50,
        child: FilledButton(
          onPressed: _sending ? null : _submit,
          style: FilledButton.styleFrom(backgroundColor: Figma.lavenderDark, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
          child: Text(_sending ? 'Sending…' : 'Submit for review', style: Figma.body(16, color: Colors.white, weight: FontWeight.w600)),
        ),
      ),
    ]);
  }
}
