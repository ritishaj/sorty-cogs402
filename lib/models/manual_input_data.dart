import 'damage_marker.dart';

class ManualInputData {
  ManualInputData({
    required this.damage, 
    this.damageType, 
    this.stainDamageLevel, 
    this.textDamageLevel, 
    this.shrinkageDamageLevel, 
    this.fadedColourDamageLevel, 
    this.tearsMoreThan2, 
    this.tearsSizeMoreThan3, 
    this.seamBreakageSizeMoreThan5, 
    this.pillinglevel,
    this.damageMarkers = const [],
  });
  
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
  final List<DamageMarker> damageMarkers;
  
  // Create a new ManualInputData with damage levels from markers
  factory ManualInputData.fromMarkers({
    required bool damage,
    required List<DamageMarker> markers,
    bool? tearsMoreThan2,
    bool? tearsSizeMoreThan3,
    bool? seamBreakageSizeMoreThan5,
  }) {
    final damageTypes = markers.map((m) => m.damageType).toSet().toList();
    
    // Find markers by damage type and get their severity levels
    int? stainLevel;
    int? textLevel;
    int? shrinkageLevel;
    int? fadedColourLevel;
    int? pillingLevel;
    
    for (final marker in markers) {
      if (marker.damageType == 'Stain' && marker.severityLevel != null) {
        stainLevel = stainLevel == null ? marker.severityLevel : (stainLevel < marker.severityLevel! ? stainLevel : marker.severityLevel);
      } else if (marker.damageType == 'Damaged Text' && marker.severityLevel != null) {
        textLevel = textLevel == null ? marker.severityLevel : (textLevel < marker.severityLevel! ? textLevel : marker.severityLevel);
      } else if (marker.damageType == 'Shrinkage' && marker.severityLevel != null) {
        shrinkageLevel = shrinkageLevel == null ? marker.severityLevel : (shrinkageLevel < marker.severityLevel! ? shrinkageLevel : marker.severityLevel);
      } else if (marker.damageType == 'Faded Colour' && marker.severityLevel != null) {
        fadedColourLevel = fadedColourLevel == null ? marker.severityLevel : (fadedColourLevel < marker.severityLevel! ? fadedColourLevel : marker.severityLevel);
      } else if (marker.damageType == 'Pilling' && marker.severityLevel != null) {
        pillingLevel = pillingLevel == null ? marker.severityLevel : (pillingLevel < marker.severityLevel! ? pillingLevel : marker.severityLevel);
      }
    }
    
    return ManualInputData(
      damage: damage,
      damageType: damageTypes,
      stainDamageLevel: stainLevel,
      textDamageLevel: textLevel,
      shrinkageDamageLevel: shrinkageLevel,
      fadedColourDamageLevel: fadedColourLevel,
      tearsMoreThan2: tearsMoreThan2,
      tearsSizeMoreThan3: tearsSizeMoreThan3,
      seamBreakageSizeMoreThan5: seamBreakageSizeMoreThan5,
      pillinglevel: pillingLevel,
      damageMarkers: markers,
    );
  }
}