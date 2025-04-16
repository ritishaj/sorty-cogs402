import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sorty/models/sort_data.dart';
import 'dart:io';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/screens/map.dart';
import 'package:sorty/services/sort_service.dart';
import 'package:url_launcher/url_launcher.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.sortData
  });

  final SortData sortData;

  // get the estimated price of an item given the path of its photo
  Future<int> getEstimatedPrice(XFile img) async {
    return 0;
  }

  /// decision tree logic
  /// 
  /// input:
  /// - a SortData object
  /// 
  /// output:
  /// - void
  Future<SortData> setScoreAndActionAndPrice(SortData sortData) async {
    int finalPrice = 6;
    String finalDecision = '';
    int finalConditionScore = 6;

    //  Is there damage?
    if(sortData.manualInputData.damage){ // If yes, then ask more question
      Set<String> typeADamage = <String>{};
      Set<String> typeBDamage = <String>{};

      for(String damage in sortData.manualInputData.damageType!){
        switch(damage){
          // If the damage is: Stain, Damaged Text, Shrinkage, or Faded Colour, then type A: not repairable.
          case 'Stain':
            typeADamage.add(damage);
            break;
          case 'Damaged Text':
            typeADamage.add(damage);
            break;
          case 'Shrinkage':
            typeADamage.add(damage);
            break;
          case 'Faded Colour':
            typeADamage.add(damage);
            break;
          // If damage is: Tear, Missing Button, Seam Breakage, or Pilling then type B: repairable.
          default:
            typeBDamage.add(damage);
        }
      }

      // What is the level of Stains, Damaged Text, Shrinkage, or Faded Colour?
      
      // If damage is shrinkage at any level, then donate
      if(sortData.manualInputData.damageType!.contains('Shrinkage')){
        // Default to damage level 2 if not specified or null
        int shrinkageDamageLevel = sortData.manualInputData.shrinkageDamageLevel ?? 2;
        
        if(shrinkageDamageLevel < finalConditionScore){
          finalConditionScore = shrinkageDamageLevel;
          finalDecision = 'Donate';
          finalPrice = await getEstimatedPrice(sortData.front!);
        }
      }

      // if damage is stain
      if(sortData.manualInputData.damageType!.contains('Stain')){
        // Default to damage level 2 if not specified or null
        int stainDamageLevel = sortData.manualInputData.stainDamageLevel ?? 2;
        
        // If condition equals 4, then run it through google api and find out how much did the original item cost
        if(stainDamageLevel == 4){
          int price  = await getEstimatedPrice(sortData.front!);

          if(price > 20){
            // If original item cost was higher than $20 then resell
            if(4 < finalConditionScore){
              finalConditionScore = 4;
              finalDecision = 'Resell';
              finalPrice = price;
            }
          }else{
            // If original item cost was less then $20 then donate
            if(4 < finalConditionScore){
              finalConditionScore = 4;
              finalDecision = 'Donate';
              finalPrice = price;
            }
          }
        }

        // If condition equals 3, then donate
        if(stainDamageLevel == 3){
          if(3 < finalConditionScore){
            finalConditionScore = 3;
            finalDecision = 'Donate';
            finalPrice = await getEstimatedPrice(sortData.front!);
          }
        }

        // If conditions equals 2 or less, then recycle
        if(stainDamageLevel <= 2){
          if(stainDamageLevel < finalConditionScore){
            finalConditionScore = stainDamageLevel;
            finalDecision = 'Recycle';
            finalPrice = await getEstimatedPrice(sortData.front!);
          }
        }
      }

      // if damage is Damaged Text
      if(sortData.manualInputData.damageType!.contains('Damaged Text')){
        // Default to damage level 2 if not specified or null
        int textDamageLevel = sortData.manualInputData.textDamageLevel ?? 2;
        
        // If condition equals 4, then run it through google api and find out how much did the original item cost
        if(textDamageLevel == 4){
          int price  = await getEstimatedPrice(sortData.front!);

          if(price > 20){
            // If original item cost was higher than $20 then resell
            if(4 < finalConditionScore){
              finalConditionScore = 4;
              finalDecision = 'Resell';
              finalPrice = price;
            }
          }else{
            // If original item cost was less then $20 then donate
            if(4 < finalConditionScore){
              finalConditionScore = 4;
              finalDecision = 'Donate';
              finalPrice = price;
            }
          }
        }

        // If condition equals 3, then donate
        if(textDamageLevel == 3){
          if(3 < finalConditionScore){
            finalConditionScore = 3;
            finalDecision = 'Donate';
            finalPrice = await getEstimatedPrice(sortData.front!);
          }
        }

        // If conditions equals 2 or less, then recycle
        if(textDamageLevel <= 2){
          if(textDamageLevel < finalConditionScore){
            finalConditionScore = textDamageLevel;
            finalDecision = 'Recycle';
            finalPrice = await getEstimatedPrice(sortData.front!);
          }
        }
      }

      // if damage is faded color
      if(sortData.manualInputData.damageType!.contains('Faded Colour')){
        // Default to damage level 2 if not specified or null
        int fadedColourDamageLevel = sortData.manualInputData.fadedColourDamageLevel ?? 2;
        
        // If condition equals 4, then run it through google api and find out how much did the original item cost
        if(fadedColourDamageLevel == 4){
          int price  = await getEstimatedPrice(sortData.front!);

          if(price > 20){
            // If original item cost was higher than $20 then resell
            if(4 < finalConditionScore){
              finalConditionScore = 4;
              finalDecision = 'Resell';
              finalPrice = price;
            }
          }else{
            // If original item cost was less then $20 then donate
            if(4 < finalConditionScore){
              finalConditionScore = 4;
              finalDecision = 'Donate';
              finalPrice = price;
            }
          }
        }

        // If condition equals 3, then donate
        if(fadedColourDamageLevel == 3){
          if(3 < finalConditionScore){
            finalConditionScore = 3;
            finalDecision = 'Donate';
            finalPrice = await getEstimatedPrice(sortData.front!);
          }
        }

        // If conditions equals 2 or less, then recycle
        if(fadedColourDamageLevel <= 2){
          if(fadedColourDamageLevel < finalConditionScore){
            finalConditionScore = fadedColourDamageLevel;
            finalDecision = 'Recycle';
            finalPrice = await getEstimatedPrice(sortData.front!);
          }
        }
      }
      
      // If the damage is: Tear, what is the number tears?
      if(sortData.manualInputData.damageType!.contains('Tear')){
        // If tears equal to or less than 2, then ask the size of the tears
        if(!sortData.manualInputData.tearsMoreThan2!){
          // If the size is equal to or less than 3 cm long or in diameter, then condition equals 3 and suggest repair
          if(!sortData.manualInputData.tearsSizeMoreThan3!){
            if(3 < finalConditionScore){
              finalConditionScore = 3;
              finalDecision = 'Repair';
              finalPrice = await getEstimatedPrice(sortData.front!);
            }
          }else{
            // If size is greater than 3 cm long or in diameter, then condition equal 2 and suggest recycle
            if(2 < finalConditionScore){
              finalConditionScore = 2;
              finalDecision = 'Recycle';
              finalPrice = await getEstimatedPrice(sortData.front!);
            }
          }
        }else{
          // If more than 2 tears, then condition equals 1 and suggests recycle
          if(1 < finalConditionScore){
            finalConditionScore = 1;
            finalDecision = 'Recycle';
            finalPrice = await getEstimatedPrice(sortData.front!);
          }
        }
      }

      // If Missing Button, then condition equals 3, and suggest repair
      if(sortData.manualInputData.damageType!.contains('Missing Button')){
        if(3 < finalConditionScore){
          finalConditionScore = 3;
          finalDecision = 'Repair';
          finalPrice = await getEstimatedPrice(sortData.front!);
        }
      }

      // If damage is Seam Breakage, what is the size of the seam breakage?
      if(sortData.manualInputData.damageType!.contains('Seam Breakage')){
        // If the size is equal to or less than 5 cm long then condition score is 3 and repair
        if(!sortData.manualInputData.seamBreakageSizeMoreThan5!){
          if(3 < finalConditionScore){
            finalConditionScore = 3;
            finalDecision = 'Repair';
            finalPrice = await getEstimatedPrice(sortData.front!);
          }
        }else{
          // If size is greater than 5 cm long then score is 2 and recycle
          if(2 < finalConditionScore){
            finalConditionScore = 2;
            finalDecision = 'Recycle';
            finalPrice = await getEstimatedPrice(sortData.front!);
          }
        }
      }

      // If damage is: Pilling, what is the level of pilling?
      if(sortData.manualInputData.damageType!.contains('Pilling')){
        // Default to damage level 2 if not specified or null
        int pillingLevel = sortData.manualInputData.pillinglevel ?? 2;
        
        if(pillingLevel < finalConditionScore){
          finalConditionScore = pillingLevel;
          finalDecision = pillingLevel == 1 ? 'Recycle' : 'Repair';
          finalPrice = await getEstimatedPrice(sortData.front!);
        }
      }

      // If the damage count is 2 for type A and type B, then donate
      if(sortData.manualInputData.damageType!.length == 2){
        if(typeADamage.isNotEmpty && typeBDamage.isNotEmpty){
          sortData.conditionScore = finalConditionScore;
          sortData.decision = 'Donate';
          sortData.price = finalPrice;
          return sortData;
        }
      }

      // If damage count is equal to or greater than 3 for type A and type B, then recycle
      if(sortData.manualInputData.damageType!.length >= 3){
        if(typeADamage.isNotEmpty && typeBDamage.isNotEmpty){
          sortData.conditionScore = finalConditionScore;
          sortData.decision = 'Recycle';
          sortData.price = finalPrice;
          return sortData;
        }
      }

      // return the result
      sortData.price = finalPrice;
      sortData.decision = finalDecision;
      sortData.conditionScore = finalConditionScore;

      return sortData;
    }else{
      // If no, then condition score = 5 (excellent like new), run it through google api and find out how much did the original item cost
      int price  = await getEstimatedPrice(sortData.front!);

      if(price > 20){
        // If original item cost was higher than $20 then resell
        sortData.conditionScore = 5;
        sortData.decision = 'Resell';
        sortData.price = price;
        return sortData;
      }else{
        // If original item cost was smaller then $20 then donate
        sortData.conditionScore = 5;
        sortData.decision = 'Donate';
        sortData.price = price;
        return sortData;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return FutureBuilder(
      future: setScoreAndActionAndPrice(sortData),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (snapshot.hasData) {
          return Scaffold(
            backgroundColor: const Color(0xFFFFF3E0), // Light peachy background
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    const Text(
                      'We recommend you...',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D2D2D),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCE4EC), // Light pink background
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: screenWidth * 0.3,
                            height: screenWidth * 0.3,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.black, width: 2),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.file(
                                File(sortData.front!.path),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sortData.decision,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2D2D2D),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  "Condition: ${sortData.conditionScore}",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Color(0xFF757575),
                                  ),
                                ),
                                Text(
                                  "Price: ${sortData.price}",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Color(0xFF757575),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildActionButton(
                      'ACCEPT',
                      const Color(0xFFB39DDB),
                      () => _showAcceptanceDialog(context),
                    ),
                    const SizedBox(height: 16),
                    _buildActionButton(
                      'REJECT',
                      const Color(0xFFDEB887),
                      () {
                        _showRejectionDialog(context);
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        } else {
          return const Center(child: Text("No data available"));
        }
      },
    );
  }

  Widget _buildActionButton(
    String text,
    Color backgroundColor,
    VoidCallback onPressed, {
    IconData? icon,
    bool showSocialIcons = false,
  }) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: const Color(0xFF2D2D2D)),
              const SizedBox(width: 8),
            ],
            if (showSocialIcons) ...[
              const Icon(Icons.facebook, color: Color(0xFF2D2D2D)),
              const SizedBox(width: 8),
              const Icon(Icons.camera_alt, color: Color(0xFF2D2D2D)),
              const SizedBox(width: 8),
            ],
            Text(
              text,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2D2D2D),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Add new method to show acceptance dialog
  void _showAcceptanceDialog(BuildContext context) {
    // First check if the decision is recycle
    if (sortData.decision == 'Recycle') {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: const Color(0xFFFFF3E0),
            title: const Text(
              'Consider Upcycling!',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D2D2D),
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Before checking the map and seeing where you can recycle your item, have you considered upcycling?',
                  style: TextStyle(
                    color: Color(0xFF2D2D2D),
                  ),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () async {
                    final url = Uri.parse('https://greensuggest.com/product/#download-app');
                    if (await canLaunchUrl(url)) {
                      await launchUrl(url);
                    }
                  },
                  child: const Text(
                    'Learn more about upcycling options',
                    style: TextStyle(
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                child: const Text(
                  'Continue to Map',
                  style: TextStyle(color: Color(0xFF757575)),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                  _showOriginalAcceptanceDialog(context);
                },
              ),
            ],
          );
        },
      );
    } else {
      _showOriginalAcceptanceDialog(context);
    }
  }

  // Move the original dialog logic to a separate method
  void _showOriginalAcceptanceDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFFF3E0),
          title: const Text(
            'Thank you!',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D2D2D),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Thank you for using Sorty, you have helped save the planet!',
                style: TextStyle(
                  color: Color(0xFF2D2D2D),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Would you like to see where you can take your clothes?',
                style: TextStyle(
                  color: Color(0xFF2D2D2D),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text(
                'Close',
                style: TextStyle(color: Color(0xFF757575)),
              ),
              onPressed: () {
                SortService.updateSortData(
                  sortData.sid,
                  {
                    'conditionScore': sortData.conditionScore,
                    'decision': sortData.decision
                  }
                ).then((success) {
                  if (success) {
                    print('Condition score and decision updated in Firebase');
                  } else {
                    print('Failed to update final decision data in Firebase');
                  }
                });
                Navigator.of(context).pop();
                _navigateToHome(context);
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB39DDB),
                foregroundColor: Colors.white,
              ),
              child: const Text('See the Map'),
              onPressed: () {
                SortService.updateSortData(
                  sortData.sid,
                  {
                    'conditionScore': sortData.conditionScore,
                    'decision': sortData.decision
                  }
                ).then((success) {
                  if (success) {
                    print('Condition score and decision updated in Firebase');
                  } else {
                    print('Failed to update final decision data in Firebase');
                  }
                });
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => MapScreen(decision: sortData.decision),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  // Method to show the rejection dialog
  void _showRejectionDialog(BuildContext context) {
    String? rejectionReason;
    
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFFF3E0),
          title: const Text(
            'We\'re Sorry!',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D2D2D),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'We apologize that our suggestion didn\'t meet your expectations.',
                style: TextStyle(
                  color: Color(0xFF2D2D2D),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Would you mind sharing why you rejected our suggestion? (Optional)',
                style: TextStyle(
                  color: Color(0xFF2D2D2D),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Your feedback helps us improve',
                  hintStyle: TextStyle(color: Colors.grey.shade500),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                onChanged: (value) {
                  rejectionReason = value;
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text(
                'Skip',
                style: TextStyle(color: Color(0xFF757575)),
              ),
              onPressed: () {
                // Save sort data with rejection without reason
                _saveRejectionData(sortData, null);
                
                // Close dialog first
                Navigator.of(dialogContext).pop();
                
                // Then navigate to home screen without feedback
                _navigateToHome(context);
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB39DDB),
                foregroundColor: Colors.white,
              ),
              child: const Text('Submit Feedback'),
              onPressed: () {
                // Save sort data with rejection reason
                _saveRejectionData(sortData, rejectionReason);
                
                // Close dialog first
                Navigator.of(dialogContext).pop();
                
                // Then navigate to home screen after submitting feedback
                _navigateToHome(context);
              },
            ),
          ],
        );
      },
    );
  }
  
  // Helper method to save rejection data to Firebase
  void _saveRejectionData(SortData sortData, String? rejectionReason) {
    // Update sortData with rejection status
    sortData.decision = 'Rejected';
    
    // Save to Firebase with additional rejection info
    SortService.updateSortData(
      sortData.sid,
      {
        'conditionScore': sortData.conditionScore,
        'decision': sortData.decision
      }
    ).then((success) {
      if (success) {
        // Add rejection reason to the sort document
        if (rejectionReason != null && rejectionReason.isNotEmpty) {
          SortService.addRejectionFeedback(sortData.sid, rejectionReason).then((_) {
            print('Sort data with rejection feedback saved to Firebase');
          }).catchError((error) {
            print('Error saving rejection feedback: $error');
          });
        } else {
          print('Sort data with rejection status saved to Firebase');
        }
      } else {
        print('Failed to save rejection data to Firebase');
      }
    });
  }
  
  // Method to navigate back to the home screen
  void _navigateToHome(BuildContext context) {
    // Navigate to the first route (home) and clear the stack
    Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    
    // Use the main navigation key to force the index to 0 (home)
    try {
      final mainNavState = MainNavigation.navigationKey.currentState;
      if (mainNavState != null) {
        // Call the public method directly
        mainNavState.updateIndex(0);
      } else {
        print('MainNavigation state is null');
      }
    } catch (e) {
      print('Could not access MainNavigation: $e');
    }
  }
}