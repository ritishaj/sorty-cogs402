import 'package:cloud_firestore/cloud_firestore.dart';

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
    this.completedAt,
    this.plannedDropoffAt,
    this.completedVia,
    this.checkInLocation,
    this.deleted = false,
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
  final DateTime? completedAt;
  /// Day the participant picked in Plan your drop-off.
  final DateTime? plannedDropoffAt;
  /// 'qr' (checked in at the location) or 'self-report'.
  final String? completedVia;
  final String? checkInLocation;
  /// A finished item the participant deleted: photos and details are gone,
  /// but the record stays so its points and impact still count.
  final bool deleted;

  bool get isRejected => status == 'rejected';
  bool get isCompleted => status == 'completed';
  /// Accepted but not yet dropped off / sold / repaired.
  bool get isToDo => status == 'accepted';
  bool get isKept => status == 'kept';
  bool get isLater => status == 'later';
  /// Still waiting on the owner: to drop off, or to decide.
  bool get isOpen => isToDo || isRejected || isLater;
  String get title => name ?? itemType ?? 'Item';
  /// Items waiting in the clear-out bag.
  bool get inBag => isToDo && finalDecision != 'Keep';
  String get finalDecision => chosenDecision ?? recommendation;
  bool get isClaimed => claimedBy != null;
  /// Shown on the Up for grabs board: listed and not finished yet.
  bool get onBoard => listed && !isCompleted;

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
      completedAt: (d['completedAt'] as Timestamp?)?.toDate(),
      plannedDropoffAt: (d['plannedDropoffAt'] as Timestamp?)?.toDate(),
      completedVia: d['completedVia'] as String?,
      checkInLocation: d['checkInLocation'] as String?,
      deleted: d['deleted'] == true,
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
