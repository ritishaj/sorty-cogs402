import 'package:image_picker/image_picker.dart';
import 'package:sorty/models/manual_input_data.dart';
import 'package:sorty/models/survey_data.dart';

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
    this.materials = const [],
    this.resaleLow = 0,
    this.resaleHigh = 0,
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
  final List<MaterialEntry> materials;
  final int resaleLow;
  final int resaleHigh;
}
