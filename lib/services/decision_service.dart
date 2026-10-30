import 'package:sorty/models/manual_input_data.dart';

/// Result of running the Sorty decision tree on one garment.
class SortDecision {
  const SortDecision({
    required this.decision,
    required this.conditionScore,
    required this.estimatedOriginalPrice,
    this.resaleLow = 0,
    this.resaleHigh = 0,
    this.reason = '',
  });

  /// One of 'Resell', 'Donate', 'Recycle', 'Repair'.
  final String decision;

  /// 1 (poor) to 4 (excellent), matching the 4-star UI.
  final int conditionScore;
  final int estimatedOriginalPrice;
  final int resaleLow;
  final int resaleHigh;
  /// One plain-language sentence explaining the recommendation.
  final String reason;

  bool get hasResaleRange => resaleHigh > 0;
  /// Single headline price, e.g. "~\$25".
  int get resaleEstimate => roundTo5((resaleLow + resaleHigh) / 2);
}

int roundTo5(double v) {
  final r = (v / 5).round() * 5;
  return r < 5 ? 5 : r;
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
    final b = (brand ?? '').trim();
    final sellsWell = price > resellThreshold;
    final brandNote = sellsWell
        ? '${b.isEmpty ? 'This brand' : b} usually sells well secondhand.'
        : b.isEmpty
            ? 'Without a known brand it probably won\u2019t sell for much, so it\u2019ll do more good donated.'
            : '$b doesn\u2019t usually resell for much, so it\u2019ll do more good donated.';

    if (!input.damage || types.isEmpty) {
      return _withRange(sellsWell ? 'Resell' : 'Donate', 4, price, 'No damage. $brandNote');
    }

    var score = 6;
    var decision = '';
    var reason = '';
    void consider(int level, String d, String why) {
      if (level < score) {
        score = level;
        decision = d;
        reason = why;
      }
    }

    // Shrinkage at any level: donate.
    if (types.contains('Shrinkage')) {
      consider(input.shrinkageDamageLevel ?? 2, 'Donate', 'It has shrunk, but it can still fit someone smaller.');
    }

    // Stain, damaged text and faded colour share the same rule.
    for (final entry in {
      'Stain': input.stainDamageLevel,
      'Damaged Text': input.textDamageLevel,
      'Faded Colour': input.fadedColourDamageLevel,
    }.entries) {
      if (!types.contains(entry.key)) continue;
      final level = entry.value ?? 2;
      final what = switch (entry.key) {
        'Stain' => 'stain',
        'Damaged Text' => 'damaged print',
        _ => 'fading',
      };
      if (level >= 4) {
        consider(4, sellsWell ? 'Resell' : 'Donate', 'The $what is barely noticeable. $brandNote');
      } else if (level == 3) {
        consider(3, 'Donate', 'The $what is minor, so it\u2019s still wearable for someone else.');
      } else {
        consider(level, 'Recycle', 'The $what is too strong to fix, so recycling the fabric is the best use.');
      }
    }

    if (types.contains('Tear')) {
      if (input.tearsMoreThan2 == true) {
        consider(1, 'Recycle', 'Several tears make it hard to fix, so recycling the fabric is the best use.');
      } else if (input.tearsSizeMoreThan3 == true) {
        consider(2, 'Recycle', 'The tear is large, so recycling the fabric is the best use.');
      } else {
        consider(3, 'Repair', 'A small tear is a quick fix, and then it\u2019s good to wear again.');
      }
    }

    if (types.contains('Missing Button')) {
      consider(3, 'Repair', 'A missing button is one of the easiest fixes.');
    }

    if (types.contains('Seam Breakage')) {
      if (input.seamBreakageSizeMoreThan5 == true) {
        consider(2, 'Recycle', 'The seam is badly split, so recycling the fabric is the best use.');
      } else {
        consider(3, 'Repair', 'A short split seam is a quick fix.');
      }
    }

    if (types.contains('Pilling')) {
      final level = input.pillinglevel ?? 2;
      if (level == 1) {
        consider(level, 'Recycle', 'The pilling is heavy, so recycling the fabric is the best use.');
      } else {
        consider(level, 'Repair', 'A fabric shaver removes pilling in a few minutes.');
      }
    }

    // Mixed unrepairable (type A) and repairable (type B) damage.
    final hasA = types.any(typeADamage.contains);
    final hasB = types.any((t) => !typeADamage.contains(t));
    if (hasA && hasB) {
      if (types.length >= 3) {
        decision = 'Recycle';
        reason = 'It has several kinds of damage, so recycling the fabric is the best use.';
      }
      if (types.length == 2) {
        decision = 'Donate';
        reason = 'It has some damage, but it\u2019s still wearable for someone else.';
      }
    }

    if (score > 4) score = 4;
    if (decision.isEmpty) {
      decision = 'Donate';
      reason = 'It\u2019s still wearable for someone else.';
    }
    return _withRange(decision, score, price, reason);
  }

  static SortDecision _withRange(String decision, int score, int price, String reason) {
    if (decision != 'Resell') {
      return SortDecision(decision: decision, conditionScore: score, estimatedOriginalPrice: price, reason: reason);
    }
    // Typical secondhand prices: roughly 35-50% of retail when excellent, less otherwise.
    final low = score >= 4 ? 0.35 : 0.2;
    final high = score >= 4 ? 0.5 : 0.35;
    return SortDecision(
      decision: decision,
      conditionScore: score,
      estimatedOriginalPrice: price,
      resaleLow: roundTo5(price * low),
      resaleHigh: roundTo5(price * high),
      reason: reason,
    );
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
