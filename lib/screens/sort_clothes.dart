import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sorty/models/manual_input_data.dart';
import 'package:sorty/models/sort_data.dart';
import 'package:sorty/models/survey_data.dart';
import 'dart:io';

import 'package:sorty/screens/result_screen.dart';

class SortClothesScreen extends StatefulWidget {
  const SortClothesScreen({super.key});

  @override
  State<SortClothesScreen> createState() => _SortClothesScreenState();
}

class _SortClothesScreenState extends State<SortClothesScreen> {
  List<File?> _images = [null, null, null]; // [front, back, tag]
  int _currentStep = 0;
  final ImagePicker _picker = ImagePicker();
  final List<String> _stepLabels = ['FRONT', 'BACK', 'BRAND TAG'];
  String? _selectedReason;
  String? _selectedTimeOwning;
  String? _brandName = '';
  bool? _isThrifted;
  String? _selectedStyle;
  String? _selectedTimesWorn;
  final _brandController = TextEditingController();
  bool _brandUnknown = false;
  bool? _hasDamage;
  final List<String> _selectedDamageTypes = [];
  int? _stainDamageLevel;
  int? _textDamageLevel;
  int? _shrinkageDamageLevel;
  int? _fadedColourDamageLevel;
  int? _tearCount;
  bool? _tearSizeOver3cm;
  bool? _seamBreakageSizeOver5cm;
  int? _pillingLevel;
  bool _showDamageQuestions = false;
  bool _isSurveyExpanded = true;

  Future<void> _pickImage(ImageSource source, int step) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1800,
        maxHeight: 1800,
      );
      
      if (pickedFile != null) {
        setState(() {
          _images[step] = File(pickedFile.path);
          if (_currentStep < 2) {
            _currentStep++;
          }
        });
      }
    } catch (e) {
      if (!mounted) return;
      
      String errorMessage = 'Failed to access image picker';
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          duration: const Duration(seconds: 3),
        ),
      );
      debugPrint('Error picking image: $e');
    }
  }

  void _showImageSourceDialog(int step) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text('Choose image source',
              style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.white),
                title: const Text('Camera',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera, step);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.white),
                title: const Text('Gallery',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery, step);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final allImagesUploaded = _images.every((image) => image != null);
    
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 10),
                child: Text(
                  "Let's get to it",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              if (!allImagesUploaded) ...[
                const SizedBox(height: 50),
                _buildUploadStep(),
                const SizedBox(height: 20),
              Center(
                child: Text(
                  allImagesUploaded ? 'Scan Now' : 'Step ${_currentStep + 1}/3',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Center(
                child: Text(
                  allImagesUploaded 
                    ? 'and we will make a decision for you'
                    : 'Take photo of clothing ${_stepLabels[_currentStep].toLowerCase()}',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                  ),
                ),
              ),
              ],
              if (allImagesUploaded)
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildTrianglePreview(),
                        const SizedBox(height: 20),
                        ExpansionTile(
                          key: ValueKey(_showDamageQuestions),
                          title: const Text('Survey', style: TextStyle(color: Colors.white)),
                          initiallyExpanded: !_showDamageQuestions,
                          onExpansionChanged: (isExpanded) {
                            if (!_showDamageQuestions && !isExpanded) {
                              return;
                            }
                          },
                          trailing: _showDamageQuestions ? null : const SizedBox.shrink(),
                          children: [
                            _buildQuestion(
                              title: '1. Why do you want to get rid of this item?',
                              options: [
                                {'text': 'Don\'t like it anymore', 'value': 'Don\'t like it anymore'},
                                {'text': 'Cleaning out my closet', 'value': 'Cleaning out my closet'},
                                {'text': 'Does not fit my body anymore', 'value': 'Does not fit my body anymore'},
                              ],
                              value: _selectedReason,
                              onChanged: (v) => setState(() => _selectedReason = v),
                            ),
                            _buildQuestion(
                              title: '2. For how long have you had this item?',
                              options: [
                                {'text': 'Less than 6 months', 'value': 'Less than 6 months'},
                                {'text': '6 months to 1 year', 'value': '6 months to 1 year'},
                                {'text': '1 - 2 years', 'value': '1 - 2 years'},
                                {'text': '2 - 5 years', 'value': '2 - 5 years'},
                              ],
                              value: _selectedTimeOwning,
                              onChanged: (v) => setState(() => _selectedTimeOwning = v),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    '3. What is the brand of this item?',
                                    style: TextStyle(color: Colors.white, fontSize: 16),
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: _brandController,
                                          enabled: !_brandUnknown,
                                          style: const TextStyle(color: Colors.white),
                                          decoration: InputDecoration(
                                            hintText: 'Enter brand name',
                                            hintStyle: TextStyle(color: Colors.grey[600]),
                                          ),
                                          onChanged: (v) => setState(() => _brandName = v),
                                        ),
                                      ),
                                      Checkbox(
                                        value: _brandUnknown,
                                        onChanged: (v) => setState(() {
                                          _brandUnknown = v!;
                                          if (_brandUnknown) _brandName = 'Unknown';
                                        }),
                                      ),
                                      const Text('Unknown', style: TextStyle(color: Colors.white)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            _buildQuestion(
                              title: '4. Was this item thrifted or purchased first hand?',
                              options: [
                                {'text': 'Thrifted', 'value': true},
                                {'text': 'First Hand', 'value': false},
                              ],
                              value: _isThrifted,
                              onChanged: (v) => setState(() => _isThrifted = v),
                            ),
                            _buildQuestion(
                              title: '5. What style is it?',
                              options: [
                                {'text': 'Fast Fashion', 'value': 'Fast Fashion'},
                                {'text': 'Microtrend', 'value': 'Microtrend'},
                                {'text': 'Athleisure', 'value': 'Athleisure'},
                                {'text': 'Luxury', 'value': 'Luxury'},
                                {'text': 'Handmade', 'value': 'Handmade'}
                              ],
                              value: _selectedStyle,
                              onChanged: (v) => setState(() => _selectedStyle = v),
                            ),
                            _buildQuestion(
                              title: '6. How many times, on average, do you think you have worn this item',
                              options: [
                                {'text': 'Only once', 'value': 'Only once'},
                                {'text': '1 - 5 times', 'value': '1 - 5 times'},
                                {'text': '30 - 50 times', 'value': '30 - 50 times'},
                                {'text': '50 - 100 times', 'value': '50 - 100 times'},
                                {'text': 'more than 100 times', 'value': 'more than 100 times'}
                              ],
                              value: _selectedTimesWorn,
                              onChanged: (v) => setState(() => _selectedTimesWorn = v),
                            ),
                          ],
                        ),
                        if (_showDamageQuestions) _buildDamageAssessment(),
                        Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: ElevatedButton(
                            onPressed: _validateAndSubmit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.pink[100],
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                            ),
                            child: Text(_showDamageQuestions ? 'Submit Final Assessment' : 'Submit Survey'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
    );
  }

  Widget _buildUploadStep() {
    return GestureDetector(
      onTap: () => _showImageSourceDialog(_currentStep),
      child: Center(
        child: Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
          color: const Color.fromRGBO(247, 222, 235, 1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: _images[_currentStep] == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_a_photo, size: 40, color: Colors.black),
                  const SizedBox(height: 16),
                  Text(
                    _stepLabels[_currentStep],
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                    ),
                  ),
                ],
              )
            : ClipOval(
                child: Image.file(
                  _images[_currentStep]!,
                  fit: BoxFit.cover,
                ),
              ),
      ),
      ),
    );
  }

  Widget _buildTrianglePreview() {
    return SizedBox(
      width: 250,
      height: 200,
      child: Stack(
        children: [
          // Top position - centered
          Positioned(
            top: 0,  // Adjusted from 0 to 50 for better vertical centering
            left: 75,
            child: _buildPreviewCircle(_images[0]!, 0),
          ),
          // Bottom left
          Positioned(
            bottom: 0,  // Adjusted from top:150 to bottom:50
            left: 15,
            child: _buildPreviewCircle(_images[1]!, 1),
          ),
          // Bottom right
          Positioned(
            bottom: 0,  // Adjusted from top:150 to bottom:50
            right: 15,
            child: _buildPreviewCircle(_images[2]!, 2),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewCircle(File image, int index) {
    return GestureDetector(
      onTap: () => _showImageSourceDialog(index),
      child: Stack(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: ClipOval(
              child: Image.file(
                image,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            top: 15,
            right: 8,
            child: GestureDetector(
              onTap: () => _showImageSourceDialog(index),
              child: CircleAvatar(
                backgroundColor: Colors.black.withOpacity(0.6),
                radius: 14,
                child: const Icon(
                  Icons.edit,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestion({
    required String title,
    required List<Map<String, dynamic>> options,
    required dynamic value,
    required Function(dynamic) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
          Column(
            children: options.map((option) {
              return RadioListTile<dynamic>(
                title: Text(option['text'], 
                  style: const TextStyle(color: Colors.white)),
                value: option['value'],
                groupValue: value,
                onChanged: onChanged,
                activeColor: Colors.pink[200],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  void _validateAndSubmit() {
    if (!_showDamageQuestions) {
      // Validate initial survey
      if (_selectedReason == null ||
          _selectedTimeOwning == null ||
          _brandName!.isEmpty ||
          _isThrifted == null ||
          _selectedStyle == null ||
          _selectedTimesWorn == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please answer all questions')),
        );
        return;
      }
      setState(() {
        _showDamageQuestions = true;
        _isSurveyExpanded = false;
      });
    } else {
      // Validate damage assessment
      if (_hasDamage == null || 
          (_hasDamage == true && _selectedDamageTypes.isEmpty) ||
          (_selectedDamageTypes.contains('Stain') && _stainDamageLevel == null) ||
          (_selectedDamageTypes.contains('Damaged text') && _textDamageLevel == null) ||
          (_selectedDamageTypes.contains('Shrinkage') && _shrinkageDamageLevel == null) ||
          (_selectedDamageTypes.contains('Faded Colour') && _fadedColourDamageLevel == null) ||
          (_selectedDamageTypes.contains('Tear') && _tearCount == null) ||
          (_selectedDamageTypes.contains('Tear') && _tearCount! > 2 && _tearSizeOver3cm == null) ||
          (_selectedDamageTypes.contains('Seam Breakage') && _seamBreakageSizeOver5cm == null) ||
          (_selectedDamageTypes.contains('Pilling') && _pillingLevel == null)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please complete all damage assessment questions')),
        );
        return;
      }
      
      // Proceed with data submission
      _submitAllData();
      print('Survey and damage assessment validated and submitted');
      print('Survey data: $_selectedReason, $_selectedTimeOwning, $_brandName, $_isThrifted, $_selectedStyle, $_selectedTimesWorn');
      print('Damage assessment data: $_hasDamage, $_selectedDamageTypes, $_stainDamageLevel, $_textDamageLevel, $_shrinkageDamageLevel, $_fadedColourDamageLevel, $_tearCount, $_tearSizeOver3cm, $_seamBreakageSizeOver5cm, $_pillingLevel');
    
      SortData sortData = SortData(
        sid: 'fake_123',
        front: _images[0] != null ? XFile(_images[0]!.path) : null,
        back: _images[1] != null ? XFile(_images[1]!.path) : null,
        tag: _images[2] != null ? XFile(_images[2]!.path) : null,
        surveyData: SurveyData(
          reason: _selectedReason!,
          timeOwning: _selectedTimeOwning!,
          brand: _brandName!,
          thrifted: _isThrifted!,
          style: _selectedStyle!,
          timesWorn: _selectedTimesWorn!,
        ),
        manualInputData: ManualInputData(
          damage: _hasDamage!,
          damageType: _selectedDamageTypes,
          stainDamageLevel: _stainDamageLevel,
          textDamageLevel: _textDamageLevel,
          shrinkageDamageLevel: _shrinkageDamageLevel,
          fadedColourDamageLevel: _fadedColourDamageLevel,
          tearsMoreThan2: _tearCount != null ? _tearCount! > 2 : null,
          tearsSizeMoreThan3: _tearSizeOver3cm,
          seamBreakageSizeMoreThan5: _seamBreakageSizeOver5cm,
          pillinglevel: _pillingLevel,
        ),
        price: 0,
        decision: '',
        conditionScore: 0,
      );
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(sortData: sortData),
        ),
      );
    
    }
  }

  Widget _buildDamageAssessment() {
    return Column(
      children: [
        _buildQuestion(
          title: '1. Is there any visible damage?',
          options: [
            {'text': 'Yes', 'value': true},
            {'text': 'No', 'value': false},
          ],
          value: _hasDamage,
          onChanged: (v) => setState(() => _hasDamage = v),
        ),
        if (_hasDamage == true) ...[
          _buildDamageTypeQuestion(),
          for (final type in _selectedDamageTypes)
            if (['Stain', 'Damaged text', 'Shrinkage', 'Faded Colour'].contains(type))
              _buildDamageLevelQuestionForType(type),
          if (_selectedDamageTypes.contains('Tear')) _buildTearQuestions(),
          if (_selectedDamageTypes.contains('Seam Breakage')) _buildSeamBreakageQuestion(),
          if (_selectedDamageTypes.contains('Pilling')) _buildPillingQuestion(),
        ],
      ],
    );
  }

  Widget _buildDamageTypeQuestion() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('2. What type of damage? (Select all that apply)',
              style: TextStyle(color: Colors.white, fontSize: 16)),
          Column(
            children: [
              'Stain',
              'Damaged text',
              'Shrinkage',
              'Faded Colour',
              'Pilling',
              'Seam Breakage',
              'Tear',
              'Missing button'
            ].map((type) {
              return CheckboxListTile(
                title: Text(type, style: const TextStyle(color: Colors.white)),
                value: _selectedDamageTypes.contains(type),
                onChanged: (selected) {
                  setState(() {
                    if (selected!) {
                      _selectedDamageTypes.add(type);
                    } else {
                      _selectedDamageTypes.remove(type);
                    }
                  });
                },
                activeColor: Colors.pink[200],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDamageLevelQuestionForType(String damageType) {
  final titles = {
    'Stain': 'Rate the condition of stains',
    'Damaged text': 'Rate the condition of damaged text',
    'Shrinkage': 'Rate the amount of shrinkage',
    'Faded Colour': 'Rate the level of color fading',
  };
  
  return _buildQuestion(
    title: '3. ${titles[damageType]} (1 = poor, 4 = good)',
    options: [
      {'text': '1 - Severe', 'value': 1},
      {'text': '2 - Significant', 'value': 2},
      {'text': '3 - Moderate', 'value': 3},
      {'text': '4 - Minor', 'value': 4},
    ],
    value: _getDamageLevelValue(damageType),
    onChanged: (v) => _updateDamageLevel(v, damageType),
  );
}

int? _getDamageLevelValue(String type) {
  switch (type) {
    case 'Stain': return _stainDamageLevel;
    case 'Damaged text': return _textDamageLevel;
    case 'Shrinkage': return _shrinkageDamageLevel;
    case 'Faded Colour': return _fadedColourDamageLevel;
    default: return null;
  }
}

void _updateDamageLevel(int? value, String type) {
  setState(() {
    switch (type) {
      case 'Stain':
        _stainDamageLevel = value;
        break;
      case 'Damaged text':
        _textDamageLevel = value;
        break;
      case 'Shrinkage':
        _shrinkageDamageLevel = value;
        break;
      case 'Faded Colour':
        _fadedColourDamageLevel = value;
        break;
    }
  });
}


  Widget _buildTearQuestions() {
    return Column(
      children: [
        _buildQuestion(
          title: '4. Number of tears?',
          options: [
            {'text': '2 or fewer tears', 'value': 2},
            {'text': 'More than 2 tears', 'value': 3},
          ],
          value: _tearCount,
          onChanged: (v) => setState(() => _tearCount = v),
        ),
        if (_tearCount != null && _tearCount! > 2)
          _buildQuestion(
            title: '5. Largest tear size?',
            options: [
              {'text': '≤ 3 cm', 'value': false},
              {'text': '> 3 cm', 'value': true},
            ],
            value: _tearSizeOver3cm,
            onChanged: (v) => setState(() => _tearSizeOver3cm = v),
          ),
      ],
    );
  }

  Widget _buildSeamBreakageQuestion() {
    return _buildQuestion(
      title: '6. Seam breakage size?',
      options: [
        {'text': '≤ 5 cm', 'value': false},
        {'text': '> 5 cm', 'value': true},
      ],
      value: _seamBreakageSizeOver5cm,
      onChanged: (v) => setState(() => _seamBreakageSizeOver5cm = v),
    );
  }
  Widget _buildPillingQuestion() {
    return _buildQuestion(
      title: '7. Pilling level?',
      options: [
        {'text': '1 - Heavy pilling', 'value': 1},
        {'text': '2 - Moderate pilling', 'value': 2},
        {'text': '3 - Light pilling', 'value': 3},
      ],
      value: _pillingLevel,
      onChanged: (v) => setState(() => _pillingLevel = v),
    );
  }

  void _submitAllData() {
    // Replace the fake manual input data with:
    manualInputData: ManualInputData(
      damage: _hasDamage ?? false,
      damageType: _selectedDamageTypes,
      stainDamageLevel: _stainDamageLevel,
      textDamageLevel: _textDamageLevel,
      shrinkageDamageLevel: _shrinkageDamageLevel,
      fadedColourDamageLevel: _fadedColourDamageLevel,
      tearsMoreThan2: _tearCount != null ? _tearCount! > 2 : null,
      tearsSizeMoreThan3: _tearSizeOver3cm,
      seamBreakageSizeMoreThan5: _seamBreakageSizeOver5cm,
      pillinglevel: _pillingLevel,
    );
  }
}
