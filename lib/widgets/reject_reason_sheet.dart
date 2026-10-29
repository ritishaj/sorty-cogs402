import 'package:flutter/material.dart';
import 'package:sorty/theme/figma.dart';

class RejectFeedback {
  const RejectFeedback({required this.reasons, this.instead, this.note});
  final List<String> reasons;
  final String? instead;
  final String? note;

  Map<String, dynamic> toMap() => {
        'rejectReasons': reasons,
        'rejectInstead': instead,
        if (note != null && note!.isNotEmpty) 'rejectionFeedback': note,
      };
}

const List<String> rejectReasons = [
  'It’s worth more / I’d sell it',
  'It’s too damaged',
  'It’s in better shape than that',
  'Sentimental, I want to keep it',
  'Nowhere convenient to take it',
  'I don’t trust where it would go',
  'Other',
];

const List<String> _insteadOptions = ['Resell', 'Donate', 'Recycle', 'Repair', 'Keep it', 'Throw it out'];

/// Asks why a participant rejected the recommendation. Returns null if the
/// sheet is dismissed, or feedback with no reasons if they tap Skip.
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
  final Set<String> _reasons = {};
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
        side: BorderSide(color: selected ? Figma.lavenderDark : const Color(0xFFE2DDE6)),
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
              Text('Why doesn’t this fit?', style: Figma.heading(24)),
              const SizedBox(height: 4),
              Text('Pick any that apply. This helps us improve Sorty.', style: Figma.body(14)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: rejectReasons
                    .map((r) => _chip(r, _reasons.contains(r), () => setState(() => _reasons.contains(r) ? _reasons.remove(r) : _reasons.add(r))))
                    .toList(),
              ),
              const SizedBox(height: 20),
              Text('What would you do instead?', style: Figma.body(15, color: Figma.ink, weight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _insteadOptions.map((o) => _chip(o, _instead == o, () => setState(() => _instead = _instead == o ? null : o))).toList(),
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
                  onPressed: () => Navigator.pop(context, const RejectFeedback(reasons: [])),
                  child: Text('Skip', style: Figma.body(16, color: Figma.inkSoft)),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () => Navigator.pop(
                    context,
                    RejectFeedback(reasons: _reasons.toList(), instead: _instead, note: _note.text.trim()),
                  ),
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
