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
  static ImpactEstimate completed(Iterable<SortRecord> records) => total(
        records.where((r) => r.isCompleted).map((r) => (itemType: r.itemType, decision: r.finalDecision)),
      );

  /// Closet space made: one hanger per finished item (shoes and accessories
  /// don't hang, so they don't count).
  static int hangersFreed(Iterable<SortRecord> records) =>
      records.where((r) => r.isCompleted && r.itemType != 'Shoes' && r.itemType != 'Accessory').length;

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

  static const String sourcesText =
      'Weights: EU JRC, Environmental Improvement Potential of Textiles (IMPRO-Textiles), Beton et al., 2014, Annex 1. '
      'Carbon and water savings for re-used, resold or repaired items: WRAP, Valuing Our Clothes: the cost of UK fashion, 2017 '
      '(4 t donated ≈ 21 t CO₂e and 6,399 m³ water saved). Recycled items count toward weight only. '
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
