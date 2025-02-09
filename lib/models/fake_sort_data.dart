import 'package:image_picker/image_picker.dart';
import 'package:sorty/models/sort_data.dart';
import 'package:sorty/models/survey_data.dart';
import 'package:sorty/models/manual_input_data.dart';

final sortData = SortData(
  sid: 'fake_123', // Generated or retrieved SID
  front: XFile('path/to/front.jpg'), // Replace with actual path if needed
  back: XFile('path/to/back.jpg'), // Replace with actual path if needed
  tag: XFile('path/to/tag.jpg'), // Replace with actual path if needed
  surveyData: SurveyData(
    reason: "Cleaning out my closet",
    timeOwning: "6 months to 1 year",
    brand: "Nike",
    thrifted: true,
    style: "Athleisure",
    timesWorn: "1 - 5 times",
  ),
  manualInputData: ManualInputData(
    damage: true,
    damageType: ["tear", "seam breakage", "pilling"],
    stainLevel: 3,
    damagedTextLevel: 3,
    shrinkageLevel: 3,
    fadedColorLevel: 3,
    tearsMoreThan2: false,
    tearsSizeMoreThan3: true,
    seamBreakageSizeMoreThan5: true,
    pillinglevel: 1,
  ),
  price: 0, // Left empty as requested
  decision: '', // Left empty as requested
  conditionScore: 0, // Left empty as requested
);