import 'package:flutter/material.dart';
import 'package:sorty/theme/figma.dart';

class RejectFeedback {
  const RejectFeedback({this.whatsOff, this.instead, this.note});
  final String? whatsOff;
  final String? instead;
  final String? note;

  /// The item's new label: where it goes after "Not quite right". With no
  /// answer it stays unlabelled, as 'rejected'.
  String get status => switch (instead) {
        null => 'rejected',
        'Keep' => 'kept',
        'Decide later' => 'later',
        _ => 'accepted',
      };

  Map<String, dynamic> toMap() => {
        // Stays true whatever the new label is, for the study record.
        'rejected': true,
        'rejectedAt': DateTime.now(),
        'rejectReasons': [if (whatsOff != null) whatsOff],
        'rejectWhatsOff': whatsOff,
        'rejectInstead': instead,
        if (status == 'accepted' || status == 'kept') ...{'chosenDecision': instead, 'followedRecommendation': false},
        if (status == 'later') 'decideBy': DateTime.now().add(const Duration(days: 30)),
        if (note != null && note!.isNotEmpty) 'rejectionFeedback': note,
      };
}

/// Answers chosen to tell apart a wrong option, a wrong assessment and a
/// barrier to following through.
const List<String> rejectReasons = [
  'I’d choose a different option',
  'It’s more damaged than that',
  'It’s less damaged than that',
  'The item details are wrong',
  'Right, but it’s too hard to do',
  'I don’t trust where it would go',
  'I want to keep it',
];

const List<String> insteadOptions = ['Resell', 'Donate', 'Recycle', 'Repair', 'Keep', 'Decide later'];

/// Asks why the recommendation isn't quite right. Returns null if the sheet is
/// dismissed, or empty feedback if they tap Skip.
Future<RejectFeedback?> showRejectReasonSheet(BuildContext context) {
  return showModalBottomSheet<RejectFeedback>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => const _RejectReasonSheet(),
  );
}

class _RejectReasonSheet extends StatefulWidget {
  const _RejectReasonSheet();
  @override
  State<_RejectReasonSheet> createState() => _RejectReasonSheetState();
}

class _RejectReasonSheetState extends State<_RejectReasonSheet> {
  String? _whatsOff;
  String? _instead;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Widget _chip(String text, bool selected, VoidCallback onTap) => ChoiceChip(
        label: Text(text),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        labelStyle: Figma.body(14, color: Figma.ink),
        selectedColor: Figma.pink,
        backgroundColor: Colors.white,
        side: BorderSide(color: selected ? Figma.lavenderDark : Figma.outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('What’s not quite right?', style: Figma.heading(24)),
              const SizedBox(height: 4),
              Text('Your answers help us improve Sorty.', style: Figma.body(14)),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _whatsOff,
                isExpanded: true,
                hint: Text('Choose a reason', style: Figma.body(15, color: Figma.muted)),
                decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                items: [for (final r in rejectReasons) DropdownMenuItem(value: r, child: Text(r, style: Figma.body(15, color: Figma.ink)))],
                onChanged: (v) => setState(() => _whatsOff = v),
              ),
              const SizedBox(height: 20),
              Text('What will you do instead?', style: Figma.body(15, color: Figma.ink, weight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: insteadOptions.map((o) => _chip(o, _instead == o, () => setState(() => _instead = _instead == o ? null : o))).toList(),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _note,
                maxLines: 2,
                style: Figma.body(15, color: Figma.ink),
                decoration: InputDecoration(
                  hintText: 'Anything else? (optional)',
                  hintStyle: Figma.body(15, color: Figma.muted),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 20),
              Row(children: [
                TextButton(
                  onPressed: () => Navigator.pop(context, const RejectFeedback()),
                  child: Text('Skip', style: Figma.body(16, color: Figma.inkSoft)),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, RejectFeedback(whatsOff: _whatsOff, instead: _instead, note: _note.text.trim())),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Figma.orange,
                    foregroundColor: Figma.ink,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text('Send', style: Figma.heading(18)),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
