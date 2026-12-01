import 'package:cloud_firestore/cloud_firestore.dart';

/// Community tips and events, stored in Firestore (`tips` and `events`).
///
/// Everything posted starts as `status: 'pending'`. Only the author can see
/// it until someone reviews it and sets `status` to `'approved'` in the
/// Firebase console; then every signed-in user sees it. firestore.rules
/// enforces this.
class Tip {
  const Tip({required this.id, required this.userId, required this.authorName, required this.text, required this.status, this.createdAt, this.likedBy = const []});
  final String id;
  final String userId;
  final String authorName;
  final String text;
  final String status;
  final DateTime? createdAt;
  /// Who liked it (user ids). Only approved tips can be liked.
  final List<String> likedBy;
  bool get pending => status != 'approved';
  int get likes => likedBy.length;

  factory Tip.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>? ?? {};
    return Tip(
      id: doc.id,
      userId: d['userId'] as String? ?? '',
      authorName: d['authorName'] as String? ?? 'Sorty member',
      text: d['text'] as String? ?? '',
      status: d['status'] as String? ?? 'pending',
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
      likedBy: ((d['likedBy'] as List?) ?? const []).whereType<String>().toList(),
    );
  }
}

class CommunityEvent {
  const CommunityEvent({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.place,
    required this.startsAt,
    required this.status,
    this.link,
    this.sample = false,
  });
  final String id;
  final String userId;
  final String title;
  final String description;
  final String place;
  final DateTime startsAt;
  final String status;
  final String? link;
  /// Demo content shipped with the app, not something a person posted.
  final bool sample;
  bool get pending => !sample && status != 'approved';

  factory CommunityEvent.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>? ?? {};
    final link = d['link'] as String?;
    return CommunityEvent(
      id: doc.id,
      userId: d['userId'] as String? ?? '',
      title: d['title'] as String? ?? 'Event',
      description: d['description'] as String? ?? '',
      place: d['place'] as String? ?? '',
      startsAt: (d['startsAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: d['status'] as String? ?? 'pending',
      link: link == null || link.isEmpty ? null : link,
    );
  }
}

/// Limits shared with firestore.rules.
class PostLimits {
  static const int tipMin = 10, tipMax = 1000, nameMax = 40, titleMax = 100, descriptionMax = 1000, placeMax = 200, linkMax = 500;
}

/// Only web links can be opened from an event.
bool isWebLink(String link) {
  final uri = Uri.tryParse(link.trim());
  return uri != null && (uri.scheme == 'https' || uri.scheme == 'http') && uri.host.isNotEmpty;
}

/// The name shown with a post: the first word of the profile name.
String authorNameFor(String? profileName) {
  final first = (profileName ?? '').trim().split(RegExp(r'\s+')).first;
  if (first.isEmpty) return 'Sorty member';
  return first.length > PostLimits.nameMax ? first.substring(0, PostLimits.nameMax) : first;
}

/// Reading and writing posts. Tests swap in a fake.
class CommunityPosts {
  const CommunityPosts();

  CollectionReference get _tips => FirebaseFirestore.instance.collection('tips');
  CollectionReference get _events => FirebaseFirestore.instance.collection('events');

  /// Approved tips plus this person's own pending ones, newest first.
  Stream<List<Tip>> tips(String uid) => _merge(
        _tips.where('status', isEqualTo: 'approved').snapshots(),
        _tips.where('userId', isEqualTo: uid).snapshots(),
        Tip.fromDoc,
        (t) => t.id,
        (a, b) => (b.createdAt ?? DateTime.now()).compareTo(a.createdAt ?? DateTime.now()),
      );

  /// Approved events plus this person's own pending ones, soonest first.
  Stream<List<CommunityEvent>> events(String uid) => _merge(
        _events.where('status', isEqualTo: 'approved').snapshots(),
        _events.where('userId', isEqualTo: uid).snapshots(),
        CommunityEvent.fromDoc,
        (e) => e.id,
        (a, b) => a.startsAt.compareTo(b.startsAt),
      );

  Future<bool> shareTip({required String uid, required String authorName, required String text}) async {
    try {
      await _tips.add({
        'userId': uid,
        'authorName': authorName,
        'text': text,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      }).timeout(const Duration(seconds: 15));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Adds or removes this person's like. firestore.rules only lets someone
  /// change their own entry in `likedBy`.
  Future<bool> setLike({required String tipId, required String uid, required bool liked}) async {
    try {
      await _tips.doc(tipId).update({
        'likedBy': liked ? FieldValue.arrayUnion([uid]) : FieldValue.arrayRemove([uid]),
      }).timeout(const Duration(seconds: 15));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteTip(String id) async {
    try {
      await _tips.doc(id).delete().timeout(const Duration(seconds: 15));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> submitEvent({
    required String uid,
    required String title,
    required String description,
    required String place,
    required DateTime startsAt,
    String? link,
  }) async {
    try {
      await _events.add({
        'userId': uid,
        'title': title,
        'description': description,
        'place': place,
        'startsAt': Timestamp.fromDate(startsAt),
        'link': link ?? '',
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      }).timeout(const Duration(seconds: 15));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteEvent(String id) async {
    try {
      await _events.doc(id).delete().timeout(const Duration(seconds: 15));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Combines two queries, dropping duplicates (an approved post of your own
  /// is in both).
  static Stream<List<T>> _merge<T>(
    Stream<QuerySnapshot> a,
    Stream<QuerySnapshot> b,
    T Function(DocumentSnapshot) parse,
    String Function(T) id,
    int Function(T, T) order,
  ) {
    return Stream.multi((controller) {
      List<T>? first, second;
      void emit() {
        if (first == null && second == null) return;
        final byId = <String, T>{};
        for (final item in [...?first, ...?second]) {
          byId[id(item)] = item;
        }
        controller.add(byId.values.toList()..sort(order));
      }

      final subs = [
        a.listen((s) {
          first = s.docs.map(parse).toList();
          emit();
        }, onError: controller.addError),
        b.listen((s) {
          second = s.docs.map(parse).toList();
          emit();
        }, onError: controller.addError),
      ];
      controller.onCancel = () {
        for (final s in subs) {
          s.cancel();
        }
      };
    });
  }
}
