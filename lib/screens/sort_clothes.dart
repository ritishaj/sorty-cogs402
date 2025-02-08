import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sorty/models/manual_input_data.dart';
import 'dart:io';
import 'package:sorty/models/survey_data.dart';
import 'package:sorty/models/sort_data.dart';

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
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Let's get to it",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 40),
              if (!allImagesUploaded) ...[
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
                              Padding(
                                padding: const EdgeInsets.all(20.0),
                                child: ElevatedButton(
                                  onPressed: _validateAndSubmit,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.pink[100],
                                    foregroundColor: Colors.black,
                                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                                  ),
                                  child: const Text('Submit Survey'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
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
      width: 400,
      height: 300,
      child: Stack(
        children: [
          // Top position - centered
          Positioned(
            top: 0,  // Adjusted from 0 to 50 for better vertical centering
            left: 100,
            child: _buildPreviewCircle(_images[0]!, 0),
          ),
          // Bottom left
          Positioned(
            bottom: 0,  // Adjusted from top:150 to bottom:50
            left: 10,
            child: _buildPreviewCircle(_images[1]!, 1),
          ),
          // Bottom right
          Positioned(
            bottom: 0,  // Adjusted from top:150 to bottom:50
            right: 10,
            child: _buildPreviewCircle(_images[2]!, 2),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewCircle(File image, int index) {
    return GestureDetector(
      onTap: () => _showImageSourceDialog(index),
      child: Container(
        width: 150,
        height: 150,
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

    final surveyData = SurveyData(
      reason: _selectedReason!,
      timeOwning: _selectedTimeOwning!,
      brand: _brandName!,
      thrifted: _isThrifted!,
      style: _selectedStyle!,
      timesWorn: _selectedTimesWorn!,
    );

    // Create SortData instance (you'll need to handle the other fields)
    final sortData = SortData(
      sid: '', // Generate or get SID
      front: _images[0] != null ? XFile(_images[0]!.path) : null,
      back: _images[1] != null ? XFile(_images[1]!.path) : null,
      tag: _images[2] != null ? XFile(_images[2]!.path) : null,
      surveyData: surveyData,
      manualInputData: ManualInputData(damage: false), // Update with actual data
      price: '', // Add price logic
      decision: '', // Add decision logic
      conditionScore: '', // Add condition score logic
    );

    // Handle the sortData submission here
    print(sortData.front);
    print(sortData.back);
    print(sortData.tag);
    print(sortData.surveyData.reason);
    print(sortData.surveyData.timeOwning);
    print(sortData.surveyData.brand);
    print(sortData.surveyData.thrifted);
    print(sortData.surveyData.style);
    print(sortData.surveyData.timesWorn);
  }
}
