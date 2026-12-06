import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/screens/home.dart';
import 'package:sorty/screens/community.dart';
import 'package:sorty/screens/sort_clothes.dart';
import 'package:sorty/screens/profile_page.dart';
import 'package:sorty/screens/my_sorts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sorty/screens/welcome/onboarding.dart';
import 'package:sorty/screens/welcome/tutorial.dart';
import 'package:sorty/services/auth_service.dart';
import 'package:sorty/services/user_service.dart';
import 'package:sorty/theme/figma.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key, required this.user});
  final AppUser user;
  static final GlobalKey<MainNavigationState> navigationKey = GlobalKey<MainNavigationState>();
  @override
  State<MainNavigation> createState() => MainNavigationState();
}

class MainNavigationState extends State<MainNavigation> {
  // Tab order: 0=Home, 1=Sort, 2=My closet, 3=Community, 4=Profile
  static const int homeTab = 0, sortTab = 1, closetTab = 2, communityTab = 3, profileTab = 4;

  int _selectedIndex = homeTab;
  late final ValueNotifier<AppUser> _user;
  AppUser get _currentUser => _user.value;
  set _currentUser(AppUser u) => _user.value = u;

  /// Each tab has its own page stack, so the tab bar stays on every page.
  final _navigators = List.generate(5, (_) => GlobalKey<NavigatorState>());
  /// Tabs are built the first time they're opened.
  final _opened = <int>{homeTab};

  @override
  void initState() {
    super.initState();
    // The sign-in step has just read the profile, so there's no need to read
    // it again (a second read re-drew every tab straight after launch).
    _user = ValueNotifier(widget.user);
    // A brand-new account sees the three intro steps once, before the tabs.
    _onboarding = AuthService.justSignedUp || widget.user.needsOnboarding;
    // "How Sorty works" shows once, the first time the app is opened.
    _tutorial = AuthService.justSignedUp || !widget.user.seenTutorial;
  }

  bool _onboarding = false;
  bool _tutorial = false;
  /// Onboarding ended on "Start sorting"; open Sort once the tutorial closes too.
  bool _sortAfterTutorial = false;

  void _finishTutorial(bool startSorting) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? _currentUser.uid;
    UserService.markTutorialSeen(uid); // logs its own errors
    _currentUser = _currentUser.copyWith(seenTutorial: true);
    setState(() => _tutorial = false);
    if (startSorting || _sortAfterTutorial) _show(sortTab);
    _sortAfterTutorial = false;
  }

  void _finishOnboarding(OnboardingResult result) {
    AuthService.justSignedUp = false;
    final uid = FirebaseAuth.instance.currentUser?.uid ?? _currentUser.uid;
    UserService.finishOnboarding(uid, frequency: result.frequency); // logs its own errors
    _currentUser = _currentUser.copyWith(
      nudgeFrequency: result.frequency ?? _currentUser.nudgeFrequency,
      needsOnboarding: false,
    );
    setState(() => _onboarding = false);
    if (_tutorial) {
      _sortAfterTutorial = result.startSorting;
    } else if (result.startSorting) {
      _show(sortTab);
    }
  }

  @override
  void dispose() {
    _user.dispose();
    super.dispose();
  }

  AppUser get currentUser => _currentUser;

  /// For pages that show a profile value and should update when it changes.
  ValueListenable<AppUser> get userListenable => _user;

  static bool _sameProfile(AppUser a, AppUser b) {
    final ga = a.clearOutGoal, gb = b.clearOutGoal;
    return a.name == b.name &&
        a.profileImageUrl == b.profileImageUrl &&
        a.profileType == b.profileType &&
        a.location == b.location &&
        a.wishlist.join('|') == b.wishlist.join('|') &&
        a.nudgeFrequency == b.nudgeFrequency &&
        ga?.target == gb?.target &&
        ga?.status == gb?.status &&
        ga?.startedAt == gb?.startedAt;
  }

  Future<void> _refreshUserData() async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) return;
    try {
      await UserService.clearUserCache(firebaseUser.uid);
      final userData = await UserService.getAppUser(firebaseUser.uid);
      // Only re-draw when something on screen actually changed.
      if (userData != null && mounted && !_sameProfile(userData, _currentUser)) _currentUser = userData;
    } catch (_) {}
  }

  void _show(int index) {
    if (index == profileTab || index == communityTab) _refreshUserData();
    setState(() {
      _selectedIndex = index;
      _opened.add(index);
    });
  }

  void _toFirstPage(int index) => _navigators[index].currentState?.popUntil((r) => r.isFirst);

  /// Tapping the tab you're already on goes back to its first page.
  void _onItemTapped(int index) {
    if (index == _selectedIndex) _toFirstPage(index);
    _show(index);
  }

  /// Links elsewhere in the app ("Home", "See all items") land on the tab's
  /// first page.
  void updateIndex(int index) {
    _toFirstPage(index);
    _show(index);
  }
  Future<void> refreshUserData() async => await _refreshUserData();

  void forceRefreshHomeScreen(AppUser updatedUser) => _currentUser = updatedUser;
  void forceRebuildAllScreens(AppUser updatedUser) => _currentUser = updatedUser;

  Widget _tabPage(int index, AppUser user) => switch (index) {
        homeTab => HomeScreen(userData: user),
        sortTab => const SortClothesScreen(),
        closetTab => const MySortsScreen(),
        communityTab => CommunityScreen(user: user),
        _ => ProfilePage(user: user),
      };

  Widget _tab(int index) {
    if (!_opened.contains(index)) return const SizedBox.shrink();
    return NavigatorPopHandler(
      enabled: index == _selectedIndex,
      onPopWithResult: (_) => _navigators[index].currentState?.maybePop(),
      child: Navigator(
        key: _navigators[index],
        onGenerateRoute: (settings) => MaterialPageRoute(
          settings: settings,
          builder: (_) => ValueListenableBuilder<AppUser>(valueListenable: _user, builder: (_, user, __) => _tabPage(index, user)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_onboarding) return OnboardingScreen(onDone: _finishOnboarding);
    if (_tutorial) return TutorialScreen(onDone: _finishTutorial);
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: [for (var i = 0; i < 5; i++) _tab(i)]),
      bottomNavigationBar: Container(
        // White, lifted off the page by a soft shadow above it.
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Color(0x1417342A), blurRadius: 16, offset: Offset(0, -4))],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _navItem(homeTab, Icons.home_outlined, Icons.home_rounded, 'Home'),
                _navItem(sortTab, Icons.photo_camera_outlined, Icons.photo_camera_rounded, 'Sort'),
                _navItem(closetTab, Icons.checkroom_outlined, Icons.checkroom, 'My closet'),
                _navItem(communityTab, Icons.people_outline, Icons.people_rounded, 'Community'),
                _navItem(profileTab, Icons.person_outline, Icons.person_rounded, 'Profile'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, IconData activeIcon, String label) {
    final selected = _selectedIndex == index;
    // Sort is the raised button: forest, or lime like the other tabs while open.
    final isSort = index == sortTab;
    const idle = Figma.muted;
    const active = Figma.ink;
    final Widget iconBox = isSort
        ? AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 52,
            height: 44,
            decoration: BoxDecoration(
              color: selected ? Figma.lime : Figma.forest,
              borderRadius: BorderRadius.circular(16),
              boxShadow: selected ? null : Figma.liftSmall,
            ),
            child: Icon(selected ? activeIcon : icon, size: 26, color: selected ? Figma.ink : Colors.white),
          )
        // U4: a lime pill behind the current tab marks where you are, like
        // the site's active nav link.
        : AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? Figma.lime : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Icon(selected ? activeIcon : icon, size: 26, color: selected ? active : idle),
          );
    // Equal widths, so five labels fit on a narrow phone.
    return Expanded(
      child: Semantics(
        label: label,
        button: true,
        selected: selected,
        child: InkResponse(
          onTap: () => _onItemTapped(index),
          radius: 32,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              iconBox,
              const SizedBox(height: 2),
              // Screen readers already get the name from the label above.
              ExcludeSemantics(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    // Darker than the idle icon so small text stays readable.
                    style: Figma.body(12, color: selected ? active : Figma.inkSoft, weight: selected ? FontWeight.w700 : FontWeight.w500),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
