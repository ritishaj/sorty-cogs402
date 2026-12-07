/// Short in-app prompts, after the Fogg Behavior Model: a behaviour happens
/// when motivation, ability and a prompt line up.
///
/// - A **spark** prompts and also raises motivation: a reason to act now.
/// - A **facilitator** prompts and also makes it easier: the next step feels small.
///
/// Wording only, no figures, so nothing here needs a source.
enum PromptKind { spark, facilitator }

/// Where tapping the prompt goes.
enum PromptAction { sort, bag, swaps }

class BehaviourPrompt {
  const BehaviourPrompt(this.kind, this.text, this.action);
  final PromptKind kind;
  final String text;
  final PromptAction action;

  String get actionLabel => switch (action) {
        PromptAction.sort => 'Sort an item',
        PromptAction.bag => 'Plan it',
        PromptAction.swaps => 'Browse swaps',
      };
}

const List<BehaviourPrompt> sparks = [
  BehaviourPrompt(PromptKind.spark, 'That shirt you never reach for could be someone’s new favourite.', PromptAction.sort),
  BehaviourPrompt(PromptKind.spark, 'Clothes that stay in use never become waste.', PromptAction.sort),
  BehaviourPrompt(PromptKind.spark, 'Someone on Sorty might be looking for exactly what’s at the back of your closet.', PromptAction.sort),
  BehaviourPrompt(PromptKind.spark, 'Every swap is one less new piece that has to be made.', PromptAction.swaps),
  BehaviourPrompt(PromptKind.spark, 'A lighter closet makes getting dressed easier.', PromptAction.sort),
  BehaviourPrompt(PromptKind.spark, 'New-to-you beats brand new. See what people are swapping.', PromptAction.swaps),
];

const List<BehaviourPrompt> facilitators = [
  BehaviourPrompt(PromptKind.facilitator, 'Got a minute? Sorting one item is just a couple of photos.', PromptAction.sort),
  BehaviourPrompt(PromptKind.facilitator, 'No need to do the whole closet. Start with one thing you haven’t worn in a while.', PromptAction.sort),
  BehaviourPrompt(PromptKind.facilitator, 'Swaps happen at a partner hub, so you don’t have to meet anyone.', PromptAction.swaps),
];

/// Ones for when the clear-out bag has something in it.
const List<BehaviourPrompt> bagFacilitators = [
  BehaviourPrompt(PromptKind.facilitator, 'Your bag’s ready. Pick a day and Sorty plans the route.', PromptAction.bag),
  BehaviourPrompt(PromptKind.facilitator, 'Heading out anyway? Add a drop-off stop on the way.', PromptAction.bag),
  BehaviourPrompt(PromptKind.facilitator, 'Everything in your bag goes in one trip. Plan it now?', PromptAction.bag),
];

/// Today's prompt. A full bag means the motivation is there and getting out
/// the door is the hard part, so it gets a facilitator about the trip,
/// unless Home already shows the bag above ([bagShown]). Otherwise sparks
/// and facilitators take turns, one a day.
BehaviourPrompt promptFor({required bool bagHasItems, required bool bagShown, required DateTime day}) {
  final n = DateTime(day.year, day.month, day.day).difference(DateTime(2024)).inDays;
  if (bagHasItems && !bagShown) return bagFacilitators[n % bagFacilitators.length];
  final pool = n.isEven ? sparks : facilitators;
  return pool[(n ~/ 2) % pool.length];
}
