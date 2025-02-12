import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sorty/models/sort_data.dart';
import 'dart:io';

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
          // If the damage is: Stain, Damaged text, Shrinkage, or Faded Colour, then type A: not repairable.
          case 'stain':
            typeADamage.add(damage);
            break;
          case 'damaged text':
            typeADamage.add(damage);
            break;
          case 'shrinkage':
            typeADamage.add(damage);
            break;
          case 'faded color':
            typeADamage.add(damage);
            break;
          // If damage is: Tear, Missing Button, Seam Breakage, or Pilling then type B: repairable.
          default:
            typeBDamage.add(damage);
        }
      }

      // What is the level of Stains, Damaged text, Shrinkage, or Faded Colour?
      
      // If damage is shrinkage at any level, then donate
      if(sortData.manualInputData.damageType!.contains('shrinkage')){
        if(sortData.manualInputData.shrinkageDamageLevel! < finalConditionScore){
          finalConditionScore = sortData.manualInputData.shrinkageDamageLevel!;
          finalDecision = 'donate';
          finalPrice = await getEstimatedPrice(sortData.front!);
        }
      }

      // if damage is stain
      if(sortData.manualInputData.damageType!.contains('stain')){
        // If condition equals 4, then run it through google api and find out how much did the original item cost
        if(sortData.manualInputData.stainDamageLevel == 4){
          int price  = await getEstimatedPrice(sortData.front!);

          if(price > 20){
            // If original item cost was higher than $20 then resell
            if(4 < finalConditionScore){
              finalConditionScore = 4;
              finalDecision = 'resell';
              finalPrice = price;
            }
          }else{
            // If original item cost was less then $20 then donate
            if(4 < finalConditionScore){
              finalConditionScore = 4;
              finalDecision = 'donate';
              finalPrice = price;
            }
          }
        }

        // If condition equals 3, then donate
        if(sortData.manualInputData.stainDamageLevel == 3){
          if(3 < finalConditionScore){
            finalConditionScore = 3;
            finalDecision = 'donate';
            finalPrice = await getEstimatedPrice(sortData.front!);
          }
        }

        // If conditions equals 2 or less, then recycle
        if(sortData.manualInputData.stainDamageLevel! <= 2){
          if(sortData.manualInputData.stainDamageLevel! < finalConditionScore){
            finalConditionScore = sortData.manualInputData.stainDamageLevel!;
            finalDecision = 'recycle';
            finalPrice = await getEstimatedPrice(sortData.front!);
          }
        }
      }

      // if damage is damaged text
      if(sortData.manualInputData.damageType!.contains('damaged text')){
        // If condition equals 4, then run it through google api and find out how much did the original item cost
        if(sortData.manualInputData.textDamageLevel == 4){
          int price  = await getEstimatedPrice(sortData.front!);

          if(price > 20){
            // If original item cost was higher than $20 then resell
            if(4 < finalConditionScore){
              finalConditionScore = 4;
              finalDecision = 'resell';
              finalPrice = price;
            }
          }else{
            // If original item cost was less then $20 then donate
            if(4 < finalConditionScore){
              finalConditionScore = 4;
              finalDecision = 'donate';
              finalPrice = price;
            }
          }
        }

        // If condition equals 3, then donate
        if(sortData.manualInputData.textDamageLevel == 3){
          if(3 < finalConditionScore){
            finalConditionScore = 3;
            finalDecision = 'donate';
            finalPrice = await getEstimatedPrice(sortData.front!);
          }
        }

        // If conditions equals 2 or less, then recycle
        if(sortData.manualInputData.textDamageLevel! <= 2){
          if(sortData.manualInputData.textDamageLevel! < finalConditionScore){
            finalConditionScore = sortData.manualInputData.textDamageLevel!;
            finalDecision = 'recycle';
            finalPrice = await getEstimatedPrice(sortData.front!);
          }
        }
      }

      // if damage is faded color
      if(sortData.manualInputData.damageType!.contains('faded color')){
        // If condition equals 4, then run it through google api and find out how much did the original item cost
        if(sortData.manualInputData.fadedColourDamageLevel == 4){
          int price  = await getEstimatedPrice(sortData.front!);

          if(price > 20){
            // If original item cost was higher than $20 then resell
            if(4 < finalConditionScore){
              finalConditionScore = 4;
              finalDecision = 'resell';
              finalPrice = price;
            }
          }else{
            // If original item cost was less then $20 then donate
            if(4 < finalConditionScore){
              finalConditionScore = 4;
              finalDecision = 'donate';
              finalPrice = price;
            }
          }
        }

        // If condition equals 3, then donate
        if(sortData.manualInputData.fadedColourDamageLevel == 3){
          if(3 < finalConditionScore){
            finalConditionScore = 3;
            finalDecision = 'donate';
            finalPrice = await getEstimatedPrice(sortData.front!);
          }
        }

        // If conditions equals 2 or less, then recycle
        if(sortData.manualInputData.fadedColourDamageLevel! <= 2){
          if(sortData.manualInputData.fadedColourDamageLevel! < finalConditionScore){
            finalConditionScore = sortData.manualInputData.fadedColourDamageLevel!;
            finalDecision = 'recycle';
            finalPrice = await getEstimatedPrice(sortData.front!);
          }
        }
      }
      
      // If the damage is: Tear, what is the number tears?
      if(sortData.manualInputData.damageType!.contains('tear')){
        // If tears equal to or less than 2, then ask the size of the tears
        if(!sortData.manualInputData.tearsMoreThan2!){
          // If the size is equal to or less than 3 cm long or in diameter, then condition equals 3 and suggest repair
          if(!sortData.manualInputData.tearsSizeMoreThan3!){
            if(3 < finalConditionScore){
              finalConditionScore = 3;
              finalDecision = 'repair';
              finalPrice = await getEstimatedPrice(sortData.front!);
            }
          }else{
            // If size is greater than 3 cm long or in diameter, then condition equal 2 and suggest recycle
            if(2 < finalConditionScore){
              finalConditionScore = 2;
              finalDecision = 'recycle';
              finalPrice = await getEstimatedPrice(sortData.front!);
            }
          }
        }else{
          // If more than 2 tears, then condition equals 1 and suggests recycle
          if(1 < finalConditionScore){
            finalConditionScore = 1;
            finalDecision = 'recycle';
            finalPrice = await getEstimatedPrice(sortData.front!);
          }
        }
      }

      // If missing button, then condition equals 3, and suggest repair
      if(sortData.manualInputData.damageType!.contains('missing button')){
        if(3 < finalConditionScore){
          finalConditionScore = 3;
          finalDecision = 'repair';
          finalPrice = await getEstimatedPrice(sortData.front!);
        }
      }

      // If damage is Seam Breakage, what is the size of the seam breakage?
      if(sortData.manualInputData.damageType!.contains('seam breakage')){
        // If the size is equal to or less than 5 cm long then condition score is 3 and repair
        if(!sortData.manualInputData.seamBreakageSizeMoreThan5!){
          if(3 < finalConditionScore){
            finalConditionScore = 3;
            finalDecision = 'repair';
            finalPrice = await getEstimatedPrice(sortData.front!);
          }
        }else{
          // If size is greater than 5 cm long then score is 2 and recycle
          if(2 < finalConditionScore){
            finalConditionScore = 2;
            finalDecision = 'recycle';
            finalPrice = await getEstimatedPrice(sortData.front!);
          }
        }
      }

      // If damage is: Pilling, what is the level of pilling?
      if(sortData.manualInputData.damageType!.contains('pilling')){
        if(sortData.manualInputData.pillinglevel! < finalConditionScore){
          finalConditionScore = sortData.manualInputData.pillinglevel!;
          finalDecision = sortData.manualInputData.pillinglevel==1 ? 'recycle' : 'repair';
          finalPrice = await getEstimatedPrice(sortData.front!);
        }
      }

      // If the damage count is 2 for type A and type B, then donate
      if(sortData.manualInputData.damageType!.length == 2){
        if(typeADamage.isNotEmpty && typeBDamage.isNotEmpty){
          sortData.conditionScore = finalConditionScore;
          sortData.decision = 'donate';
          sortData.price = finalPrice;
          return sortData;
        }
      }

      // If damage count is equal to or greater than 3 for type A and type B, then recycle
      if(sortData.manualInputData.damageType!.length >= 3){
        if(typeADamage.isNotEmpty && typeBDamage.isNotEmpty){
          sortData.conditionScore = finalConditionScore;
          sortData.decision = 'recycle';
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
        sortData.decision = 'resell';
        sortData.price = price;
        return sortData;
      }else{
        // If original item cost was smaller then $20 then donate
        sortData.conditionScore = 5;
        sortData.decision = 'donate';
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
                    IconButton(
                      icon: const Icon(Icons.expand_more),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'You did it!',
                      style: TextStyle(
                        fontSize: 32,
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
                                const Text(
                                  'Item type',
                                  style: TextStyle(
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
                                  "Decision: ${sortData.decision}",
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
                      () {},
                    ),
                    const SizedBox(height: 16),
                    _buildActionButton(
                      'See where you can take your clothes',
                      const Color(0xFFFCE4EC),
                      () {},
                      icon: Icons.map_outlined,
                    ),
                    const SizedBox(height: 16),
                    _buildActionButton(
                      'share on your socials',
                      const Color(0xFFFCE4EC),
                      () {},
                      showSocialIcons: true,
                    ),
                    const SizedBox(height: 16),
                    _buildActionButton(
                      'REJECT',
                      const Color(0xFFDEB887),
                      () {},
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
}