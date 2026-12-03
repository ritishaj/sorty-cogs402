import 'package:image_picker/image_picker.dart';
import 'package:sorty/models/manual_input_data.dart';
import 'package:sorty/models/survey_data.dart';
import 'package:sorty/services/decision_service.dart';

/// One fibre from the garment's care label, e.g. cotton 80%.
class MaterialEntry {
  MaterialEntry({required this.name, this.percent});
  final String name;
  final int? percent;

  Map<String, dynamic> toMap() => {'name': name, 'percent': percent};
}

class SortData {
  SortData({
    required this.sid,
    required this.front,
    required this.back,
    required this.tag,
    required this.surveyData,
    required this.manualInputData,
    required this.price,
    required this.decision,
    required this.conditionScore,
    this.itemType,
    this.size,
    this.colour,
    this.materials = const [],
    this.resaleLow = 0,
    this.resaleHigh = 0,
    this.reason = '',
  });

  final String sid;
  final XFile? front;
  final XFile? back;
  final XFile? tag;
  final SurveyData surveyData;
  final ManualInputData manualInputData;
  int price;
  String decision;
  int conditionScore;
  final String? itemType;
  final String? size;
  final String? colour;
  final List<MaterialEntry> materials;
  final int resaleLow;
  final int resaleHigh;
  final String reason;

  /// Single headline price, e.g. "~\$25" (0 if not resellable).
  int get resaleEstimate => resaleHigh == 0 ? 0 : roundTo5((resaleLow + resaleHigh) / 2);
}
