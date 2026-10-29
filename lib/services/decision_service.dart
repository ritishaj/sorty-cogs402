import 'package:sorty/models/manual_input_data.dart';

/// Result of running the Sorty decision tree on one garment.
class SortDecision {
  const SortDecision({
    required this.decision,
    required this.conditionScore,
    required this.estimatedOriginalPrice,
    this.resaleLow = 0,
    this.resaleHigh = 0,
  });

  /// One of 'Resell', 'Donate', 'Recycle', 'Repair'.
  final String decision;

  /// 1 (poor) to 4 (excellent), matching the 4-star UI.
  final int conditionScore;
  final int estimatedOriginalPrice;
  final int resaleLow;
  final int resaleHigh;

  bool get hasResaleRange => resaleHigh > 0;
}

/// Rules-based decision tree, extracted from the old ResultScreen.
///
/// The original tree asked an image-pricing API for the item's original cost;
/// until that exists the cost is estimated from the brand (see [estimateOriginalPrice]).
class DecisionService {
  DecisionService._();

  static const int resellThreshold = 20;

  static const Set<String> typeADamage = {'Stain', 'Damaged Text', 'Shrinkage', 'Faded Colour'};

  static const Map<String, int> _brandPrices = {
    // premium / outdoor
    'patagonia': 90, 'arcteryx': 150, "arc'teryx": 150, 'lululemon': 80, 'aritzia': 70,
    'the north face': 90, 'north face': 90, 'canada goose': 300, 'coach': 120,
    'madewell': 70, 'everlane': 60, 'reformation': 90, 'roots': 60, 'mec': 60,
    // mid-range
    "levi's": 50, 'levis': 50, 'nike': 45, 'adidas': 45, 'zara': 35, 'gap': 30,
    'uniqlo': 25, 'banana republic': 45, 'j.crew': 50, 'jcrew': 50, 'columbia': 50,
    // fast fashion
    'h&m': 15, 'hm': 15, 'shein': 10, 'forever 21': 12, 'old navy': 15, 'primark': 10,
    'joe fresh': 15, 'walmart': 10, 'george': 10,
  };

  /// Rough original retail price in CAD. Unknown brands default to the
  /// resell threshold, so an undamaged no-name item is donated.
  static int estimateOriginalPrice(String? brand) {
    final key = (brand ?? '').trim().toLowerCase();
    if (key.isEmpty) return resellThreshold;
    return _brandPrices[key] ?? resellThreshold;
  }

  static SortDecision decide(ManualInputData input, {String? brand}) {
    final price = estimateOriginalPrice(brand);
    final types = input.damageType ?? const <String>[];

    if (!input.damage || types.isEmpty) {
      return _withRange(price > resellThreshold ? 'Resell' : 'Donate', 4, price);
    }

    var score = 6;
    var decision = '';
    void consider(int level, String d) {
      if (level < score) {
        score = level;
        decision = d;
      }
    }

    // Shrinkage at any level: donate.
    if (types.contains('Shrinkage')) consider(input.shrinkageDamageLevel ?? 2, 'Donate');

    // Stain, damaged text and faded colour share the same rule.
    for (final entry in {
      'Stain': input.stainDamageLevel,
      'Damaged Text': input.textDamageLevel,
      'Faded Colour': input.fadedColourDamageLevel,
    }.entries) {
      if (!types.contains(entry.key)) continue;
      final level = entry.value ?? 2;
      if (level >= 4) {
        consider(4, price > resellThreshold ? 'Resell' : 'Donate');
      } else if (level == 3) {
        consider(3, 'Donate');
      } else {
        consider(level, 'Recycle');
      }
    }

    if (types.contains('Tear')) {
      if (input.tearsMoreThan2 == true) {
        consider(1, 'Recycle');
      } else if (input.tearsSizeMoreThan3 == true) {
        consider(2, 'Recycle');
      } else {
        consider(3, 'Repair');
      }
    }

    if (types.contains('Missing Button')) consider(3, 'Repair');

    if (types.contains('Seam Breakage')) {
      if (input.seamBreakageSizeMoreThan5 == true) {
        consider(2, 'Recycle');
      } else {
        consider(3, 'Repair');
      }
    }

    if (types.contains('Pilling')) {
      final level = input.pillinglevel ?? 2;
      consider(level, level == 1 ? 'Recycle' : 'Repair');
    }

    // Mixed unrepairable (type A) and repairable (type B) damage.
    final hasA = types.any(typeADamage.contains);
    final hasB = types.any((t) => !typeADamage.contains(t));
    if (hasA && hasB) {
      if (types.length >= 3) decision = 'Recycle';
      if (types.length == 2) decision = 'Donate';
    }

    if (score > 4) score = 4;
    return _withRange(decision.isEmpty ? 'Donate' : decision, score, price);
  }

  static SortDecision _withRange(String decision, int score, int price) {
    if (decision != 'Resell') {
      return SortDecision(decision: decision, conditionScore: score, estimatedOriginalPrice: price);
    }
    // Typical secondhand prices: roughly 35-50% of retail when excellent, less otherwise.
    final low = score >= 4 ? 0.35 : 0.2;
    final high = score >= 4 ? 0.5 : 0.35;
    return SortDecision(
      decision: decision,
      conditionScore: score,
      estimatedOriginalPrice: price,
      resaleLow: _roundTo5(price * low),
      resaleHigh: _roundTo5(price * high),
    );
  }

  static int _roundTo5(double v) {
    final r = (v / 5).round() * 5;
    return r < 5 ? 5 : r;
  }

  static String conditionLabel(int score) {
    switch (score) {
      case 4: return 'Excellent';
      case 3: return 'Good';
      case 2: return 'Fair';
      default: return 'Poor';
    }
  }
}
