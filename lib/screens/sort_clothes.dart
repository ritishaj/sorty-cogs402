import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sorty/models/damage_marker.dart';
import 'package:sorty/models/manual_input_data.dart';
import 'package:sorty/models/sort_data.dart';
import 'package:sorty/models/survey_data.dart';
import 'package:sorty/widgets/damage_marker_dialog.dart';
import 'dart:io';
import 'package:sorty/services/sort_service.dart';

import 'package:sorty/screens/result_screen.dart';
import 'package:uuid/uuid.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SortClothesScreen extends StatefulWidget {
  const SortClothesScreen({super.key});

  @override
  State<SortClothesScreen> createState() => _SortClothesScreenState();
}

class _SortClothesScreenState extends State<SortClothesScreen> {
  List<File?> _images = [null, null, null]; // [front, back, tag]
  List<List<DamageMarker>> _damageMarkers = [[], [], []]; // Damage markers for each image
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
  bool _isSurveyExpanded = true;
  final _priceController = TextEditingController();
  bool _priceUnknown = false;
  String? _price = '';
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    
    // Add listeners to text controllers to ensure state updates when controller values change
    _brandController.addListener(() {
      if (!_brandUnknown) {
        setState(() {
          _brandName = _brandController.text;
        });
      }
    });
    
    _priceController.addListener(() {
      if (!_priceUnknown) {
        setState(() {
          _price = _priceController.text;
        });
      }
    });
  }

  @override
  void dispose() {
    _brandController.dispose();
    _priceController.dispose();
    super.dispose();
  }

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
          // Clear damage markers when replacing an image
          if (_images[step] != null) {
            _damageMarkers[step] = [];
          }
          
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
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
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
                        Theme(
                          data: Theme.of(context).copyWith(
                            iconTheme: IconThemeData(
                              color: Colors.white,
                              size: 36, // Larger arrow size
                            ),
                          ),
                          child: ExpansionTile(
                            title: const Text('Survey (Optional)', style: TextStyle(color: Colors.white)),
                            initiallyExpanded: false,
                            iconColor: Colors.white,
                            collapsedIconColor: Colors.white,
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
                                            if (_brandUnknown) {
                                              _brandName = 'Unknown';
                                              _brandController.clear();
                                            } else {
                                              _brandName = _brandController.text.isEmpty ? '' : _brandController.text;
                                            }
                                            FocusScope.of(context).unfocus();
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
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      '7. What was the purchase price of this item?',
                                      style: TextStyle(color: Colors.white, fontSize: 16),
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: TextField(
                                            controller: _priceController,
                                            enabled: !_priceUnknown,
                                            style: const TextStyle(color: Colors.white),
                                            decoration: InputDecoration(
                                              hintText: 'Enter price',
                                              hintStyle: TextStyle(color: Colors.grey[600]),
                                            ),
                                            onChanged: (v) => setState(() => _price = v),
                                          ),
                                        ),
                                        Checkbox(
                                          value: _priceUnknown,
                                          onChanged: (v) => setState(() {
                                            _priceUnknown = v!;
                                            if (_priceUnknown) {
                                              _price = 'Unknown';
                                              _priceController.clear();
                                            } else {
                                              _price = _priceController.text.isEmpty ? '' : _priceController.text;
                                            }
                                            FocusScope.of(context).unfocus();
                                          }),
                                        ),
                                        const Text('Unknown', style: TextStyle(color: Colors.white)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Container(
                            width: 250, // Fixed width to prevent size changes
                            height: 60, // Fixed height
                            child: ElevatedButton(
                              onPressed: _validateAndSubmit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.pink[100],
                                foregroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                                // Add minimumSize to prevent the button from shrinking
                                minimumSize: Size(250, 60),
                              ),
                              child: _isSubmitting 
                                  ? Row(
                                      mainAxisAlignment: MainAxisAlignment.center, // Center the content
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.0,
                                            valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                                          ),
                                        ),
                                      ],
                                    )
                                  : const Center(child: Text('Submit Assessment')), // Wrap in Center for consistency
                            ),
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
    return Column(
      children: [
        const SizedBox(height: 16),
        Container(
          width: MediaQuery.of(context).size.width * 0.85, // Constrain width to prevent overflow
          padding: EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.pink[100]!.withOpacity(0.2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.pink[100]!, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.touch_app,
                color: Colors.pink[100],
                size: 20,
              ),
              SizedBox(width: 6),
              Flexible(
                child: const Text(
                  "Tap images to mark damage areas",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.2,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: 300,  // Increased from 250 to 300
          height: 250,  // Increased from 200 to 250
          child: Stack(
            children: [
              // Top position - centered
              Positioned(
                top: 0,
                left: 90,  // Adjusted to center with the new width
                child: _buildPreviewCircle(_images[0]!, 0),
              ),
              // Bottom left
              Positioned(
                bottom: 0,
                left: 10,  // Slightly adjusted for better spacing
                child: _buildPreviewCircle(_images[1]!, 1),
              ),
              // Bottom right
              Positioned(
                bottom: 0,
                right: 10,  // Slightly adjusted for better spacing
                child: _buildPreviewCircle(_images[2]!, 2),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewCircle(File image, int index) {
    final bool isTagImage = index == 2; // Check if this is the brand tag image
    
    return Stack(
      children: [
        // Main image container
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: !isTagImage && _damageMarkers[index].isEmpty ? [
              BoxShadow(
                color: Colors.pink[100]!.withOpacity(0.6),
                blurRadius: 8,
                spreadRadius: 1,
              )
            ] : null,
          ),
          child: ClipOval(
            child: Stack(
              children: [
                // Image
                SizedBox(
                  width: 120,
                  height: 120,
                  child: Image.file(
                    image,
                    fit: BoxFit.cover,
                  ),
                ),
                
                // Damage indicator overlay - only for non-tag images
                if (!isTagImage && _damageMarkers[index].isNotEmpty)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.pink.withOpacity(0.7),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${_damageMarkers[index].length}',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                shadows: [
                                  Shadow(
                                    offset: Offset(1, 1),
                                    blurRadius: 3.0,
                                    color: Colors.black,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.white,
                              size: 18,
                              shadows: [
                                Shadow(
                                  offset: Offset(1, 1),
                                  blurRadius: 3.0,
                                  color: Colors.black,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  
                // Semi-transparent overlay for tap action indicator - only for non-tag images
                if (!isTagImage)
                  Positioned.fill(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _showDamageMarkerDialog(image, index),
                        child: Ink(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                          ),
                          child: Container(),
                        ),
                      ),
                    ),
                  ),
                  
                // Label for brand tag image
                if (isTagImage)
                  Positioned.fill(
                    child: Center(
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Brand Tag',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        
        // Add Damage Marker Button with text - only for non-tag images with no existing damage markers
        if (!isTagImage && _damageMarkers[index].isEmpty)
          Positioned(
            bottom: 10,
            right: 10,
            left: 10,
            child: Center(
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.hardEdge,
                child: InkWell(
                  onTap: () => _showDamageMarkerDialog(image, index),
                  child: Container(
                    width: 100, // Further reduced width to prevent overflow
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.pink[100]!.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.8), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 5,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_circle_outline,
                          color: Colors.white,
                          size: 12,
                        ),
                        Text(
                          'ADD DAMAGE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        
        // Edit Photo Button
        Positioned(
          top: 0,
          right: 0,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _showImageSourceDialog(index),
              customBorder: CircleBorder(),
              child: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  shape: BoxShape.circle,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.edit,
                      size: 18,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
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
                onChanged: (v) {
                  onChanged(v);
                  FocusScope.of(context).unfocus();
                },
                activeColor: Colors.pink[200],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  void _validateAndSubmit() {
    print('BUTTON DEBUG: _validateAndSubmit called');
    // Check if any survey fields were filled but not all (only validate if user started the survey)
    bool partialSurvey = _selectedReason != null || 
                         _selectedTimeOwning != null || 
                         (_brandName != null && _brandName!.isNotEmpty) || 
                         _isThrifted != null || 
                         _selectedStyle != null || 
                         _selectedTimesWorn != null ||
                         (_price != null && _price!.isNotEmpty);
    
    bool completeSurvey = _selectedReason != null &&
                         _selectedTimeOwning != null &&
                         (_brandName != null && _brandName!.isNotEmpty) &&
                         _isThrifted != null &&
                         _selectedStyle != null &&
                         _selectedTimesWorn != null &&
                         (_price != null && _price!.isNotEmpty);
    
    // If user started filling the survey but didn't complete it
    if (partialSurvey && !completeSurvey) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all survey questions or leave them all blank')),
      );
      return;
    }
    
    // Print out all selected data
    print('\n===== SELECTED DATA =====');
    print('Survey Data:');
    print('- Reason: ${_selectedReason ?? "Not provided"}');
    print('- Time Owning: ${_selectedTimeOwning ?? "Not provided"}');
    print('- Brand: ${(_brandName != null && _brandName!.isNotEmpty) ? _brandName : "Not provided"}');
    print('- Thrifted: ${_isThrifted == null ? "Not provided" : (_isThrifted! ? "Yes" : "No")}');
    print('- Style: ${_selectedStyle ?? "Not provided"}');
    print('- Times Worn: ${_selectedTimesWorn ?? "Not provided"}');
    print('- Price: ${(_price != null && _price!.isNotEmpty) ? _price : "Not provided"}');
    
    print('\nDamage Markers:');
    for (int i = 0; i < _damageMarkers.length; i++) {
      String imageType = i == 0 ? "Front" : (i == 1 ? "Back" : "Tag");
      print('- $imageType Image: ${_damageMarkers[i].length} damage markers');
      
      for (int j = 0; j < _damageMarkers[i].length; j++) {
        DamageMarker marker = _damageMarkers[i][j];
        String severityText = marker.severityLevel != null 
            ? "(Severity: ${marker.severityLevel})" 
            : "";
        print('  ${j + 1}. ${marker.damageType} $severityText');
      }
    }
    print('==========================\n');
    
    // Proceed with data submission
    _submitAllData();
  }

  void _submitAllData() {
    print('BUTTON DEBUG: _submitAllData started');
    // Set loading state to true before starting the upload
    setState(() {
      _isSubmitting = true;
    });
    print('BUTTON DEBUG: _isSubmitting set to true: $_isSubmitting');
    
    // Get all damage markers from all images
    List<DamageMarker> allMarkers = [
      ..._damageMarkers[0],
      ..._damageMarkers[1],
      ..._damageMarkers[2],
    ];
    
    // Calculate tear-related properties from the markers
    final hasTears = allMarkers.any((m) => m.damageType == 'Tear');
    final tearCount = hasTears ? allMarkers.where((m) => m.damageType == 'Tear').length : 0;
    
    // Calculate if tears are more than 2
    final tearsMoreThan2 = hasTears ? tearCount > 2 : false;
    
    // Create ManualInputData using the factory method
    final manualInputData = ManualInputData.fromMarkers(
      damage: allMarkers.isNotEmpty, // Damage exists if there are any markers
      markers: allMarkers,
      tearsMoreThan2: tearsMoreThan2,
      tearsSizeMoreThan3: false, // Default to false if we can't determine from markers
      seamBreakageSizeMoreThan5: false, // Default to false if we can't determine from markers
    );
    
    // Check if survey is complete
    bool completeSurvey = _selectedReason != null &&
                         _selectedTimeOwning != null &&
                         (_brandName != null && _brandName!.isNotEmpty) &&
                         _isThrifted != null &&
                         _selectedStyle != null &&
                         _selectedTimesWorn != null &&
                         (_price != null && _price!.isNotEmpty);
    
    // Create survey data only if complete
    SurveyData? surveyData = completeSurvey 
        ? SurveyData(
            reason: _selectedReason!,
            timeOwning: _selectedTimeOwning!,
            brand: _brandName!,
            thrifted: _isThrifted!,
            style: _selectedStyle!,
            timesWorn: _selectedTimesWorn!,
            price: _price!,
          )
        : null;
    
    // Generate a unique ID for this sort session
    final String sortId = const Uuid().v4();
    
    SortData sortData = SortData(
      sid: sortId,
      front: _images[0] != null ? XFile(_images[0]!.path) : null,
      back: _images[1] != null ? XFile(_images[1]!.path) : null,
      tag: _images[2] != null ? XFile(_images[2]!.path) : null,
      surveyData: surveyData ?? SurveyData(
        reason: 'Not provided',
        timeOwning: 'Not provided',
        brand: 'Not provided',
        thrifted: false,
        style: 'Not provided',
        timesWorn: 'Not provided',
        price: 'Not provided',
      ),
      manualInputData: manualInputData,
      price: 0,
      decision: '',
      conditionScore: 0,
    );
    
    print('BUTTON DEBUG: About to call SortService.storeSortData');
    
    // Store the sort data to Firebase
    SortService.storeSortData(sortData).then((success) async {
      print('BUTTON DEBUG: SortService.storeSortData completed with success: $success');
      print('BUTTON DEBUG: _isSubmitting should still be true: $_isSubmitting');
      
      if (success) {
        print('Sort data stored successfully in Firebase');
        
        // If there are marked images, upload them as well
        final markedImages = DamageMarkerCache.getAllMarkedImages();
        if (markedImages.any((img) => img != null)) {
          print('BUTTON DEBUG: About to upload marked images');
          try {
            // Get current user ID
            final userId = FirebaseAuth.instance.currentUser?.uid;
            if (userId != null) {
              // Upload the marked images
              await SortService.uploadMarkedImages(
                sortId: sortId,
                userId: userId,
                markedImages: markedImages,
                imageTypes: ['front', 'back', 'tag'],
              );
              print('BUTTON DEBUG: Marked images uploaded successfully');
              print('BUTTON DEBUG: _isSubmitting should still be true: $_isSubmitting');
            }
          } catch (e) {
            print('Error uploading marked images: $e');
          } finally {
            // Clear the cached marked images
            DamageMarkerCache.clearAll();
          }
        }
      } else {
        print('Failed to store sort data in Firebase');
        // Show error message to user
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save data to cloud - proceeding anyway')),
        );
      }
      
      print('BUTTON DEBUG: About to navigate to ResultScreen');
      print('BUTTON DEBUG: _isSubmitting before navigation: $_isSubmitting');
      
      // Continue with navigation to results screen - don't reset _isSubmitting here
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ResultScreen(sortData: sortData),
          ),
        );
      }
      
    }).catchError((error) {
      // Handle any errors and reset the loading state
      print('BUTTON DEBUG: Error in submitAllData: $error');
      if (mounted) {
        setState(() {
          // _isSubmitting = false;
        });
        print('BUTTON DEBUG: _isSubmitting reset to false due to error: $_isSubmitting');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred while submitting data')),
        );
      }
    });
  }

  // Add method to show damage marker dialog
  void _showDamageMarkerDialog(File image, int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return DamageMarkerDialog(
          imageFile: image,
          existingMarkers: _damageMarkers[index],
          imageIndex: index,
          onSaveMarkers: (markers) {
            setState(() {
              _damageMarkers[index] = markers;
            });
          },
        );
      },
    );
  }
}
