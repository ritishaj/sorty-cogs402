import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/services/rewards_service.dart';

/// What the owner picked in "Change what you'll do".
class OptionChoice {
  const OptionChoice(this.option, {this.keepsake = false});

  /// One of [ItemChange.options], or [ItemChange.notDoneYet].
  final String option;
  final bool keepsake;

  @override
  bool operator ==(Object other) => other is OptionChoice && other.option == option && other.keepsake == keepsake;

  @override
  int get hashCode => Object.hash(option, keepsake);
}

/// Changing what you'll do with an item after you've already decided.
///
/// Sorty's recommendation never changes. The first answer is saved once in
/// `firstChoice`, so the study can still tell whether the advice was followed,
/// and every change is added to `optionChanges`.
class ItemChange {
  ItemChange._();

  static const later = 'Decide later';
  static const notDoneYet = 'Not done yet';
  static const options = ['Resell', 'Donate', 'Recycle', 'Repair', 'Keep', later];

  /// Why this item can't be changed, or null if it can.
  static String? lockedReason(SortRecord r) {
    if (r.deleted) return 'This item was deleted, so it can’t be changed.';
    if (RewardsService.isCheckedIn(r)) {
      return 'You checked this in with a QR code and got points for it, so it can’t be changed.';
    }
    if (r.isClaimed) return 'Someone has claimed this for pick-up, so it can’t be changed while that’s open.';
    return null;
  }

  /// The option the item has now, as one of [options], or null if none yet.
  static OptionChoice? current(SortRecord r) {
    if (r.isLater) return const OptionChoice(later);
    if (r.isKept) return OptionChoice('Keep', keepsake: r.keepsake);
    if (r.isRejected || r.status == 'suggested') return null;
    return OptionChoice(r.finalDecision);
  }

  /// What the sheet offers: the options, plus "Not done yet" for an item
  /// marked done without a check-in.
  static List<String> choicesFor(SortRecord r) => [if (r.isCompleted) notDoneYet, ...options];

  static ({String status, String? decision, bool keepsake}) _target(SortRecord r, OptionChoice c) {
    switch (c.option) {
      case notDoneYet:
        return (status: 'accepted', decision: r.finalDecision, keepsake: false);
      case later:
        return (status: 'later', decision: null, keepsake: false);
      case 'Keep':
        return (status: 'kept', decision: 'Keep', keepsake: c.keepsake);
      default:
        return (status: 'accepted', decision: c.option, keepsake: false);
    }
  }

  /// One entry for `optionChanges`.
  static Map<String, dynamic> logEntry(SortRecord r, OptionChoice c, DateTime now) {
    final t = _target(r, c);
    return {
      'fromStatus': r.status,
      'fromDecision': r.isLater || r.isRejected ? null : r.finalDecision,
      'toStatus': t.status,
      'toDecision': t.decision,
      if (t.keepsake) 'keepsake': true,
      'at': Timestamp.fromDate(now),
    };
  }

  /// The fields to write to the item's document.
  static Map<String, dynamic> update(SortRecord r, OptionChoice c, {DateTime? now}) {
    final at = now ?? DateTime.now();
    final t = _target(r, c);
    final destinationChanged = t.decision != r.finalDecision;
    return {
      if (r.firstChoice == null)
        'firstChoice': {'status': r.status, 'chosenDecision': r.chosenDecision, 'rejected': r.rejected},
      'optionChanges': FieldValue.arrayUnion([logEntry(r, c, at)]),
      'status': t.status,
      'chosenDecision': t.decision ?? FieldValue.delete(),
      'keepsake': t.keepsake ? true : FieldValue.delete(),
      'decideBy': t.status == 'later' ? Timestamp.fromDate(at.add(const Duration(days: 30))) : FieldValue.delete(),
      if (r.isCompleted) ...{'completedAt': FieldValue.delete(), 'completedVia': FieldValue.delete()},
      // A planned stop was for the old destination.
      if (destinationChanged) ...{'plannedDropoffAt': FieldValue.delete(), 'plannedStop': FieldValue.delete()},
      // Kept or undecided items aren't on offer.
      if (t.status != 'accepted') 'listed': false,
    };
  }

  /// The record as it will read after [update], to show straight away.
  static SortRecord apply(SortRecord r, OptionChoice c, {DateTime? now}) {
    final at = now ?? DateTime.now();
    final t = _target(r, c);
    return r.copyWith(
      status: t.status,
      chosenDecision: t.decision,
      keepsake: t.keepsake,
      decideBy: t.status == 'later' ? at.add(const Duration(days: 30)) : null,
      listed: t.status == 'accepted' && r.listed,
      completedAt: null,
      completedVia: null,
      checkInLocation: null,
      plannedDropoffAt: t.decision != r.finalDecision ? null : r.plannedDropoffAt,
      firstChoice: r.firstChoice ?? {'status': r.status, 'chosenDecision': r.chosenDecision, 'rejected': r.rejected},
      changeCount: r.changeCount + 1,
    );
  }

  /// [r] after "Done" on its detail page (no check-in).
  static SortRecord markedDone(SortRecord r) =>
      r.copyWith(status: 'completed', completedVia: 'self-report', completedAt: r.completedAt ?? DateTime.now());
}
