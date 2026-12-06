import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/services/impact_service.dart';

/// Impact in everyday terms: things done (pieces, hangers, money), then one
/// picture for each estimate (showers, a car trip, pairs of jeans). The exact
/// kg, litres and CO₂e stay one tap away, with their sources.
class EverydayImpact {
  EverydayImpact(Iterable<SortRecord> records)
      : _done = records.where(ImpactService.countsTowardImpact).toList(),
        estimate = ImpactService.completed(records),
        hangers = ImpactService.hangersFreed(records);

  final List<SortRecord> _done;
  final ImpactEstimate estimate;
  final int hangers;

  /// Finished items that went on to be used again (not recycled).
  int get secondLives => _done.where((r) => ImpactService.keepsInUse(r.finalDecision)).length;
  int get finished => _done.length;

  /// What resold items were estimated to be worth (the middle of each range).
  int get resaleDollars => _done
      .where((r) => r.finalDecision == 'Resell' && r.resaleHigh > 0)
      .fold(0, (n, r) => n + ((r.resaleLow + r.resaleHigh) / 2).round());

  int get showers => (estimate.waterLitres / ImpactService.litresPerShower).round();
  int get carKm => (estimate.co2Kg / kgCo2PerKm).round();

  /// US EPA: a typical passenger car emits about 400 g CO₂ per mile, ≈ 0.25 kg per km.
  static const double kgCo2PerKm = 0.25;

  /// One pair of jeans, from the same weights the app uses (IMPRO-Textiles).
  static double get jeansKg => ImpactService.weightKg('Pants / Jeans');

  // ── Phrases ───────────────────────────────────────────────────────────────

  static String plural(int n, String one, [String? many]) => '$n ${n == 1 ? one : (many ?? '${one}s')}';

  static String showersFor(double litres) => plural((litres / ImpactService.litresPerShower).round(), 'shower');
  static String driveFor(double co2Kg) => '${(co2Kg / kgCo2PerKm).round()} km';

  /// "about the weight of 3 pairs of jeans", or T-shirts for small amounts.
  static String weightFor(double kg) {
    final jeans = (kg / jeansKg).round();
    if (jeans >= 1) return 'about the weight of ${jeans == 1 ? 'a pair' : '$jeans pairs'} of jeans';
    final tees = (kg / ImpactService.weightKg('Top / T-shirt')).round().clamp(1, 99);
    return 'about the weight of ${tees == 1 ? 'a T-shirt' : '$tees T-shirts'}';
  }

  /// The single line shown in large type.
  String get headline {
    if (finished == 0) return 'Your impact shows up here once you drop something off.';
    if (showers >= 1) return 'You saved the water for ${plural(showers, 'shower')}.';
    return 'You kept ${weightFor(estimate.kgDiverted)} out of landfill.';
  }

  /// Short, concrete lines for "Show the numbers", each with its exact figure.
  List<({String picture, String exact})> get details => [
        (picture: 'Water for ${plural(showers, 'shower')}', exact: '${ImpactEstimate.litres(estimate.waterLitres)} L of water'),
        (picture: 'Like leaving the car at home for $carKm km', exact: '${ImpactEstimate.kg(estimate.co2Kg)} kg CO₂e'),
        (picture: 'Kept ${weightFor(estimate.kgDiverted)} out of landfill', exact: '${ImpactEstimate.kg(estimate.kgDiverted)} kg of clothing'),
      ];

  // ── Milestones ────────────────────────────────────────────────────────────

  static const List<int> milestones = [1, 3, 5, 10, 20, 30, 50, 75, 100];

  /// The next goal for finished items, e.g. 5 when 3 are done.
  int get nextMilestone => milestones.firstWhere((m) => m > finished, orElse: () => (finished ~/ 50 + 1) * 50);
  int get previousMilestone => milestones.lastWhere((m) => m <= finished, orElse: () => 0);

  /// 0 to 1, from the last milestone to the next.
  double get progress {
    final span = nextMilestone - previousMilestone;
    return span <= 0 ? 0 : (finished - previousMilestone) / span;
  }

  String get milestoneText {
    final left = nextMilestone - finished;
    return '${plural(left, 'more item')} to reach $nextMilestone';
  }

  static const String sourceNote = 'Car trip: US EPA, a typical passenger car emits about 400 g CO₂ per mile (≈ 0.25 kg per km).';
}

/// What everyone using Sorty has finished, for the "together" line. Null when
/// it can't be read (offline, or rules that only allow your own items).
class CommunityImpact {
  CommunityImpact._();

  static Future<int?>? _cached;

  /// Tests replace this.
  static Future<int?> Function() load = _fromFirestore;

  static Future<int?> itemsFinished() => _cached ??= load();

  static void reset() => _cached = null;

  static Future<int?> _fromFirestore() async {
    try {
      final sorts = FirebaseFirestore.instance.collection('sorts');
      final done = await sorts.where('status', isEqualTo: 'completed').count().get();
      // Only finished items are kept after deletion (others are removed), so
      // this needs no composite index.
      final deleted = await sorts.where('deleted', isEqualTo: true).count().get();
      final n = (done.count ?? 0) - (deleted.count ?? 0);
      return n > 0 ? n : null;
    } catch (_) {
      return null;
    }
  }
}
