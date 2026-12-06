import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sorty/models/reminder_prefs.dart';
import 'package:sorty/screens/settings/reminders_screen.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/screens/settings/get_help_screen.dart';
import 'package:sorty/screens/settings/our_story_screen.dart';
import 'package:sorty/screens/settings/stats_screen.dart';
import 'package:sorty/screens/settings/terms_policies_screen.dart';
import 'package:sorty/services/auth_service.dart';
import 'package:sorty/services/user_service.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/nudge_frequency_sheet.dart';
import 'package:sorty/widgets/soft_ui.dart';

/// Settings, laid out like `main`: big title, uppercase groups, white cards
/// with tinted icons.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _open(BuildContext context, Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Figma.page,
      appBar: pageAppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          const PageHeader('Settings', subtitle: 'Your impact, help and your account'),
          const GroupLabel('General'),
          _row(Icons.bar_chart_rounded, 'Your impact', 'Pieces reused, water saved, milestones', Figma.leafText,
              () => _open(context, const StatsScreen())),
          _remindersRow(context),
          _row(Icons.auto_stories_outlined, 'Our story', 'Learn about DreamStill', Figma.forest, () => _open(context, const OurStoryScreen())),
          const GroupLabel('Support'),
          _row(Icons.help_outline_rounded, 'Get help', 'Contact us for support', Figma.skyText, () => _open(context, const GetHelpScreen())),
          _row(Icons.description_outlined, 'Terms & policies', 'Privacy and terms of service', Figma.goldText,
              () => _open(context, const TermsPoliciesScreen())),
          const GroupLabel('Account'),
          _row(Icons.logout_rounded, 'Log out', 'Sign out of your account', const Color(0xFFB3261E), () => _showLogoutDialog(context)),
          const SizedBox(height: 24),
          Center(child: Text('Sorty v1.0.0', style: Figma.body(13, color: Figma.muted))),
          const SizedBox(height: 2),
          Center(child: Text('Made with 💚 by DreamStill', style: Figma.body(13, color: Figma.muted))),
        ],
      ),
    );
  }

  static AppUser? get _user => MainNavigation.navigationKey.currentState?.currentUser;

  Widget _remindersRow(BuildContext context) {
    Widget row(AppUser? u) => _row(
        Icons.notifications_active_outlined,
        'Reminders',
        (u?.reminders ?? const ReminderPrefs()).summary(NudgeFrequency.label(u?.nudgeFrequency ?? NudgeFrequency.seasonal)),
        Figma.coralText,
        () => _changeReminders(context));
    final listenable = MainNavigation.navigationKey.currentState?.userListenable;
    if (listenable == null) return row(null);
    return ValueListenableBuilder<AppUser>(valueListenable: listenable, builder: (_, u, __) => row(u));
  }

  Future<void> _changeReminders(BuildContext context) async {
    final user = _user;
    final picked = await Navigator.push<({String frequency, ReminderPrefs prefs})>(
      context,
      MaterialPageRoute(
        builder: (_) => RemindersScreen(
          frequency: user?.nudgeFrequency ?? NudgeFrequency.seasonal,
          prefs: user?.reminders.emailAddress == null ? ReminderPrefs(emailAddress: user?.email) : user!.reminders,
        ),
      ),
    );
    if (picked == null || !context.mounted) return;
    final uid = FirebaseAuth.instance.currentUser?.uid ?? user?.uid;
    final saved = uid != null && await UserService.saveReminders(uid, picked.frequency, picked.prefs);
    if (user != null) {
      MainNavigation.navigationKey.currentState?.forceRebuildAllScreens(user.copyWith(nudgeFrequency: picked.frequency, reminders: picked.prefs));
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(saved ? 'Reminders saved.' : 'Couldn’t save that. Try again in a moment.'),
    ));
  }

  Widget _row(IconData icon, String title, String subtitle, Color color, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: LinkCard(icon: icon, title: title, subtitle: subtitle, color: color, onTap: onTap),
      );

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Log out?', style: Figma.heading(22)),
        content: Text('You can sign back in any time.', style: Figma.body(15, color: Figma.ink)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel', style: Figma.body(15, color: Figma.ink)),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              // Close Settings / Profile pages so the landing page shows after sign-out.
              Navigator.of(context).popUntil((route) => route.isFirst);
              // The tab bar's pages sit inside the app's first page.
              Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
              AuthService.signOut();
            },
            style: FilledButton.styleFrom(backgroundColor: Figma.ink),
            child: Text('Log out', style: Figma.body(15, color: Colors.white, weight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
