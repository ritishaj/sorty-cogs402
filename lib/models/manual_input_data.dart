class ManualInputData {
  ManualInputData({required this.damage, this.damageType, this.stainDamageLevel, this.textDamageLevel, this.shrinkageDamageLevel, this.fadedColourDamageLevel, this.tearsMoreThan2, this.tearsSizeMoreThan3, this.seamBreakageSizeMoreThan5, this.pillinglevel});

  final bool damage;
  final List<String>? damageType;
  final int? stainDamageLevel;
  final int? textDamageLevel;
  final int? shrinkageDamageLevel;
  final int? fadedColourDamageLevel;
  final bool? tearsMoreThan2;
  final bool? tearsSizeMoreThan3;
  final bool? seamBreakageSizeMoreThan5;
  final int? pillinglevel;
}