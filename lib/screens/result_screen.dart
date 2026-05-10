import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sorty/models/sort_data.dart';
import 'dart:io';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/screens/map.dart';
import 'package:sorty/screens/online_resellers.dart';
import 'package:sorty/screens/my_bundles.dart';
import 'package:sorty/services/sort_service.dart';
import 'package:sorty/theme/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';

const Color dreamstillOrange = Color(0xFFD4762C);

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

  Color _getDecisionColor(String decision) {
    switch (decision) {
      case 'Resell': return AppColors.resell;
      case 'Donate': return AppColors.donate;
      case 'Recycle': return AppColors.recycle;
      case 'Repair': return dreamstillOrange;
      default: return AppColors.primary;
    }
  }

  IconData _getDecisionIcon(String decision) {
    switch (decision) {
      case 'Resell': return Icons.sell_outlined;
      case 'Donate': return Icons.volunteer_activism_outlined;
      case 'Recycle': return Icons.recycling;
      case 'Repair': return Icons.build_outlined;
      default: return Icons.help_outline;
    }
  }

  int _getEstimatedResellPrice(int conditionScore) {
    switch (conditionScore) {
      case 5: return 25;
      case 4: return 20;
      case 3: return 12;
      default: return 8;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: setScoreAndActionAndPrice(sortData),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const CircularProgressIndicator(color: dreamstillOrange),
              const SizedBox(height: 16),
              Text('Analyzing your garment...', style: GoogleFonts.poppins(fontSize: 16, color: AppColors.textSecondary)),
            ])),
          );
        } else if (snapshot.hasError) {
          return Scaffold(backgroundColor: AppColors.background, body: Center(child: Text('Error: ${snapshot.error}')));
        } else if (snapshot.hasData) {
          final color = _getDecisionColor(sortData.decision);
          final icon = _getDecisionIcon(sortData.decision);
          final isResell = sortData.decision == 'Resell';
          final resellPrice = isResell ? _getEstimatedResellPrice(sortData.conditionScore) : 0;

          return Scaffold(
            backgroundColor: AppColors.background,
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Your Result', style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                    const SizedBox(height: 20),
                    // Decision card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.7)]),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))],
                      ),
                      child: Column(
                        children: [
                          Icon(icon, size: 48, color: Colors.white),
                          const SizedBox(height: 12),
                          Text('We recommend you', style: GoogleFonts.poppins(fontSize: 14, color: Colors.white.withValues(alpha: 0.85))),
                          Text(sortData.decision, style: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                          const SizedBox(height: 8),
                          Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(4, (i) =>
                            Icon(i < sortData.conditionScore ? Icons.star_rounded : Icons.star_outline_rounded, size: 24, color: Colors.white.withValues(alpha: i < sortData.conditionScore ? 1 : 0.4)))),
                          if (isResell) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                              child: Text('Estimated value: \$${resellPrice} - \$${resellPrice + 10}', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Resell: share & sell online
                    if (isResell) ...[
                      Container(
                        width: double.infinity, padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10)]),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Sell Online', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                          const SizedBox(height: 8),
                          Text('List your item on popular resale platforms', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textTertiary)),
                          const SizedBox(height: 12),
                          SizedBox(width: double.infinity, child: ElevatedButton.icon(
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OnlineResellersScreen())),
                            icon: const Icon(Icons.storefront, size: 20),
                            label: Text('Browse Resale Platforms', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.resell, foregroundColor: Colors.white, elevation: 0, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                          )),
                        ]),
                      ),
                      const SizedBox(height: 16),
                    ],
                    // Location preview
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MapScreen(decision: sortData.decision))),
                      child: Container(
                        width: double.infinity, padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10)]),
                        child: Row(children: [
                          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)), child: Icon(Icons.map_outlined, color: color, size: 24)),
                          const SizedBox(width: 14),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Find Nearby Locations', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                            Text('${sortData.decision} drop-off points near you', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textTertiary)),
                          ])),
                          Icon(Icons.chevron_right, color: AppColors.textTertiary),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Bundle
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyBundlesScreen())),
                      child: Container(
                        width: double.infinity, padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10)]),
                        child: Row(children: [
                          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: dreamstillOrange.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)), child: Icon(Icons.inventory_2_outlined, color: dreamstillOrange, size: 24)),
                          const SizedBox(width: 14),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Add to My Bundles', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                            Text('Group items by drop-off location', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textTertiary)),
                          ])),
                          Icon(Icons.chevron_right, color: AppColors.textTertiary),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Action buttons
                    Row(children: [
                      Expanded(child: SizedBox(height: 52, child: ElevatedButton(
                        onPressed: () => _showAcceptanceDialog(context),
                        style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                        child: Text('Accept', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15)),
                      ))),
                      const SizedBox(width: 12),
                      Expanded(child: SizedBox(height: 52, child: OutlinedButton(
                        onPressed: () => _showRejectionDialog(context),
                        style: OutlinedButton.styleFrom(foregroundColor: AppColors.textSecondary, side: BorderSide(color: AppColors.divider, width: 1.5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                        child: Text('Not Right', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15)),
                      ))),
                    ]),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          );
        } else {
          return const Scaffold(body: Center(child: Text("No data available")));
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