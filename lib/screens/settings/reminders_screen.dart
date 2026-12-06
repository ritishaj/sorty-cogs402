import 'package:flutter/material.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/models/reminder_prefs.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';

/// Settings > Reminders: how often to nudge, how to reach you (in the app,
/// text message, email) and what about. Pops with the new settings, or null.
class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key, required this.frequency, required this.prefs});

  final String frequency;
  final ReminderPrefs prefs;

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  late String _frequency = widget.frequency;
  late bool _phone = widget.prefs.phone;
  late bool _email = widget.prefs.email;
  late final _phoneNumber = TextEditingController(text: widget.prefs.phoneNumber);
  late final _emailAddress = TextEditingController(text: widget.prefs.emailAddress);
  late final Set<String> _topics = {...widget.prefs.topics};
  bool _tried = false;

  @override
  void dispose() {
    _phoneNumber.dispose();
    _emailAddress.dispose();
    super.dispose();
  }

  String? get _phoneError => _tried && _phone && !ReminderPrefs.validPhone(_phoneNumber.text) ? 'Enter a phone number with area code' : null;
  String? get _emailError => _tried && _email && !ReminderPrefs.validEmail(_emailAddress.text) ? 'Enter an email address' : null;

  void _save() {
    setState(() => _tried = true);
    if (_phoneError != null || _emailError != null) return;
    Navigator.pop(context, (
      frequency: _frequency,
      prefs: ReminderPrefs(
        phone: _phone,
        email: _email,
        phoneNumber: _phoneNumber.text.trim().isEmpty ? null : _phoneNumber.text.trim(),
        emailAddress: _emailAddress.text.trim().isEmpty ? null : _emailAddress.text.trim(),
        topics: _topics,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Figma.page,
      appBar: pageAppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          const PageHeader('Reminders', subtitle: 'How often, how and what about', icon: Icons.notifications_active_outlined),
          _section('How often to nudge you to clear out'),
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
          const SizedBox(height: 6),
          Text(NudgeFrequency.describe(_frequency), style: Figma.body(14, color: Figma.inkSoft)),
          _section('How to remind you'),
          _card([
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.home_outlined, color: Figma.forest),
              title: Text('In the app'),
              subtitle: Text('On Home, always on'),
              trailing: Icon(Icons.check_circle, color: Figma.forest),
            ),
            const Divider(height: 1),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.sms_outlined, color: Figma.forest),
              title: const Text('Text message to my phone'),
              value: _phone,
              activeThumbColor: Figma.forest,
              onChanged: (v) => setState(() => _phone = v),
            ),
            if (_phone)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextField(
                  controller: _phoneNumber,
                  keyboardType: TextInputType.phone,
                  onChanged: (_) => setState(() {}),
                  decoration: softInput('Phone number', icon: Icons.phone_outlined).copyWith(errorText: _phoneError),
                ),
              ),
            const Divider(height: 1),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.mail_outline_rounded, color: Figma.forest),
              title: const Text('Email'),
              value: _email,
              activeThumbColor: Figma.forest,
              onChanged: (v) => setState(() => _email = v),
            ),
            if (_email)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextField(
                  controller: _emailAddress,
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (_) => setState(() {}),
                  decoration: softInput('Email address', icon: Icons.alternate_email).copyWith(errorText: _emailError),
                ),
              ),
          ]),
          _section('What to remind you about'),
          _card([
            for (final t in ReminderPrefs.allTopics)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _topics.contains(t),
                activeColor: Figma.forest,
                title: Text(ReminderPrefs.topicLabel(t)),
                subtitle: Text(ReminderPrefs.topicHelp(t)),
                onChanged: (v) => setState(() => v == true ? _topics.add(t) : _topics.remove(t)),
              ),
          ]),
          const SizedBox(height: 18),
          SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: _save,
              style: primaryButton(),
              child: Text('Save', style: Figma.body(17, color: Colors.white, weight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Semantics(header: true, child: Text(title, style: Figma.body(16, color: Figma.ink, weight: FontWeight.w700))),
      );

  Widget _card(List<Widget> children) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: softCardDecoration(radius: 16),
        // Its own surface, so the rows' tap highlights show on the white card.
        child: Material(type: MaterialType.transparency, child: Column(children: children)),
      );
}
