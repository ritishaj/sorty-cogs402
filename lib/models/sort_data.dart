import 'package:image_picker/image_picker.dart';
import 'package:sorty/models/manual_input_data.dart';
import 'package:sorty/models/survey_data.dart';

class SortData {
  SortData({required this.sid, required this.front, required this.back, required this.tag, required this.surveyData, required this.manualInputData, required this.price, required this.decision, required this.conditionScore});

  final String sid;
  final XFile? front;
  final XFile? back;
  final XFile? tag;
  final SurveyData surveyData;
  final ManualInputData manualInputData;
  final String price;
  final String decision;
  final String conditionScore;
}
