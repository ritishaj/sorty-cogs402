import 'package:sorty/models/sort_record.dart';
import 'package:sorty/services/rewards_service.dart';

/// Where an item is in its life. An item is in exactly one stage, and the
/// stage decides which actions are offered, so two flows can't act on the
/// same item at once (for example, changing a sold item, or dropping off at
/// a thrift store something that someone has claimed).
enum ItemStage {
  /// Sorted, but no answer yet ("suggested"), or "Not quite right".
  undecided,
  /// "Decide later".
  later,
  /// Accepted and waiting to be done: in the clear-out bag.
  planned,
  /// Someone has claimed it in Up for grabs and the handover is open.
  handover,
  /// Kept, to wear or as a keepsake.
  kept,
  /// Sold, donated, recycled, repaired or handed over.
  done,
  /// Deleted. Only its points and impact remain.
  deleted,
}

/// The single source of truth for what can be done with an item.
/// Screens ask here instead of checking status fields themselves.
class ItemFlow {
  ItemFlow._();

  static ItemStage stage(SortRecord r) {
    if (r.deleted) return ItemStage.deleted;
    if (r.isCompleted) return ItemStage.done;
    if (r.isClaimed) return ItemStage.handover;
    if (r.isKept) return ItemStage.kept;
    if (r.isLater) return ItemStage.later;
    if (r.isToDo) return ItemStage.planned;
    return ItemStage.undecided;
  }

  /// Why "what you'll do" can't be changed at all, or null if it can
  /// (for a done item, "can" means only undoing it; see [choices]).
  static String? changeLockedReason(SortRecord r) {
    switch (stage(r)) {
      case ItemStage.deleted:
        return 'This item was deleted, so it can’t be changed.';
      case ItemStage.handover:
        return 'Someone has claimed this for pick-up, so it can’t be changed while that’s open.';
      case ItemStage.done:
        if (RewardsService.isCheckedIn(r)) {
          return 'You checked this in with a QR code and got points for it, so it can’t be changed.';
        }
        if (r.completedVia == 'handover') return 'This was handed over through Up for grabs, so it can’t be changed.';
        return null;
      default:
        return null;
    }
  }

  /// A done item can only be undone (it really did leave the house, or it
  /// didn't), not switched to another option.
  static bool onlyUndo(SortRecord r) => stage(r) == ItemStage.done && changeLockedReason(r) == null;

  /// Each item is in the clear-out bag, and can be checked in or planned,
  /// only while it's planned. A claimed item goes to the hub instead.
  static bool inBag(SortRecord r) => stage(r) == ItemStage.planned && r.finalDecision != 'Keep';

  /// "Done" without a check-in. A claimed item is finished by the handover.
  static bool canMarkDone(SortRecord r) => inBag(r);

  /// Up for grabs can be turned on or off only for a planned item.
  static bool canList(SortRecord r) => stage(r) == ItemStage.planned;

  /// Type, size and colour. They set the item's impact and what a claimer
  /// expects, so they freeze once it's done or claimed.
  static bool canEditDetails(SortRecord r) =>
      const {ItemStage.undecided, ItemStage.later, ItemStage.planned, ItemStage.kept}.contains(stage(r));

  /// The owner's own name for it is always theirs to change.
  static bool canRename(SortRecord r) => stage(r) != ItemStage.deleted;

  static bool canDelete(SortRecord r) => stage(r) != ItemStage.deleted;

  /// Someone else can claim it: listed, planned, and not already claimed.
  static bool canBeClaimed(SortRecord r, String byUid) =>
      r.listed && stage(r) == ItemStage.planned && r.userId != byUid;
}
