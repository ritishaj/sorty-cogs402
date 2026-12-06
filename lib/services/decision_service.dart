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

  /// 1 (poor) to 5 (excellent), matching the 5-star UI.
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

  /// Brand names as shown in the Sort suggestions, with a rough typical
  /// original price in CAD. These are estimates, not checked prices: anything
  /// above [resellThreshold] counts as selling well secondhand.
  static const Map<String, int> brandPrices = {
    // Luxury and designer
    'Canada Goose': 300, 'Moncler': 400, 'Burberry': 300, 'Gucci': 500, 'Prada': 500, 'Louis Vuitton': 600,
    'Coach': 120, 'Michael Kors': 100, 'Kate Spade': 100, 'Ralph Lauren': 90, 'Tommy Hilfiger': 60,
    'Calvin Klein': 50, 'Hugo Boss': 120, 'Theory': 150, 'Club Monaco': 90, 'Ted Baker': 110, 'Acne Studios': 250,
    // Premium and outdoor
    'Patagonia': 90, 'Arc’teryx': 150, 'The North Face': 90, 'Lululemon': 80, 'Aritzia': 70, 'Madewell': 70,
    'Everlane': 60, 'Reformation': 90, 'Roots': 60, 'MEC': 60, 'Columbia': 50, 'Free People': 80,
    'Anthropologie': 80, 'Alo Yoga': 90, 'Vuori': 80, 'Athleta': 70, 'Barbour': 200, 'Filson': 150,
    'Dr. Martens': 150, 'Birkenstock': 120, 'Blundstone': 200, 'Carhartt': 60, 'Dickies': 40, 'Stussy': 60,
    'Supreme': 80, 'Kith': 90, 'Fear of God Essentials': 80, 'Champion': 35, 'Converse': 60, 'Vans': 60,
    'New Balance': 90, 'Nike': 45, 'Adidas': 45, 'Puma': 40, 'Reebok': 40, 'Under Armour': 40, 'Asics': 70,
    'Salomon': 120, 'Hoka': 150,
    // Mid-range
    'Levi’s': 50, 'Wrangler': 40, 'Lee': 40, 'Zara': 35, 'Mango': 40, 'COS': 60, 'Massimo Dutti': 60,
    '& Other Stories': 60, 'Banana Republic': 45, 'J.Crew': 50, 'Gap': 30, 'Abercrombie & Fitch': 50,
    'Hollister': 30, 'American Eagle': 30, 'Urban Outfitters': 45, 'Garage': 25, 'Dynamite': 35, 'Simons': 50,
    'RW&Co.': 45, 'Guess': 50, 'Diesel': 90, 'Uniqlo': 25, 'Muji': 30,
    // Fast fashion and budget
    'H&M': 15, 'Shein': 10, 'Forever 21': 12, 'Old Navy': 15, 'Primark': 10, 'Joe Fresh': 15,
    'Walmart': 10, 'George': 10, 'Bershka': 18, 'Pull&Bear': 18, 'Stradivarius': 18, 'Topshop': 20,
    'Boohoo': 12, 'PrettyLittleThing': 12, 'Fashion Nova': 15, 'Temu': 8, 'Ardene': 12, 'Winners': 15,
  };

  /// Other spellings people type, mapped to the names above.
  static const Map<String, String> _aliases = {
    'arcteryx': 'Arc’teryx', "arc'teryx": 'Arc’teryx', 'north face': 'The North Face', 'tnf': 'The North Face',
    'levis': 'Levi’s', "levi's": 'Levi’s', 'levi': 'Levi’s', 'jcrew': 'J.Crew', 'j crew': 'J.Crew',
    'hm': 'H&M', 'h and m': 'H&M', 'lulu': 'Lululemon', 'docs': 'Dr. Martens', 'doc martens': 'Dr. Martens',
    'dr martens': 'Dr. Martens', 'essentials': 'Fear of God Essentials', 'af': 'Abercrombie & Fitch',
    'abercrombie': 'Abercrombie & Fitch', 'lv': 'Louis Vuitton', 'ck': 'Calvin Klein', 'other stories': '& Other Stories',
    'rw&co': 'RW&Co.', 'rw & co': 'RW&Co.', 'plt': 'PrettyLittleThing', 'pull and bear': 'Pull&Bear',
  };

  static String _plain(String s) => s.trim().toLowerCase().replaceAll('’', "'");

  /// The known brand a typed name refers to, or null.
  static String? knownBrand(String? typed) {
    final key = _plain(typed ?? '');
    if (key.isEmpty) return null;
    for (final name in brandPrices.keys) {
      if (_plain(name) == key) return name;
    }
    return _aliases[key];
  }

  /// Brands for the suggestions under the brand field: names starting with
  /// what's typed first, then names containing it.
  static List<String> brandSuggestions(String typed, {int limit = 6}) {
    final q = _plain(typed);
    if (q.isEmpty) return const [];
    final starts = <String>[], contains = <String>[];
    for (final name in brandPrices.keys) {
      final n = _plain(name);
      if (n.startsWith(q) || n.split(RegExp(r'[\s&.-]+')).any((w) => w.startsWith(q))) {
        starts.add(name);
      } else if (n.contains(q)) {
        contains.add(name);
      }
    }
    final alias = _aliases[q];
    return {if (alias != null) alias, ...starts, ...contains}.take(limit).toList();
  }

  /// Rough original retail price in CAD. Unknown brands default to the
  /// resell threshold, so an undamaged no-name item is donated.
  static int estimateOriginalPrice(String? brand) {
    final known = knownBrand(brand);
    return known == null ? resellThreshold : brandPrices[known]!;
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
      return _withRange(sellsWell ? 'Resell' : 'Donate', 5, price, 'No damage. $brandNote');
    }

    var score = 6;
    var decision = '';
    var reason = '';
    // Set once any damage on its own is bad enough to rule out wearing it.
    var severe = false;
    void consider(int level, String d, String why) {
      if (d == 'Recycle') severe = true;
      if (level < score) {
        score = level;
        decision = d;
        reason = why;
      }
    }

    // Shrinkage: donate, unless it's severe.
    if (types.contains('Shrinkage')) {
      final level = input.shrinkageDamageLevel ?? 2;
      if (level <= 1) {
        consider(level, 'Recycle', 'It has shrunk badly, so recycling the fabric is the best use.');
      } else {
        consider(level, 'Donate', 'It has shrunk, but it can still fit someone smaller.');
      }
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
      if (types.length == 2 && !severe) {
        decision = 'Donate';
        reason = 'It has some damage, but it\u2019s still wearable for someone else.';
      }
    }

    // Any damage caps it at 4 stars; 5 is kept for undamaged items.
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
    final range = resaleRange(price, score);
    return SortDecision(
      decision: decision,
      conditionScore: score,
      estimatedOriginalPrice: price,
      resaleLow: range.low,
      resaleHigh: range.high,
      reason: reason,
    );
  }

  /// What it might sell for secondhand: roughly 35-50% of retail when in very
  /// good shape or better, less otherwise. Used whenever Resell is picked,
  /// even if Sorty suggested something else.
  static ({int low, int high}) resaleRange(int price, int score) {
    final low = score >= 4 ? 0.35 : 0.2;
    final high = score >= 4 ? 0.5 : 0.35;
    return (low: roundTo5(price * low), high: roundTo5(price * high));
  }

  static String conditionLabel(int score) {
    switch (score) {
      case 5: return 'Excellent';
      case 4: return 'Very good';
      case 3: return 'Good';
      case 2: return 'Fair';
      default: return 'Poor';
    }
  }
}
