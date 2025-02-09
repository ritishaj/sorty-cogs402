class ManualInputData {
  ManualInputData({required this.damage, this.damageType, this.stainLevel, this.damagedTextLevel, this.shrinkageLevel, this.fadedColorLevel, this.tearsMoreThan2, this.tearsSizeMoreThan3, this.seamBreakageSizeMoreThan5, this.pillinglevel});

  final bool damage;
  final List<String>? damageType;
  final int? stainLevel;
  final int? damagedTextLevel;
  final int? shrinkageLevel;
  final int? fadedColorLevel;
  final bool? tearsMoreThan2;
  final bool? tearsSizeMoreThan3;
  final bool? seamBreakageSizeMoreThan5;
  final int? pillinglevel;
}