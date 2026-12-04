import 'package:flutter/material.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';

/// "Clear-out reminders": how often Home prompts a clear-out. Pops with the
/// chosen [NudgeFrequency] value, or null if closed without saving.
class NudgeFrequencySheet extends StatefulWidget {
  const NudgeFrequencySheet({super.key, this.current});

  /// The saved value, or null for the default (seasonal).
  final String? current;

  static Future<String?> show(BuildContext context, {String? current}) => showModalBottomSheet<String>(
        context: context,
        backgroundColor: Figma.page,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (_) => NudgeFrequencySheet(current: current),
      );

  @override
  State<NudgeFrequencySheet> createState() => _NudgeFrequencySheetState();
}

class _NudgeFrequencySheetState extends State<NudgeFrequencySheet> {
  late String _frequency = widget.current ?? NudgeFrequency.seasonal;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Semantics(header: true, child: Text('Clear-out reminders', style: Figma.heading(24))),
          const SizedBox(height: 6),
          Text('How often should Sorty nudge you to clear out?', style: Figma.body(15, color: Figma.inkSoft)),
          const SizedBox(height: 16),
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
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: () => Navigator.pop(context, _frequency),
              style: primaryButton(),
              child: Text('Save', style: Figma.body(17, color: Colors.white, weight: FontWeight.w800)),
            ),
          ),
        ]),
      ),
    );
  }
}
