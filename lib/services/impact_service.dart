import 'package:sorty/models/sort_record.dart';

/// Per-item impact estimates with cited sources.
///
/// Weights: average garment weights from the EU Joint Research Centre's
/// IMPRO-Textiles study (Beton et al., 2014, Annex 1), which WRAP's
/// "Valuing Our Clothes" (2017) used for its own garment mapping.
///
/// Savings: WRAP, Valuing Our Clothes: the cost of UK fashion (2017), p. 39.
/// Donating 4 tonnes of clothing for re-use was estimated to save 21 t CO2e and
/// 6,399 m3 of water, i.e. 5.25 kg CO2e and 1,600 L of water per kg re-used.
///
/// Recycling: the WRAP report gives no per-kg saving for recycling, so recycled
/// items count toward weight diverted only, with no carbon or water claim.
class ImpactService {
  ImpactService._();

  /// Impact only counts once the item has actually left the house (dropped
  /// off, sold, repaired or handed over), confirmed by the participant.
  /// Items deleted from history no longer count.
  static ImpactEstimate completed(Iterable<SortRecord> records) => total(
        records.where(countsTowardImpact).map((r) => (itemType: r.itemType, decision: r.finalDecision)),
      );

  /// Closet space made: one hanger per finished item (shoes and accessories
  /// don't hang, so they don't count).
  static int hangersFreed(Iterable<SortRecord> records) =>
      records.where((r) => countsTowardImpact(r) && r.itemType != 'Shoes' && r.itemType != 'Accessory').length;

  /// A finished item that's still in the participant's history.
  static bool countsTowardImpact(SortRecord r) => r.isCompleted && !r.deleted;

  /// What the participant would add once they finish everything on their to-do list.
  static ImpactEstimate pending(Iterable<SortRecord> records) => total(
        records.where((r) => r.isToDo).map((r) => (itemType: r.itemType, decision: r.finalDecision)),
      );

  /// The confirmation step that finishes each option.
  static String doneLabel(String decision, {bool offered = false}) {
    if (offered) return 'I handed it over';
    switch (decision) {
      case 'Resell': return 'I sold it';
      case 'Repair': return 'I repaired it';
      default: return 'I dropped it off';
    }
  }

  /// The note under an estimate for one item.
  static String estimateNote(String decision) {
    final reuse = keepsInUse(decision) ? ', assuming the item is used again' : '';
    return 'An estimate$reuse. Based on figures cited from WRAP (2017) and EU JRC (2014), not independently checked.';
  }

  /// How the estimates are worked out, in plain words, from the numbers the app uses.
  static String get howCalculated {
    final tee = weightKg('Top / T-shirt');
    final water = forItem('Top / T-shirt', 'Donate').waterLitres * 2;
    return 'Weight: an average for each item type (for example, ${tee.toStringAsFixed(2)} kg for a T-shirt).\n'
        'CO₂e: weight × ${co2PerKgReused.toStringAsFixed(2)} kg, for resold, donated or repaired items.\n'
        'Water: weight × about ${ImpactEstimate.litres(waterLitresPerKgReused)} L, for the same items.\n'
        'Recycled items count toward weight only.\n'
        'Example: two donated T-shirts are 2 × ${tee.toStringAsFixed(2)} kg of clothing, or about ${ImpactEstimate.litres(water)} L of water.';
  }

  static const String assumptionText =
      'These figures assume each item gets used again. Counting a repair this way is Sorty’s own assumption. '
      'Sorty can’t confirm what happens to an item, and hasn’t independently checked the source figures.';

  /// kg CO2e saved per kg of clothing re-used (WRAP 2017: 21 t / 4 t).
  static const double co2PerKgReused = 21000 / 4000;

  /// Litres of water saved per kg of clothing re-used (WRAP 2017: 6,399 m3 / 4 t).
  static const double waterLitresPerKgReused = 6399 * 1000 / 4000;

  /// Average weight in kg per item type (IMPRO-Textiles 2014, Annex 1).
  static const Map<String, double> _weightKg = {
    'Top / T-shirt': 0.210, // T-shirts, vests, singlets
    'Sweater': 0.575, // jerseys, jumpers, pullovers
    'Jacket / Coat': 0.700, // jackets and blazers (anoraks 0.434, overcoats 1.5)
    'Pants / Jeans': 0.568, // trousers incl. denim
    'Dress / Skirt': 0.755, // mean of dresses (1.125) and skirts (0.385)
    'Activewear': 0.475, // tracksuits
    'Accessory': 0.121, // scarves, shawls
  };

  /// Used when the item type is unknown or not covered by IMPRO-Textiles
  /// (kids' clothing, shoes). This is Sorty's own estimate, not a cited figure.
  static const double fallbackWeightKg = 0.5;

  static double weightKg(String? itemType) => _weightKg[itemType] ?? fallbackWeightKg;

  static bool isCitedWeight(String? itemType) => _weightKg.containsKey(itemType);

  /// Decisions that keep the garment in use, so WRAP's re-use factors apply.
  static bool keepsInUse(String decision) => decision == 'Resell' || decision == 'Donate' || decision == 'Repair';

  static ImpactEstimate forItem(String? itemType, String decision) {
    final kg = weightKg(itemType);
    final reused = keepsInUse(decision);
    return ImpactEstimate(
      kgDiverted: kg,
      co2Kg: reused ? kg * co2PerKgReused : 0,
      waterLitres: reused ? kg * waterLitresPerKgReused : 0,
    );
  }

  static ImpactEstimate total(Iterable<({String? itemType, String decision})> items) {
    var sum = const ImpactEstimate(kgDiverted: 0, co2Kg: 0, waterLitres: 0);
    for (final i in items) {
      sum = sum + forItem(i.itemType, i.decision);
    }
    return sum;
  }

  /// Litres in one shower, to make water easy to picture (wireframe screen 6:
  /// "comparisons so kg and litres are easy to picture", P5, P8). US EPA
  /// WaterSense: the average shower is 8.2 minutes at 2.1 gallons a minute,
  /// about 17.2 US gallons or 65 L.
  static const double litresPerShower = 65;

  /// "≈ 3 showers" for [litres], or empty when it's less than one shower.
  static String showersLabel(double litres) {
    final n = (litres / litresPerShower).round();
    return n < 1 ? '' : '≈ $n shower${n == 1 ? '' : 's'}';
  }

  static const String sourcesText =
      'Weights: EU JRC, Environmental Improvement Potential of Textiles (IMPRO-Textiles), Beton et al., 2014, Annex 1. '
      'Carbon and water savings for re-used, resold or repaired items: WRAP, Valuing Our Clothes: the cost of UK fashion, 2017 '
      '(4 t donated ≈ 21 t CO₂e and 6,399 m³ water saved). Recycled items count toward weight only. '
      'Showers: US EPA WaterSense, an average 8.2-minute shower at 2.1 gallons a minute (about 65 L). '
      'Kids’ clothing and shoes use Sorty’s own 0.5 kg estimate. Figures are estimates, not measurements.';
}

class ImpactEstimate {
  const ImpactEstimate({required this.kgDiverted, required this.co2Kg, required this.waterLitres});
  final double kgDiverted;
  final double co2Kg;
  final double waterLitres;

  ImpactEstimate operator +(ImpactEstimate o) => ImpactEstimate(
        kgDiverted: kgDiverted + o.kgDiverted,
        co2Kg: co2Kg + o.co2Kg,
        waterLitres: waterLitres + o.waterLitres,
      );

  static String kg(double v) => v < 10 ? v.toStringAsFixed(1) : v.round().toString();
  static String litres(double v) => v.round().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
}
