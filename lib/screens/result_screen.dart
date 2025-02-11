import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sorty/models/sort_data.dart';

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
    // screen size
    double screenWidth = MediaQuery.of(context).size.width;

    return FutureBuilder(
      future: setScoreAndActionAndPrice(sortData),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator(); // show a loading indicator
        } else if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}'); // handle error
        } else if (snapshot.hasData) {
          
          // actual widget
          return SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text('You did it!'),
                Row(
                  children: [
                    Image.asset(
                      'assets/test_data/sample2_front.jpg',
                      height: screenWidth * 0.4,
                      width: screenWidth * 0.4,
                    ),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Item type',
                            style: TextStyle(
                              fontSize: 16
                            ),
                          ),
                          SizedBox(height: screenWidth*0.05,),
                          Text(sortData.conditionScore.toString(), style: TextStyle(
                            fontSize: 16
                          ),),
                          Text(sortData.decision, style: TextStyle(
                            fontSize: 16
                          ),),
                          Text(sortData.price.toString(), style: TextStyle(
                            fontSize: 16
                          ),)
                        ],
                      )
                    )
                  ],
                ),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: (){},
                    child: Text('ACCEPT')
                  )
                ),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: (){},
                    child: Text('See where you can take your clothes')
                  )
                ),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: (){},
                    child: Text('share on your socials')
                  )
                ),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: (){},
                    child: Text('REJECT')
                  )
                )
              ],
            ),
          );
        } else {
          return const Text("No data available");
        }
      },
    );
  }
}