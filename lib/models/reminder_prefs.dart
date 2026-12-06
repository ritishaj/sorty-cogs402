/// How and about what Sorty reminds someone, from Settings > Reminders.
/// Saved on the user doc as `reminders`.
class ReminderPrefs {
  const ReminderPrefs({
    this.phone = false,
    this.email = false,
    this.phoneNumber,
    this.emailAddress,
    this.topics = const {dropOff, swaps, clearOut},
  });

  /// Reminder topics.
  static const String dropOff = 'dropOff';
  static const String swaps = 'swaps';
  static const String clearOut = 'clearOut';
  static const List<String> allTopics = [dropOff, swaps, clearOut];

  static String topicLabel(String t) => switch (t) {
        dropOff => 'Your drop-off day',
        swaps => 'Swap requests and handovers',
        _ => 'Clear-out nudges',
      };

  static String topicHelp(String t) => switch (t) {
        dropOff => 'The day before, and on the day you planned',
        swaps => 'When someone asks to swap, says yes, or leaves it at the hub',
        _ => 'As often as you chose above',
      };

  /// Text messages to this phone.
  final bool phone;
  /// Emails to this address.
  final bool email;
  final String? phoneNumber;
  final String? emailAddress;
  final Set<String> topics;

  bool get anyOutside => phone || email;

  ReminderPrefs copyWith({bool? phone, bool? email, String? phoneNumber, String? emailAddress, Set<String>? topics}) => ReminderPrefs(
        phone: phone ?? this.phone,
        email: email ?? this.email,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        emailAddress: emailAddress ?? this.emailAddress,
        topics: topics ?? this.topics,
      );

  Map<String, dynamic> toMap() => {
        'phone': phone,
        'email': email,
        'phoneNumber': phoneNumber,
        'emailAddress': emailAddress,
        'topics': topics.toList(),
      };

  static ReminderPrefs fromMap(Object? raw, {String? accountEmail}) {
    if (raw is! Map) return ReminderPrefs(emailAddress: accountEmail);
    return ReminderPrefs(
      phone: raw['phone'] == true,
      email: raw['email'] == true,
      phoneNumber: raw['phoneNumber'] as String?,
      emailAddress: (raw['emailAddress'] as String?) ?? accountEmail,
      topics: ((raw['topics'] as List?) ?? allTopics).whereType<String>().where(allTopics.contains).toSet(),
    );
  }

  /// A one-line summary for the Settings row.
  String summary(String frequencyText) {
    final how = [
      'in the app',
      if (phone) 'by text',
      if (email) 'by email',
    ];
    final joined = how.length == 1 ? how.first : '${how.sublist(0, how.length - 1).join(', ')} and ${how.last}';
    return '$frequencyText · $joined';
  }

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static bool validEmail(String? v) => v != null && _emailPattern.hasMatch(v.trim());
  static bool validPhone(String? v) => v != null && RegExp(r'\d').allMatches(v).length >= 10;
}
