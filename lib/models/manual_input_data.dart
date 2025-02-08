class ManualInputData {
  ManualInputData({required this.damage, this.damageType, this.damageLevel, this.tearsMoreThan2, this.tearsSizeMoreThan3, this.seamBreakageSizeMoreThan5, this.pillinglevel});

  final bool damage;
  final List<String>? damageType;
  final int? damageLevel;
  final bool? tearsMoreThan2;
  final bool? tearsSizeMoreThan3;
  final bool? seamBreakageSizeMoreThan5;
  final int? pillinglevel;
}