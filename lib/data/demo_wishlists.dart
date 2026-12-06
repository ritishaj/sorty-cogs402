/// Mock wishlist data for the user-testing demo. Only organizations
/// (shops, repairers, recyclers, community groups) post wishlists. Nothing here is matched
/// against real users; it lets participants see what wishlist matching
/// and the community board would feel like.
library;

const List<String> itemTypes = [
  'Top / T-shirt',
  'Sweater',
  'Jacket / Coat',
  'Pants / Jeans',
  'Dress / Skirt',
  'Activewear',
  'Kids\' clothing',
  'Shoes',
  'Accessory',
];

const List<String> sizeChoices = ['XS', 'S', 'M', 'L', 'XL', 'XXL', 'One size'];

const List<String> colourChoices = ['Black', 'White', 'Grey', 'Blue', 'Green', 'Red', 'Pink', 'Purple', 'Yellow', 'Orange', 'Brown', 'Multicolour'];

const List<String> profileTypes = [
  'Individual',
  'Thrift / consignment shop',
  'Repair service',
  'Recycler',
  'Community group / shelter',
];

class WishlistEntry {
  const WishlistEntry({
    required this.who,
    required this.profileType,
    required this.wants,
    required this.itemTypes,
  });
  final String who;
  final String profileType;
  final String wants;
  final List<String> itemTypes;
}

/// Distances and "nearby" aren't shown: nothing here measures them.
/// "Needed", not "wanted": participants read "wanted" the wrong way (P7, P8).
String wantedLabel(int organizations) => organizations == 1
    ? 'Needed by 1 sample organization'
    : 'Needed by $organizations sample organizations';

const List<WishlistEntry> demoWishlists = [
  WishlistEntry(who: 'Kits Community Shelter', profileType: 'Community group / shelter', wants: 'Winter coats & warm sweaters', itemTypes: ['Jacket / Coat', 'Sweater']),
  WishlistEntry(who: 'Riley Park Sewing Collective', profileType: 'Community group / shelter', wants: 'Denim for upcycling workshops', itemTypes: ['Pants / Jeans']),
  WishlistEntry(who: 'Front & Company', profileType: 'Thrift / consignment shop', wants: 'Brand-name jackets & dresses, excellent condition', itemTypes: ['Jacket / Coat', 'Dress / Skirt']),
  WishlistEntry(who: 'FabCycle', profileType: 'Recycler', wants: '100% cotton tops & tees, any condition', itemTypes: ['Top / T-shirt']),
  WishlistEntry(who: 'Mount Pleasant Family Hub', profileType: 'Community group / shelter', wants: 'Kids\' winter jackets, sizes 6–10', itemTypes: ['Kids\' clothing', 'Jacket / Coat']),
  WishlistEntry(who: 'Main Street Mending Co.', profileType: 'Repair service', wants: 'Sweaters with small holes to practise darning', itemTypes: ['Sweater']),
  WishlistEntry(who: 'DTES Women\'s Centre', profileType: 'Community group / shelter', wants: 'Activewear & shoes, good condition', itemTypes: ['Activewear', 'Shoes']),
];

class CommunityListing {
  const CommunityListing({
    required this.title,
    required this.itemType,
    required this.size,
    required this.colour,
    required this.condition,
    required this.recommendation,
    required this.wantedBy,
    required this.postedAgo,
    this.image,
    this.owner = 'Sam',
  });
  final String title;
  final String itemType;
  final String size;
  final String colour;
  final String condition;
  final String recommendation;
  final int wantedBy;
  final String postedAgo;
  /// Optional photo asset, e.g. 'assets/img/listings/peacoat.jpg'.
  final String? image;
  /// First name of the sample member who posted it (not a real person).
  final String owner;
}

const List<CommunityListing> demoListings = [
  CommunityListing(title: 'Navy wool peacoat', itemType: 'Jacket / Coat', size: 'M', colour: 'Blue', condition: 'Excellent', recommendation: 'Donate', wantedBy: 2, postedAgo: '2h ago', owner: 'Maya'),
  CommunityListing(title: 'Levi\'s 501 jeans', itemType: 'Pants / Jeans', size: '30x32', colour: 'Blue', condition: 'Good', recommendation: 'Resell', wantedBy: 1, postedAgo: '5h ago', owner: 'Jordan'),
  CommunityListing(title: 'Cotton band tee', itemType: 'Top / T-shirt', size: 'L', colour: 'Black', condition: 'Fair', recommendation: 'Recycle', wantedBy: 1, postedAgo: '1d ago', owner: 'Priya'),
  CommunityListing(title: 'Kids\' puffer jacket', itemType: 'Kids\' clothing', size: '8', colour: 'Red', condition: 'Good', recommendation: 'Donate', wantedBy: 2, postedAgo: '1d ago', owner: 'Daniel'),
  CommunityListing(title: 'Cable-knit sweater (small hole)', itemType: 'Sweater', size: 'S', colour: 'White', condition: 'Fair', recommendation: 'Repair', wantedBy: 2, postedAgo: '3d ago', owner: 'Lee'),
];

/// Partner hubs and DreamStill events where matched items are handed over,
/// so participants never have to meet strangers.
const List<String> demoHubs = [
  'DreamStill pop-up · Sat 11–3 · Mount Pleasant',
  'Kits Community Centre front desk · weekdays',
  'FabCycle drop-off bin · 312 Main St',
];

/// Wishlists that would want this item. Only items that are still wearable
/// (Resell / Donate / Repair) match people; recyclers take anything.
List<WishlistEntry> matchWishlists(String? itemType, String decision) {
  if (itemType == null) return const [];
  return demoWishlists.where((w) {
    if (!w.itemTypes.contains(itemType)) return false;
    if (decision == 'Recycle') return w.profileType == 'Recycler';
    return true;
  }).toList();
}
