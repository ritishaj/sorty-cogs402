import 'package:sorty/models/swap_request.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const Object _keep = Object();

/// A saved sort, read back from the `sorts` collection.
class SortRecord {
  SortRecord({
    required this.id,
    required this.userId,
    required this.recommendation,
    required this.status,
    required this.conditionScore,
    this.chosenDecision,
    this.itemType,
    this.name,
    this.size,
    this.colour,
    this.rejected = false,
    this.keepsake = false,
    this.decideBy,
    this.frontUrl,
    this.backUrl,
    this.createdAt,
    this.brand,
    this.materials = const [],
    this.damageTypes = const [],
    this.resaleLow = 0,
    this.resaleHigh = 0,
    this.rejectReasons = const [],
    this.rejectInstead,
    this.rejectNote,
    this.wishlistChoice,
    this.handoverHub,
    this.listed = false,
    this.claimedBy,
    this.claimHub,
    this.claimedAt,
    this.claimExpiresAt,
    this.claimDroppedOffAt,
    this.claimPickedUpAt,
    this.completedAt,
    this.plannedDropoffAt,
    this.plannedStop,
    this.swapRequests = const {},
    this.completedVia,
    this.checkInLocation,
    this.deleted = false,
    this.firstChoice,
    this.changeCount = 0,
  });

  final String id;
  final String userId;
  final String recommendation;
  /// 'suggested', 'accepted' (planned, not done yet), 'completed', 'kept',
  /// 'later' (Decide later) or 'rejected' (said no, without a new label).
  final String status;
  /// The option the participant picked, if different from [recommendation].
  final String? chosenDecision;
  final int conditionScore;
  final String? itemType;
  /// The owner's own name for the item.
  final String? name;
  final String? size;
  final String? colour;
  /// They answered "Not quite right", whatever label the item has now.
  final bool rejected;
  /// Kept for what it means to them, with no prompt to wear it.
  final bool keepsake;
  /// For "Decide later": when to look at it again.
  final DateTime? decideBy;
  final String? frontUrl;
  final String? backUrl;
  final DateTime? createdAt;
  final String? brand;
  final List<String> materials;
  final List<String> damageTypes;
  final int resaleLow;
  final int resaleHigh;
  final List<String> rejectReasons;
  final String? rejectInstead;
  final String? rejectNote;
  final String? wishlistChoice;
  final String? handoverHub;
  /// Shown in Community → Up for grabs.
  final bool listed;
  final String? claimedBy;
  final String? claimHub;
  final DateTime? claimedAt;
  /// A claim lapses if it isn't picked up by then (7 days after claiming).
  final DateTime? claimExpiresAt;
  /// The owner says they left it at the hub.
  final DateTime? claimDroppedOffAt;
  /// The claimer says they collected it. This finishes the item.
  final DateTime? claimPickedUpAt;
  final DateTime? completedAt;
  /// Day the participant picked in Plan your drop-off.
  final DateTime? plannedDropoffAt;
  /// Drop-off spot for this item, when the participant picked one in the clear-out bag.
  final String? plannedStop;
  /// Swap requests from other people, by their uid.
  final Map<String, SwapRequest> swapRequests;
  List<SwapRequest> get pendingRequests => swapRequests.values.where((q) => q.isPending).toList();
  /// 'qr' (checked in at the location) or 'self-report'.
  final String? completedVia;
  final String? checkInLocation;
  /// A finished item the participant deleted: photos and details are gone,
  /// but the record stays so its points and impact still count.
  final bool deleted;
  /// The first answer, saved when the owner first changes their mind.
  final Map<String, dynamic>? firstChoice;
  /// How many times the owner changed what they'll do after deciding.
  final int changeCount;

  bool get isRejected => status == 'rejected';
  bool get isCompleted => status == 'completed';
  /// Accepted but not yet dropped off / sold / repaired.
  bool get isToDo => status == 'accepted';
  bool get isKept => status == 'kept';
  bool get isLater => status == 'later';
  /// Still waiting on the owner: to drop off, or to decide.
  bool get isOpen => isToDo || isRejected || isLater;
  String get title => name ?? itemType ?? 'Item';
  /// Items waiting in the clear-out bag. A claimed item goes to the hub
  /// instead, so it leaves the bag (see ItemFlow).
  bool get inBag => isToDo && !isClaimed && !deleted && finalDecision != 'Keep';
  String get finalDecision => chosenDecision ?? recommendation;
  /// Someone has claimed it, and the claim hasn't lapsed. Claims from before
  /// expiry dates were added never lapse.
  bool get isClaimed => claimedBy != null && !claimExpired;
  /// The claim ran past its 7 days without a pick-up.
  bool get claimExpired =>
      claimedBy != null && claimPickedUpAt == null && claimExpiresAt != null && DateTime.now().isAfter(claimExpiresAt!);
  /// Shown on the Up for grabs board: listed and still planned. Kept,
  /// undecided, finished or deleted items never show, even if the flag lingers.
  bool get onBoard => listed && isToDo && !deleted;

  /// A copy with some fields changed. Pass null to clear a nullable field.
  SortRecord copyWith({
    String? id,
    String? userId,
    String? recommendation,
    String? status,
    int? conditionScore,
    Object? chosenDecision = _keep,
    Object? itemType = _keep,
    Object? name = _keep,
    Object? size = _keep,
    Object? colour = _keep,
    bool? rejected,
    bool? keepsake,
    Object? decideBy = _keep,
    Object? frontUrl = _keep,
    Object? backUrl = _keep,
    Object? createdAt = _keep,
    Object? brand = _keep,
    List<String>? materials,
    List<String>? damageTypes,
    int? resaleLow,
    int? resaleHigh,
    List<String>? rejectReasons,
    Object? rejectInstead = _keep,
    Object? rejectNote = _keep,
    Object? wishlistChoice = _keep,
    Object? handoverHub = _keep,
    bool? listed,
    Object? claimedBy = _keep,
    Object? claimHub = _keep,
    Object? claimedAt = _keep,
    Object? claimExpiresAt = _keep,
    Object? claimDroppedOffAt = _keep,
    Object? claimPickedUpAt = _keep,
    Object? completedAt = _keep,
    Object? plannedDropoffAt = _keep,
    Object? plannedStop = _keep,
    Map<String, SwapRequest>? swapRequests,
    Object? completedVia = _keep,
    Object? checkInLocation = _keep,
    bool? deleted,
    Object? firstChoice = _keep,
    int? changeCount,
  }) {
    return SortRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      recommendation: recommendation ?? this.recommendation,
      status: status ?? this.status,
      conditionScore: conditionScore ?? this.conditionScore,
      chosenDecision: identical(chosenDecision, _keep) ? this.chosenDecision : chosenDecision as String?,
      itemType: identical(itemType, _keep) ? this.itemType : itemType as String?,
      name: identical(name, _keep) ? this.name : name as String?,
      size: identical(size, _keep) ? this.size : size as String?,
      colour: identical(colour, _keep) ? this.colour : colour as String?,
      rejected: rejected ?? this.rejected,
      keepsake: keepsake ?? this.keepsake,
      decideBy: identical(decideBy, _keep) ? this.decideBy : decideBy as DateTime?,
      frontUrl: identical(frontUrl, _keep) ? this.frontUrl : frontUrl as String?,
      backUrl: identical(backUrl, _keep) ? this.backUrl : backUrl as String?,
      createdAt: identical(createdAt, _keep) ? this.createdAt : createdAt as DateTime?,
      brand: identical(brand, _keep) ? this.brand : brand as String?,
      materials: materials ?? this.materials,
      damageTypes: damageTypes ?? this.damageTypes,
      resaleLow: resaleLow ?? this.resaleLow,
      resaleHigh: resaleHigh ?? this.resaleHigh,
      rejectReasons: rejectReasons ?? this.rejectReasons,
      rejectInstead: identical(rejectInstead, _keep) ? this.rejectInstead : rejectInstead as String?,
      rejectNote: identical(rejectNote, _keep) ? this.rejectNote : rejectNote as String?,
      wishlistChoice: identical(wishlistChoice, _keep) ? this.wishlistChoice : wishlistChoice as String?,
      handoverHub: identical(handoverHub, _keep) ? this.handoverHub : handoverHub as String?,
      listed: listed ?? this.listed,
      claimedBy: identical(claimedBy, _keep) ? this.claimedBy : claimedBy as String?,
      claimHub: identical(claimHub, _keep) ? this.claimHub : claimHub as String?,
      claimedAt: identical(claimedAt, _keep) ? this.claimedAt : claimedAt as DateTime?,
      claimExpiresAt: identical(claimExpiresAt, _keep) ? this.claimExpiresAt : claimExpiresAt as DateTime?,
      claimDroppedOffAt: identical(claimDroppedOffAt, _keep) ? this.claimDroppedOffAt : claimDroppedOffAt as DateTime?,
      claimPickedUpAt: identical(claimPickedUpAt, _keep) ? this.claimPickedUpAt : claimPickedUpAt as DateTime?,
      completedAt: identical(completedAt, _keep) ? this.completedAt : completedAt as DateTime?,
      plannedDropoffAt: identical(plannedDropoffAt, _keep) ? this.plannedDropoffAt : plannedDropoffAt as DateTime?,
      plannedStop: identical(plannedStop, _keep) ? this.plannedStop : plannedStop as String?,
      swapRequests: swapRequests ?? this.swapRequests,
      completedVia: identical(completedVia, _keep) ? this.completedVia : completedVia as String?,
      checkInLocation: identical(checkInLocation, _keep) ? this.checkInLocation : checkInLocation as String?,
      deleted: deleted ?? this.deleted,
      firstChoice: identical(firstChoice, _keep) ? this.firstChoice : firstChoice as Map<String, dynamic>?,
      changeCount: changeCount ?? this.changeCount,
    );
  }

  factory SortRecord.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>? ?? {};
    final legacyDecision = d['decision'] as String?;
    final status = d['status'] as String? ?? (legacyDecision == 'Rejected' ? 'rejected' : 'accepted');
    final chosen = d['chosenDecision'] as String?;
    final brand = (d['surveyData'] as Map?)?['brand'] as String?;
    final manual = d['manualInputData'] as Map?;
    final damageTypes = <String>{
      ...((manual?['damageType'] as List?)?.cast<String>() ?? const []),
      ...((manual?['damageMarkers'] as List?)?.map((m) => (m as Map)['damageType'] as String) ?? const []),
    }.toList();

    return SortRecord(
      id: doc.id,
      userId: d['userId'] as String? ?? '',
      recommendation: d['recommendedDecision'] as String? ?? (legacyDecision == 'Rejected' ? 'Unknown' : legacyDecision ?? 'Unknown'),
      status: status,
      conditionScore: (d['conditionScore'] as num?)?.toInt() ?? 0,
      chosenDecision: chosen,
      itemType: d['itemType'] as String?,
      name: d['name'] as String?,
      size: d['size'] as String?,
      colour: d['colour'] as String?,
      rejected: d['rejected'] == true || status == 'rejected',
      keepsake: d['keepsake'] == true,
      decideBy: (d['decideBy'] as Timestamp?)?.toDate(),
      frontUrl: (d['imageUrls'] as Map?)?['front'] as String?,
      backUrl: (d['imageUrls'] as Map?)?['back'] as String?,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
      brand: brand == null || brand == 'Not provided' ? null : brand,
      materials: ((d['materials'] as List?) ?? const []).map((m) {
        final map = m as Map;
        final pct = map['percent'];
        return pct == null ? '${map['name']}' : '${map['name']} $pct%';
      }).toList(),
      damageTypes: damageTypes,
      resaleLow: (d['resaleLow'] as num?)?.toInt() ?? 0,
      resaleHigh: (d['resaleHigh'] as num?)?.toInt() ?? 0,
      rejectReasons: ((d['rejectReasons'] as List?) ?? const []).cast<String>(),
      rejectInstead: d['rejectInstead'] as String?,
      rejectNote: d['rejectionFeedback'] as String?,
      wishlistChoice: d['wishlistChoice'] as String?,
      handoverHub: d['handoverHub'] as String?,
      listed: d['listed'] == true,
      claimedBy: d['claimedBy'] as String?,
      claimHub: d['claimHub'] as String?,
      claimedAt: (d['claimedAt'] as Timestamp?)?.toDate(),
      claimExpiresAt: (d['claimExpiresAt'] as Timestamp?)?.toDate(),
      claimDroppedOffAt: (d['claimDroppedOffAt'] as Timestamp?)?.toDate(),
      claimPickedUpAt: (d['claimPickedUpAt'] as Timestamp?)?.toDate(),
      completedAt: (d['completedAt'] as Timestamp?)?.toDate(),
      plannedDropoffAt: (d['plannedDropoffAt'] as Timestamp?)?.toDate(),
      plannedStop: d['plannedStop'] as String?,
      swapRequests: SwapRequest.allFrom(d['swapRequests']),
      completedVia: d['completedVia'] as String?,
      checkInLocation: d['checkInLocation'] as String?,
      deleted: d['deleted'] == true,
      firstChoice: (d['firstChoice'] as Map?)?.cast<String, dynamic>(),
      changeCount: (d['optionChanges'] as List?)?.length ?? 0,
    );
  }

  static String ago(DateTime? t) {
    if (t == null) return 'just now';
    final diff = DateTime.now().difference(t);
    if (diff.inMinutes < 60) return '${diff.inMinutes < 1 ? 1 : diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${t.month}/${t.day}/${t.year}';
  }
}
