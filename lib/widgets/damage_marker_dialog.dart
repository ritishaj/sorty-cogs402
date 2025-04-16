import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:sorty/models/damage_marker.dart';
import 'package:sorty/services/sort_service.dart';
import 'dart:ui' as ui;

class DamageMarkerDialog extends StatefulWidget {
  final File imageFile;
  final List<DamageMarker> existingMarkers;
  final int imageIndex;
  final Function(List<DamageMarker>) onSaveMarkers;

  const DamageMarkerDialog({
    Key? key,
    required this.imageFile,
    required this.existingMarkers,
    required this.imageIndex,
    required this.onSaveMarkers,
  }) : super(key: key);

  @override
  State<DamageMarkerDialog> createState() => _DamageMarkerDialogState();
}

class _DamageMarkerDialogState extends State<DamageMarkerDialog> {
  List<DamageMarker> _markers = [];
  int _nextMarkerId = 1;
  bool _isDrawing = false;
  Offset? _currentPosition;
  double _currentRadius = 30.0;
  Key _repaintKey = UniqueKey();
  
  // Add a GlobalKey to capture the image with markers
  final GlobalKey _imageKey = GlobalKey();
  
  final List<String> _damageTypes = [
    'Stain',
    'Damaged Text',
    'Shrinkage',
    'Faded Colour',
    'Pilling',
    'Seam Breakage',
    'Tear',
    'Missing Button'
  ];
  
  // Damage types that need severity rating
  final List<String> _damageTypesWithSeverity = [
    'Stain',
    'Damaged Text',
    'Shrinkage',
    'Faded Colour',
    'Pilling',
  ];

  @override
  void initState() {
    super.initState();
    _markers = List.from(widget.existingMarkers);
    if (_markers.isNotEmpty) {
      _nextMarkerId = _markers.map((m) => m.id).reduce((a, b) => a > b ? a : b) + 1;
    }
  }
  
  // Show severity level dialog for specific damage types
  Future<int?> _showSeverityDialog(String damageType, int markerId) async {
    final titles = {
      'Stain': 'Rate the condition of stains',
      'Damaged Text': 'Rate the condition of damaged text',
      'Shrinkage': 'Rate the amount of shrinkage',
      'Faded Colour': 'Rate the level of color fading',
      'Pilling': 'Rate the pilling level',
    };
    
    final options = damageType == 'Pilling' 
      ? [
          {'text': '1 - Heavy pilling', 'value': 1},
          {'text': '2 - Moderate pilling', 'value': 2},
          {'text': '3 - Light pilling', 'value': 3},
        ]
      : [
          {'text': '1 - Severe', 'value': 1},
          {'text': '2 - Significant', 'value': 2},
          {'text': '3 - Moderate', 'value': 3},
          {'text': '4 - Minor', 'value': 4},
        ];
    
    return await showDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: Text(
            titles[damageType] ?? 'Rate Severity',
            style: TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
          content: Container(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'For area #$markerId',
                  style: TextStyle(color: Colors.grey[400], fontSize: 14),
                ),
                const SizedBox(height: 16),
                ...options.map((option) {
                  return RadioListTile<int>(
                    title: Text(
                      option['text'] as String,
                      style: TextStyle(color: Colors.white),
                    ),
                    value: option['value'] as int,
                    groupValue: null, // No initial selection
                    activeColor: Colors.pink[100],
                    onChanged: (value) {
                      Navigator.of(context).pop(value);
                    },
                  );
                }).toList(),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Skip', style: TextStyle(color: Colors.white)),
              onPressed: () {
                Navigator.of(context).pop(null);
              },
            ),
          ],
        );
      },
    );
  }

  // Show damage type selection dialog
  Future<void> _showDamageTypeDialog(DamageMarker marker) async {
    final bool isNewMarker = marker.damageType == 'Unlabeled';
    
    final String? selectedType = await showDialog<String>(
      context: context,
      barrierDismissible: false, // User must select or cancel
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: Text(
            'Select Damage Type',
            style: TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
          content: Container(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'For area #${marker.id}',
                  style: TextStyle(color: Colors.grey[400], fontSize: 14),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: _damageTypes.map((type) {
                    return ChoiceChip(
                      label: Text(type),
                      selected: false,
                      selectedColor: Colors.pink[100],
                      backgroundColor: Colors.grey[800],
                      labelStyle: TextStyle(color: Colors.white),
                      onSelected: (selected) {
                        if (selected) {
                          Navigator.of(context).pop(type);
                        }
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel', style: TextStyle(color: Colors.white)),
              onPressed: () {
                // For new markers, remove them from the list before closing the dialog
                if (isNewMarker) {
                  // Create a reference to the dialog's state to update after dialog closes
                  final dialogState = context.findAncestorStateOfType<_DamageMarkerDialogState>();
                  
                  // Close the dialog first
                  Navigator.of(context).pop(null);
                  
                  // Then trigger a state update on the parent right after dialog is gone
                  if (dialogState != null && dialogState.mounted) {
                    // We use a delayed call to make sure we don't interfere with dialog dismissal
                    Future.delayed(Duration.zero, () {
                      dialogState.setState(() {
                        dialogState._markers.removeWhere((m) => m.id == marker.id);
                        dialogState._repaintKey = UniqueKey();
                      });
                    });
                  }
                  return; // Return early to avoid the normal dialog close path
                }
                
                // For existing markers
                Navigator.of(context).pop(null);
              },
            ),
          ],
        );
      },
    );

    // If we still have a selected type, update the marker
    if (selectedType != null) {
      // Check if we need to show a severity dialog
      int? severityLevel;
      if (_damageTypesWithSeverity.contains(selectedType)) {
        severityLevel = await _showSeverityDialog(selectedType, marker.id);
      }
      
      // Create a temporary copy of the markers list
      final List<DamageMarker> updatedMarkers = List.from(_markers);
      final index = updatedMarkers.indexWhere((m) => m.id == marker.id);
      
      if (index != -1) {
        // Update the marker in the temporary list
        updatedMarkers[index] = DamageMarker(
          id: marker.id,
          position: marker.position,
          radius: marker.radius,
          damageType: selectedType,
          imageIndex: widget.imageIndex,
          severityLevel: severityLevel,
        );
        
        // Update the state with the new list to force a complete rebuild
        setState(() {
          _markers = updatedMarkers;
        });
      }
    } else {
      // Dialog was canceled, double-check that new markers are removed
      if (isNewMarker) {
        // For safety, make sure we remove the marker (in case the dialog action didn't work)
        setState(() {
          final beforeLength = _markers.length;
          _markers.removeWhere((m) => m.id == marker.id);
          _repaintKey = UniqueKey(); // Force repaint
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.black,
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Mark Damage Areas',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap and drag to circle damage areas',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Flexible(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: GestureDetector(
                  onPanStart: (details) {
                    setState(() {
                      _isDrawing = true;
                      _currentPosition = Offset(
                        details.localPosition.dx,
                        details.localPosition.dy,
                      );
                      _currentRadius = 30.0;
                    });
                  },
                  onPanUpdate: (details) {
                    if (_isDrawing && _currentPosition != null) {
                      final dx = details.localPosition.dx - _currentPosition!.dx;
                      final dy = details.localPosition.dy - _currentPosition!.dy;
                      setState(() {
                        _currentRadius = math.sqrt(dx * dx + dy * dy);
                        if (_currentRadius < 20) _currentRadius = 20;
                      });
                    }
                  },
                  onPanEnd: (details) {
                    if (_isDrawing && _currentPosition != null) {
                      // Create a new marker with a temporary damage type
                      final newMarker = DamageMarker(
                        id: _nextMarkerId,
                        position: _currentPosition!,
                        radius: _currentRadius,
                        damageType: 'Unlabeled', // Temporary value
                        imageIndex: widget.imageIndex,
                      );
                      
                      setState(() {
                        _markers.add(newMarker);
                        _nextMarkerId++;
                        _isDrawing = false;
                        _currentPosition = null;
                      });
                      
                      // Show damage type selection dialog immediately
                      _showDamageTypeDialog(newMarker);
                    }
                  },
                  onTapDown: (details) {
                    // Check if user tapped on an existing marker to edit it
                    for (var marker in _markers) {
                      final dx = details.localPosition.dx - marker.position.dx;
                      final dy = details.localPosition.dy - marker.position.dy;
                      final distance = math.sqrt(dx * dx + dy * dy);
                      
                      if (distance <= marker.radius) {
                        _showDamageTypeDialog(marker);
                        break;
                      }
                    }
                  },
                  child: RepaintBoundary(
                    key: _imageKey,
                    child: Stack(
                      children: [
                        AspectRatio(
                          aspectRatio: 3/4, // Fixed 3:4 aspect ratio (width:height)
                          child: Container(
                            width: double.infinity,
                            height: double.infinity,
                            child: Image.file(
                              widget.imageFile,
                              fit: BoxFit.cover, // Use cover to crop if needed
                              alignment: Alignment.center, // Center the image
                            ),
                          ),
                        ),
                        AspectRatio(
                          aspectRatio: 3/4, // Match the same aspect ratio for the painter
                          child: CustomPaint(
                            key: _repaintKey,
                            size: Size.infinite,
                            painter: DamageMarkerPainter(
                              markers: _markers,
                              currentPosition: _currentPosition,
                              currentRadius: _currentRadius,
                              isDrawing: _isDrawing,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: () {
                    if (_markers.isNotEmpty) {
                      setState(() {
                        _markers.removeLast();
                      });
                    }
                  },
                  child: Text('Undo', style: TextStyle(color: Colors.white)),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _markers.clear();
                    });
                  },
                  child: const Text('Clear All', style: TextStyle(color: Colors.white)),
                ),
                ElevatedButton(
                  onPressed: () {
                    // Check if any markers are still unlabeled
                    final hasUnlabeled = _markers.any((m) => m.damageType == 'Unlabeled');
                    
                    if (hasUnlabeled) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please label all damage areas before saving')),
                      );
                      return;
                    }
                    
                    // Capture the image with markers for dataset
                    _captureMarkedImage();
                    
                    widget.onSaveMarkers(_markers);
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink[100],
                    foregroundColor: Colors.black,
                  ),
                  child: const Text('Save'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  // New method to capture the image with damage markers
  Future<void> _captureMarkedImage() async {
    try {
      final markedImage = await SortService.captureMarkedImage(_imageKey);
      if (markedImage != null) {
        // Store the captured image in a temporary variable - the parent component
        // will handle the actual uploading via SortService.uploadMarkedImages
        DamageMarkerCache.setMarkedImage(widget.imageIndex, markedImage);
        print('Captured image with markers for index ${widget.imageIndex}');
      }
    } catch (e) {
      print('Error capturing image with markers: $e');
    }
  }
}

// Helper class to store captured marked images between components
class DamageMarkerCache {
  static final Map<int, ui.Image> _markedImages = {};
  
  static void setMarkedImage(int index, ui.Image image) {
    _markedImages[index] = image;
  }
  
  static ui.Image? getMarkedImage(int index) {
    return _markedImages[index];
  }
  
  static List<ui.Image?> getAllMarkedImages() {
    return [
      _markedImages[0],
      _markedImages[1],
      _markedImages[2],
    ];
  }
  
  static void clearAll() {
    _markedImages.clear();
  }
}

class DamageMarkerPainter extends CustomPainter {
  final List<DamageMarker> markers;
  final Offset? currentPosition;
  final double currentRadius;
  final bool isDrawing;

  DamageMarkerPainter({
    required this.markers,
    this.currentPosition,
    required this.currentRadius,
    required this.isDrawing,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw existing markers
    for (var i = 0; i < markers.length; i++) {
      final mark = markers[i];
      final isUnlabeled = mark.damageType == 'Unlabeled';
      
      // Draw circle
      final paint = Paint()
        ..color = isUnlabeled
          ? Colors.grey.withOpacity(0.3) // Dim unlabeled markers
          : Colors.pink.withOpacity(0.3) // Normal marker
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(
        Offset(mark.position.dx, mark.position.dy),
        mark.radius,
        paint,
      );
      
      // Draw border
      final borderPaint = Paint()
        ..color = isUnlabeled
          ? Colors.grey // Dim unlabeled marker border
          : Colors.pink // Normal marker border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      
      canvas.drawCircle(
        Offset(mark.position.dx, mark.position.dy),
        mark.radius,
        borderPaint,
      );
      
      // Draw number label
      final textPainter = TextPainter(
        text: TextSpan(
          text: '${mark.id}',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                offset: Offset(1, 1),
                blurRadius: 2,
                color: Colors.black,
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          mark.position.dx - textPainter.width / 2,
          mark.position.dy - textPainter.height / 2,
        ),
      );
      
      // Draw the damage type label for labeled markers
      if (!isUnlabeled) {
        // Determine what text to show (include severity level if available)
        String labelText = mark.damageType;
        if (mark.severityLevel != null) {
          // For Pilling, show different text
          if (mark.damageType == 'Pilling') {
            final levelText = mark.severityLevel == 1 ? 'Heavy' 
                            : mark.severityLevel == 2 ? 'Moderate' 
                            : 'Light';
            labelText += ' ($levelText)';
          } else {
            // For other damage types
            final levelText = mark.severityLevel == 1 ? 'Severe' 
                            : mark.severityLevel == 2 ? 'Significant' 
                            : mark.severityLevel == 3 ? 'Moderate' 
                            : 'Minor';
            labelText += ' ($levelText)';
          }
        }
        
        // Background rect for damage type text
        final textSpan = TextSpan(
          text: labelText,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        );
        
        final damageTextPainter = TextPainter(
          text: textSpan,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
        );
        
        damageTextPainter.layout();
        
        // Draw background for text with higher contrast
        final textBackgroundRect = Rect.fromCenter(
          center: Offset(
            mark.position.dx,
            mark.position.dy + mark.radius + damageTextPainter.height / 2 + 2,
          ),
          width: damageTextPainter.width + 8,
          height: damageTextPainter.height + 4,
        );
        
        final backgroundPaint = Paint()
          ..color = Colors.black.withOpacity(0.8) // Higher opacity for better contrast
          ..style = PaintingStyle.fill;
        
        // First draw a slightly larger background for "outline" effect
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            textBackgroundRect.inflate(1.0), // Slightly larger rect for outline
            const Radius.circular(2)
          ),
          Paint()..color = Colors.pink.withOpacity(0.7),
        );
        
        // Then draw the actual background
        canvas.drawRRect(
          RRect.fromRectAndRadius(textBackgroundRect, const Radius.circular(2)),
          backgroundPaint,
        );
        
        // Draw text
        damageTextPainter.paint(
          canvas,
          Offset(
            mark.position.dx - damageTextPainter.width / 2,
            mark.position.dy + mark.radius + 2,
          ),
        );
      }
    }
    
    // Draw current marker being created
    if (isDrawing && currentPosition != null) {
      final paint = Paint()
        ..color = Colors.grey.withOpacity(0.3)
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(
        Offset(currentPosition!.dx, currentPosition!.dy),
        currentRadius,
        paint,
      );
      
      final borderPaint = Paint()
        ..color = Colors.grey
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      
      canvas.drawCircle(
        Offset(currentPosition!.dx, currentPosition!.dy),
        currentRadius,
        borderPaint,
      );
    }
  }

  @override
  bool shouldRepaint(DamageMarkerPainter oldDelegate) {
    return oldDelegate.markers != markers ||
        oldDelegate.currentPosition != currentPosition ||
        oldDelegate.currentRadius != currentRadius ||
        oldDelegate.isDrawing != isDrawing;
  }
} 