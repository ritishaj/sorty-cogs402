import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// A conversation between two people, usually about one Up for grabs item.
class Chat {
  const Chat({
    required this.id,
    required this.members,
    this.itemId,
    this.itemTitle,
    this.lastText,
    this.lastFrom,
    this.lastAt,
    this.readAt = const {},
    this.blockedBy = const [],
  });

  final String id;
  final List<String> members;
  final String? itemId;
  final String? itemTitle;
  final String? lastText;
  final String? lastFrom;
  final DateTime? lastAt;
  final Map<String, DateTime> readAt;
  /// Who blocked the other. While anyone has, no one can send.
  final List<String> blockedBy;

  String other(String me) => members.firstWhere((m) => m != me, orElse: () => me);
  bool get blocked => blockedBy.isNotEmpty;
  bool blockedByMe(String me) => blockedBy.contains(me);

  bool unreadFor(String me) {
    if (lastAt == null || lastFrom == null || lastFrom == me) return false;
    final read = readAt[me];
    return read == null || read.isBefore(lastAt!);
  }

  factory Chat.fromMap(String id, Map<String, dynamic> d) => Chat(
        id: id,
        members: ((d['members'] as List?) ?? const []).cast<String>(),
        itemId: d['itemId'] as String?,
        itemTitle: d['itemTitle'] as String?,
        lastText: d['lastText'] as String?,
        lastFrom: d['lastFrom'] as String?,
        lastAt: (d['lastAt'] as Timestamp?)?.toDate(),
        readAt: {
          for (final e in ((d['readAt'] as Map?) ?? const {}).entries)
            if (e.value is Timestamp) e.key as String: (e.value as Timestamp).toDate(),
        },
        blockedBy: ((d['blockedBy'] as List?) ?? const []).cast<String>(),
      );
}

class ChatMessage {
  const ChatMessage({required this.id, required this.from, required this.text, this.at});
  final String id;
  final String from;
  final String text;
  final DateTime? at;
}

/// Why someone reports a conversation.
const List<String> reportReasons = [
  'Rude, threatening or harassing',
  'Spam or a scam',
  'Asking for my address or personal details',
  'Inappropriate content',
  'Something else',
];

/// Messages between two people, with block and report.
///
/// One chat per pair of people, with id `uidA_uidB` (sorted), in `chats`;
/// messages in `chats/{id}/messages`. Only the two members can read them.
/// Blocking stops both sides sending. Reports go to `reports`, which no
/// participant can read; a reviewer reads them in the Firebase console.
class ChatService {
  const ChatService();

  static const int maxLength = 1000;

  static FirebaseFirestore get _db => FirebaseFirestore.instance;
  static CollectionReference get _chats => _db.collection('chats');

  static String chatId(String a, String b) => ([a, b]..sort()).join('_');

  /// Everyone this person blocked, from their chats.
  static Set<String> blockedBy(String me, List<Chat> chats) => {
        for (final c in chats)
          if (c.blockedByMe(me)) c.other(me),
      };

  Stream<List<Chat>> chats(String me) => _chats.where('members', arrayContains: me).snapshots().map((s) {
        final list = s.docs.map((d) => Chat.fromMap(d.id, d.data() as Map<String, dynamic>)).toList();
        list.sort((a, b) => (b.lastAt ?? DateTime(0)).compareTo(a.lastAt ?? DateTime(0)));
        return list;
      });

  Stream<Chat?> chat(String id) => _chats.doc(id).snapshots().map((d) => d.exists ? Chat.fromMap(d.id, d.data() as Map<String, dynamic>) : null);

  Stream<List<ChatMessage>> messages(String chatId) =>
      _chats.doc(chatId).collection('messages').orderBy('at', descending: true).limit(200).snapshots().map((s) => [
            for (final d in s.docs)
              ChatMessage(
                id: d.id,
                from: d.data()['from'] as String? ?? '',
                text: d.data()['text'] as String? ?? '',
                at: (d.data()['at'] as Timestamp?)?.toDate(),
              ),
          ]);

  /// Sends a message, starting the chat if it's the first one.
  Future<bool> send({required String me, required String to, required String text, String? itemId, String? itemTitle}) async {
    final clean = text.trim();
    if (clean.isEmpty || clean.length > maxLength) return false;
    final id = chatId(me, to);
    final ref = _chats.doc(id);
    try {
      final exists = (await ref.get()).exists;
      final last = {
        'lastText': clean,
        'lastFrom': me,
        'lastAt': FieldValue.serverTimestamp(),
        if (itemId != null) 'itemId': itemId,
        if (itemTitle != null) 'itemTitle': itemTitle,
      };
      // One write to the chat: created with the first message, or updated.
      final batch = _db.batch()
        ..set(ref.collection('messages').doc(), {'from': me, 'text': clean, 'at': FieldValue.serverTimestamp()});
      if (exists) {
        batch.update(ref, {...last, 'readAt.$me': FieldValue.serverTimestamp()});
      } else {
        batch.set(ref, {
          ...last,
          'members': ([me, to]..sort()),
          'blockedBy': <String>[],
          'createdAt': FieldValue.serverTimestamp(),
          'readAt': {me: FieldValue.serverTimestamp()},
        });
      }
      await batch.commit();
      return true;
    } catch (e) {
      debugPrint('Error sending message: $e');
      return false;
    }
  }

  Future<void> markRead(String chatId, String me) async {
    try {
      await _chats.doc(chatId).update({'readAt.$me': FieldValue.serverTimestamp()});
    } catch (e) {
      debugPrint('Error marking read: $e');
    }
  }

  Future<bool> block(String chatId, String me) => _blockedBy(chatId, FieldValue.arrayUnion([me]));
  Future<bool> unblock(String chatId, String me) => _blockedBy(chatId, FieldValue.arrayRemove([me]));

  Future<bool> _blockedBy(String chatId, FieldValue change) async {
    try {
      await _chats.doc(chatId).update({'blockedBy': change});
      return true;
    } catch (e) {
      debugPrint('Error changing block: $e');
      return false;
    }
  }

  /// Saves a report for a reviewer, who reads the chat in the Firebase console.
  Future<bool> report({required String me, required String about, required String chatId, required String reason, String? note}) async {
    try {
      await _db.collection('reports').add({
        'by': me,
        'about': about,
        'chatId': chatId,
        'reason': reason,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
        'at': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint('Error reporting: $e');
      return false;
    }
  }
}
