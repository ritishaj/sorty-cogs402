import 'package:cloud_firestore/cloud_firestore.dart';

/// Someone asking the owner for a swap on one of their items. The owner
/// accepts one request (which becomes the handover at a hub) or declines.
///
/// Stored on the item as `swapRequests.{uid}`, so the owner sees requests
/// with their own items, and each person can only have one per item.
class SwapRequest {
  const SwapRequest({
    required this.from,
    required this.hub,
    this.offerId,
    this.offerTitle,
    this.note,
    this.status = pending,
    this.at,
  });

  static const String pending = 'pending';
  static const String accepted = 'accepted';
  static const String declined = 'declined';

  final String from;
  final String hub;
  /// One of the requester's own items, offered in return. Optional.
  final String? offerId;
  final String? offerTitle;
  final String? note;
  final String status;
  final DateTime? at;

  bool get isPending => status == pending;

  Map<String, dynamic> toMap() => {
        'from': from,
        'hub': hub,
        if (offerId != null) 'offerId': offerId,
        if (offerTitle != null) 'offerTitle': offerTitle,
        if (note != null && note!.isNotEmpty) 'note': note,
        'status': status,
        'at': at != null ? Timestamp.fromDate(at!) : FieldValue.serverTimestamp(),
      };

  static SwapRequest? fromMap(String uid, Object? m) {
    if (m is! Map) return null;
    final hub = m['hub'] as String?;
    if (hub == null) return null;
    return SwapRequest(
      from: m['from'] as String? ?? uid,
      hub: hub,
      offerId: m['offerId'] as String?,
      offerTitle: m['offerTitle'] as String?,
      note: m['note'] as String?,
      status: m['status'] as String? ?? pending,
      at: (m['at'] as Timestamp?)?.toDate(),
    );
  }

  SwapRequest copyWith({String? status}) =>
      SwapRequest(from: from, hub: hub, offerId: offerId, offerTitle: offerTitle, note: note, status: status ?? this.status, at: at);

  /// Requests on an item, from a Firestore map.
  static Map<String, SwapRequest> allFrom(Object? raw) {
    if (raw is! Map) return const {};
    return {
      for (final e in raw.entries)
        if (SwapRequest.fromMap(e.key as String, e.value) case final r?) e.key as String: r,
    };
  }
}
