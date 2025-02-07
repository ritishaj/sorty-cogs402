import 'package:flutter/widgets.dart';

enum RecommendedAction{
  resell,
  donate,
  repair,
  recycle
}

const Map<int, List<String>> choices = {
  1: ['a'],
  2: ['g'],
  3: [],
  4: ['a'],
  5: ['b'],
  6: [],
  7: []
};

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.choices
  });

  final Map<int, List<String>> choices;

  // get the estimated price of an item given the path of its photo
  Future<double> getEstimatedPrice(String imagePath) async {
    return 0;
  }

  /// decision tree logic
  /// 
  /// input:
  /// - a map of choices mapping from the question number to a list of answers
  /// 
  /// output:
  /// - a pair (a, b, c) where
  ///  - a is the condition score
  ///  - b is the recommended action
  ///  - c is the optional estimated price
  Future<({int? conditionScore, RecommendedAction recommendedAction, double? estimatedPrice})> getScoreAndActionAndPrice(Map<int, List<String>> choices) async {
    //  Is there damage?
    if(choices[1]![0] == 'a'){ // If yes, then ask more question
      Set<String> typeADamage = <String>{};
      Set<String> typeBDamage = <String>{};

      for(String damage in choices[2]!){
        switch(damage){
          // If the damage is: Stain, Damaged text, Shrinkage, or Faded Colour, then type A: not repairable.
          case 'a':
            typeADamage.add(damage);
            break;
          case 'b':
            typeADamage.add(damage);
            break;
          case 'c':
            typeADamage.add(damage);
            break;
          case 'd':
            typeADamage.add(damage);
            break;
          // If damage is: Tear, Missing Button, Seam Breakage, or Pilling then type B: repairable.
          default:
            typeBDamage.add(damage);
        }
      }

      // If the damage count is 2 for type A and type B, then donate
      if(choices[2]!.length == 2){
        if(typeADamage.isNotEmpty){
          return (
            conditionScore: null,
            recommendedAction: RecommendedAction.donate,
            estimatedPrice: null
          );
        }
      }

      // If damage count is equal to or greater than 3 for type A and type B, then recycle
      if(choices[2]!.length >= 3){
        if(typeADamage.isNotEmpty){
          return (
            conditionScore: null,
            recommendedAction: RecommendedAction.recycle,
            estimatedPrice: null
          );
        }
      }

      // What is the level of Stains, Damaged text, Shrinkage, or Faded Colour?
      if(typeADamage.isNotEmpty){
        late int score;

        switch(choices[3]![0]){
          case 'a':
            score = 1;
            break;
          case 'b':
            score = 2;
            break;
          case 'c':
            score = 3;
            break;
          default:
            score = 4;
        }

        // If damage is shrinkage at any level, then donate
        if(choices[2]!.contains('c')){
          return (
            conditionScore: score,
            recommendedAction: RecommendedAction.donate,
            estimatedPrice: null
          );
        }

        // If condition equals 4, then run it through google api and find out how much did the original item cost
        if(score == 4){
          double price  = await getEstimatedPrice('photo_path');
          
          if(price > 20){
            // If original item cost was higher than $20 then resell
            return (
              conditionScore: score,
              recommendedAction: RecommendedAction.resell,
              estimatedPrice: price
            );
          }else{
            // If original item cost was less then $20 then donate
            return (
              conditionScore: score,
              recommendedAction: RecommendedAction.donate,
              estimatedPrice: price
            );
          }
        }

        // If condition equals 3, then donate
        if(score == 3){
          return (
            conditionScore: score,
            recommendedAction: RecommendedAction.donate,
            estimatedPrice: null
          );
        }

        // If conditions equals 2 or less, then recycle
        if(score <= 2){
          return (
            conditionScore: score,
            recommendedAction: RecommendedAction.recycle,
            estimatedPrice: null
          );
        }
      }

      // If the damage is: Tear, what is the number tears?
      if(choices[2]![0] == 'g'){
        // If tears equal to or less than 2, then ask the size of the tears
        if(choices[4]![0] == 'a'){
          // If the size is equal to or less than 3 cm long or in diameter, then condition equals 3 and suggest repair
          if(choices[5]![0] == 'a'){
            return (
              conditionScore: 3,
              recommendedAction: RecommendedAction.repair,
              estimatedPrice: null
            );
          }else{
            // If size is greater than 3 cm long or in diameter, then condition equal 2 and suggest recycle
            return (
              conditionScore: 2,
              recommendedAction: RecommendedAction.recycle,
              estimatedPrice: null
            );
          }
        }else{
          // If more than 2 tears, then condition equals 1 and suggests recycle
          return (
            conditionScore: 1,
            recommendedAction: RecommendedAction.recycle,
            estimatedPrice: null
          );
        }
      }

      // If missing button, then condition equals 3, and suggest repair
      if(choices[2]![0] == 'h'){
        return (
          conditionScore: 3,
          recommendedAction: RecommendedAction.repair,
          estimatedPrice: null
        );
      }

      // If damage is Seam Breakage, what is the size of the seam breakage?
      if(choices[2]![0] == 'f'){
        // If the size is equal to or less than 5 cm long then condition score is 3 and repair
        if(choices[6]![0] == 'a'){
          return (
            conditionScore: 3,
            recommendedAction: RecommendedAction.repair,
            estimatedPrice: null
          );
        }else{
          return (
            conditionScore: 2,
            recommendedAction: RecommendedAction.recycle,
            estimatedPrice: null
          );
        }
      }

      // If damage is: Pilling, what is the level of pilling?
      if(choices[2]![0] == 'e'){
        if(choices[7]![0] == 'a'){
          // 1 = a whole lot, then recycle
          return (
            conditionScore: 1,
            recommendedAction: RecommendedAction.recycle,
            estimatedPrice: null
          );
        }else if(choices[7]![0] == 'b'){
          // 2 = a fair bit, then repair
          return (
            conditionScore: 2,
            recommendedAction: RecommendedAction.repair,
            estimatedPrice: null
          );
        }else{
          // 3 = not a lot, then repair
          return (
            conditionScore: 3,
            recommendedAction: RecommendedAction.repair,
            estimatedPrice: null
          );
        }
      }

      // should not reach here
      throw Exception('should not reach here...');
    }else{
      // If no, then condition score = 5 (excellent like new), run it through google api and find out how much did the original item cost
      double price  = await getEstimatedPrice('photo_path');

      if(price > 20){
        // If original item cost was higher than $20 then resell
        return (
          conditionScore: 5,
          recommendedAction: RecommendedAction.resell,
          estimatedPrice: price
        );
      }else{
        // If original item cost was smaller then $20 then donate
        return(
          conditionScore: 5,
          recommendedAction: RecommendedAction.donate,
          estimatedPrice: price
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    getScoreAndActionAndPrice(choices).then(
      (res) => print(res)
    );
    return const Placeholder();
  }
}