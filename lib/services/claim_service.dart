import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/services/item_flow.dart';

/// Where an Up for grabs handover has got to.
enum HandoverStage {
  /// Claimed; the owner still has to leave it at the hub.
  waitingDropOff,
  /// The owner left it at the hub; the claimer still has to collect it.
  readyAtHub,
  /// Collected. The item is finished.
  done,
  /// Not collected within 7 days. Anyone can claim it again.
  expired,
}

/// Up for grabs handovers at a partner hub, so no one shares an address.
///
/// 1. Someone claims an item and picks a hub. They get a handover code, and
///    the claim lapses after [claimDays] days if it isn't collected.
/// 2. The owner is told on Home and on the item, leaves it at the hub
///    labelled with the code, and taps "I've dropped it off".
/// 3. The claimer gives the code at the hub, collects it and taps "I picked
///    it up". That finishes the item for the owner.
///
/// The code lives in `sorts/{id}/handover/code`, which only the owner and the
/// claimer can read: listed items themselves are readable by everyone.
/// Without server code, the steps rest on both people being honest; nothing
/// here earns points.
class ClaimService {
  const ClaimService();

  static const int claimDays = 7;
  static const String _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  static FirebaseFirestore get _db => FirebaseFirestore.instance;
  static CollectionReference get _sorts => _db.collection('sorts');
  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static String newCode([Random? random]) {
    final r = random ?? Random.secure();
    return List.generate(6, (_) => _alphabet[r.nextInt(_alphabet.length)]).join();
  }

  static HandoverStage? stage(SortRecord r) {
    if (r.claimedBy == null) return null;
    if (r.claimPickedUpAt != null || r.isCompleted) return HandoverStage.done;
    if (r.claimExpired) return HandoverStage.expired;
    if (r.claimDroppedOffAt != null) return HandoverStage.readyAtHub;
    return HandoverStage.waitingDropOff;
  }

  /// Claims on this owner's items that need them to do something.
  static List<SortRecord> needsDropOff(List<SortRecord> mine) =>
      mine.where((r) => !r.deleted && stage(r) == HandoverStage.waitingDropOff).toList();

  /// Claim a listed item for pick-up at [hub]. The first claim wins; a lapsed
  /// claim can be taken over. Returns the handover code, or null.
  Future<String?> claim(String sortId, String hub) async {
    final uid = _uid;
    if (uid == null) return null;
    final code = newCode();
    try {
      final ok = await _db.runTransaction((tx) async {
        final ref = _sorts.doc(sortId);
        final snap = await tx.get(ref);
        if (!snap.exists) return false;
        final r = SortRecord.fromDoc(snap);
        // Only a listed, planned item that no one holds can be claimed.
        if (r.isClaimed || !ItemFlow.canBeClaimed(r, uid)) return false;
        final now = DateTime.now();
        tx.update(ref, {
          'claimedBy': uid,
          'claimHub': hub,
          'claimedAt': FieldValue.serverTimestamp(),
          'claimExpiresAt': Timestamp.fromDate(now.add(const Duration(days: claimDays))),
          'claimDroppedOffAt': FieldValue.delete(),
          'claimPickedUpAt': FieldValue.delete(),
        });
        tx.set(ref.collection('handover').doc('code'), {'code': code, 'claimedBy': uid, 'at': FieldValue.serverTimestamp()});
        return true;
      });
      return ok ? code : null;
    } catch (e) {
      debugPrint('Error claiming: $e');
      return null;
    }
  }

  /// The handover code, for the owner or the claimer.
  Future<String?> code(String sortId) async {
    try {
      final snap = await _sorts.doc(sortId).collection('handover').doc('code').get();
      return snap.data()?['code'] as String?;
    } catch (e) {
      debugPrint('Error reading handover code: $e');
      return null;
    }
  }

  /// The claimer gives it back. It goes back up for grabs.
  Future<bool> cancel(String sortId) => _clear(sortId, by: 'claimer');

  /// The owner ends a claim (for example, the claimer never came).
  Future<bool> release(String sortId) => _clear(sortId, by: 'owner');

  Future<bool> _clear(String sortId, {required String by}) async {
    if (_uid == null) return false;
    try {
      // One batch: the rules check the code against the claim as it was.
      final ref = _sorts.doc(sortId);
      await (_db.batch()
            ..delete(ref.collection('handover').doc('code'))
            ..update(ref, {
              'claimedBy': FieldValue.delete(),
              'claimHub': FieldValue.delete(),
              'claimedAt': FieldValue.delete(),
              'claimExpiresAt': FieldValue.delete(),
              'claimDroppedOffAt': FieldValue.delete(),
              'claimCancelledAt': FieldValue.serverTimestamp(),
              'claimCancelledBy': by,
            }))
          .commit();
      return true;
    } catch (e) {
      debugPrint('Error ending claim: $e');
      return false;
    }
  }

  /// The owner left it at the hub.
  Future<bool> droppedOff(String sortId) async {
    try {
      await _sorts.doc(sortId).update({'claimDroppedOffAt': FieldValue.serverTimestamp()});
      return true;
    } catch (e) {
      debugPrint('Error confirming drop-off: $e');
      return false;
    }
  }

  /// The claimer collected it: the item is finished for its owner.
  Future<bool> pickedUp(String sortId) async {
    try {
      await _sorts.doc(sortId).update({
        'claimPickedUpAt': FieldValue.serverTimestamp(),
        'status': 'completed',
        'completedAt': FieldValue.serverTimestamp(),
        'completedVia': 'handover',
      });
      return true;
    } catch (e) {
      debugPrint('Error confirming pick-up: $e');
      return false;
    }
  }
}
