import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sorty/data/demo_wishlists.dart';
import 'package:sorty/models/manual_input_data.dart';
import 'package:sorty/models/sort_data.dart';
import 'package:sorty/models/survey_data.dart';
import 'package:sorty/screens/sort_result.dart';
import 'package:sorty/services/decision_service.dart';
import 'package:sorty/services/sort_gateway.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/local_photo.dart';
import 'package:sorty/widgets/soft_ui.dart';
import 'package:uuid/uuid.dart';

/// Sort (Figma: "Sort"): front and back photos (plus an optional brand tag
/// photo), then the details cards, then "Scan now" at the end. Card layout follows the
/// `develop` branch.
class SortClothesScreen extends StatefulWidget {
  const SortClothesScreen({super.key, this.gateway = const SortGateway()});
  final SortGateway gateway;
  @override
  State<SortClothesScreen> createState() => _SortClothesScreenState();
}

/// How bad one kind of damage is. Labels are what participants see; the
/// value is what the decision tree expects for that damage type.
class _Severity {
  const _Severity(this.label, this.value);
  final String label;
  final int value;
}

const _levelSeverities = [_Severity('Minor', 4), _Severity('Moderate', 3), _Severity('Significant', 2), _Severity('Severe', 1)];
const Map<String, List<_Severity>> _damageOptions = {
  'Stain': _levelSeverities,
  'Faded Colour': _levelSeverities,
  'Shrinkage': _levelSeverities,
  'Damaged Text': _levelSeverities,
  'Pilling': [_Severity('Light', 3), _Severity('Moderate', 2), _Severity('Heavy', 1)],
  // Tears are asked as two questions instead: how many and how big.
  'Tear': [],
  'Seam Breakage': [_Severity('Up to 5 cm', 0), _Severity('Over 5 cm', 1)],
  'Missing Button': [],
};

/// Shown above the photo slots.
const List<String> photoTips = [
  'Hang the item, lay it flat, or ask a friend to hold it',
  'Show the whole item',
  'Use good light',
];

/// Choices offered beside the material field; typing anything still works.
const List<String> materialChoices = [
  'Cotton',
  'Polyester',
  'Viscose / rayon',
  'Nylon',
  'Wool',
  'Acrylic',
  'Linen',
  'Spandex / elastane',
  'Don’t know',
  'Other',
];

class _SortClothesScreenState extends State<SortClothesScreen> with SingleTickerProviderStateMixin {
  final ImagePicker _picker = ImagePicker();
  final _brandController = TextEditingController();
  final _brandFocus = FocusNode();
  XFile? _front;
  XFile? _back;
  /// Optional. Saved with the item; Sorty doesn't read it.
  XFile? _tag;
  String? _itemType;
  final List<({TextEditingController name, TextEditingController percent})> _materials = [];
  final Map<String, int?> _damage = {}; // damage type -> chosen severity value
  /// "No damage" was chosen. Scanning needs this or at least one damage type.
  bool _noDamage = false;
  /// "Yes" was chosen, so the kinds of damage are shown.
  bool _hasDamage = false;
  bool _manyTears = false;
  bool _bigTears = false;
  String? _size;
  String? _colour;
  /// Lasts until the form is reset, so a rescan updates the same record.
  SortSession _session = SortSession(const Uuid().v4());
  /// The short "Working out your result" step after Scan now (adapted from
  /// `main`'s "Analysis"). It shows what the advice is based on, says photos
  /// aren't assessed, then opens the result. Kept short: nothing is analysed.
  late final AnimationController _analysis = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  bool _analyzing = false;

  @override
  void initState() {
    super.initState();
    _addMaterial();
  }

  @override
  void dispose() {
    _analysis.dispose();
    _brandController.dispose();
    _brandFocus.dispose();
    for (final m in _materials) {
      m.name.dispose();
      m.percent.dispose();
    }
    super.dispose();
  }

  void _addMaterial() => setState(() => _materials.add((name: TextEditingController(), percent: TextEditingController())));

  void _removeMaterial(int i) {
    final m = _materials.removeAt(i);
    m.name.dispose();
    m.percent.dispose();
    if (_materials.isEmpty) _addMaterial();
    setState(() {});
  }

  void _reset() {
    setState(() {
      _front = null;
      _back = null;
      _tag = null;
      _itemType = null;
      _damage.clear();
      _noDamage = false;
      _hasDamage = false;
      _manyTears = false;
      _bigTears = false;
      _size = null;
      _colour = null;
      _session = SortSession(const Uuid().v4());
      _brandController.clear();
      for (final m in _materials) {
        m.name.dispose();
        m.percent.dispose();
      }
      _materials.clear();
    });
    _addMaterial();
  }

  Future<void> _pick(ImageSource source, _Side side) async {
    try {
      final f = await _picker.pickImage(source: source, imageQuality: 85, maxWidth: 1800, maxHeight: 1800);
      if (f != null) {
        setState(() => switch (side) {
              _Side.front => _front = f,
              _Side.back => _back = f,
              _Side.tag => _tag = f,
            });
      }
    } catch (_) {
      final message = source == ImageSource.camera
          ? 'Couldn’t open the camera. Tap the photo box again and pick “Choose from photos”.'
          : 'Couldn’t open your photos. Please try again.';
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void _choosePhoto(_Side side) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Figma.page,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(side.sheetTitle, style: Figma.heading(22)),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined, color: Figma.ink),
            title: Text('Take a photo', style: Figma.body(16, color: Figma.ink)),
            onTap: () { Navigator.pop(ctx); _pick(ImageSource.camera, side); },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined, color: Figma.ink),
            title: Text('Choose from photos', style: Figma.body(16, color: Figma.ink)),
            onTap: () { Navigator.pop(ctx); _pick(ImageSource.gallery, side); },
          ),
          const SizedBox(height: 12),
        ]),
      ),
    );
  }

  ManualInputData _manualInput() {
    final types = _damage.keys.toList();
    return ManualInputData(
      damage: types.isNotEmpty,
      damageType: types,
      stainDamageLevel: _damage['Stain'],
      textDamageLevel: _damage['Damaged Text'],
      shrinkageDamageLevel: _damage['Shrinkage'],
      fadedColourDamageLevel: _damage['Faded Colour'],
      pillinglevel: _damage['Pilling'],
      tearsMoreThan2: types.contains('Tear') ? _manyTears : null,
      tearsSizeMoreThan3: types.contains('Tear') ? _bigTears : null,
      seamBreakageSizeMoreThan5: types.contains('Seam Breakage') ? _damage['Seam Breakage'] == 1 : null,
    );
  }

  Future<void> _scan() async {
    // Both sides are needed: damage on the back changes the decision too.
    if (_front == null || _back == null) {
      _choosePhoto(_front == null ? _Side.front : _Side.back);
      return;
    }
    if (_damage.isEmpty && !_noDamage) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Under “Is there any damage?”, pick “No damage”, or “Yes” and what applies.')));
      return;
    }
    FocusScope.of(context).unfocus();
    final brand = _brandController.text.trim();
    final input = _manualInput();
    final result = DecisionService.decide(input, brand: brand);
    final materials = _materials
        .where((m) => m.name.text.trim().isNotEmpty)
        .map((m) => MaterialEntry(name: m.name.text.trim(), percent: int.tryParse(m.percent.text.trim())))
        .toList();

    final sortData = SortData(
      sid: _session.id,
      front: _front,
      back: _back,
      tag: _tag,
      surveyData: SurveyData(reason: 'Not provided', timeOwning: 'Not provided', brand: brand.isEmpty ? 'Not provided' : brand, thrifted: false, style: 'Not provided', timesWorn: 'Not provided', price: 'Not provided'),
      manualInputData: input,
      price: result.estimatedOriginalPrice,
      decision: result.decision,
      conditionScore: result.conditionScore,
      itemType: _itemType,
      size: _size,
      colour: _colour,
      materials: materials,
      resaleLow: result.resaleLow,
      resaleHigh: result.resaleHigh,
      reason: result.reason,
    );

    // With reduced motion on, go straight to the result.
    if (!(MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      setState(() => _analyzing = true);
      try {
        await _analysis.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
    }
    if (!mounted) return;
    final finished = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => SortResultScreen(sortData: sortData, photo: _front, session: _session, gateway: widget.gateway)),
    );
    if (!mounted) return;
    setState(() => _analyzing = false);
    _analysis.reset();
    if (finished == true) _reset();
  }

  @override
  Widget build(BuildContext context) {
    // Read from the window: the tab scaffold above hides the keyboard's size.
    final keyboardOpen = View.of(context).viewInsets.bottom > 0;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: GestureDetector(
          // Tapping the background closes the keyboard. Screen readers don't
          // need it announced as a full-screen button.
          excludeFromSemantics: true,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Stack(children: [
            ListView(
            // The bottom space lets the last card stop just above the button.
            padding: EdgeInsets.fromLTRB(20, 24, 20, keyboardOpen ? 24 : _scanBarHeight + 12),
            children: [
              Semantics(header: true, child: Text('Sort your clothes', style: Figma.heading(30, weight: FontWeight.w700))),
              const SizedBox(height: 4),
              Text('Photos of both sides, then a few details.', style: Figma.body(15)),
              const SizedBox(height: 14),
              _instructions(),
              const SizedBox(height: 14),
              _photoBox(_Side.front),
              const SizedBox(height: 12),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: _photoBox(_Side.back)),
                const SizedBox(width: 12),
                Expanded(child: _photoBox(_Side.tag)),
              ]),
              const SizedBox(height: 8),
              Text(
                _front == null
                    ? 'Add photos of the front and back first.'
                    : _back == null
                        ? 'Front added. Now turn it over and add the back.'
                        : 'Both sides added. Answer the damage question, then tap Scan now.',
                style: Figma.body(14, color: Figma.muted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Text('Additional Details', style: Figma.body(18, color: Figma.ink, weight: FontWeight.w600)),
              Text('Sorty doesn’t assess your photos yet. The advice comes from the brand and damage you enter.', style: Figma.body(13)),
              const SizedBox(height: 14),
              SoftCard(
                title: 'Is there any damage? (required)',
                icon: Icons.healing_outlined,
                hint: 'This changes the advice.',
                child: Wrap(spacing: 8, runSpacing: 8, children: [
                  _chip('No damage', _noDamage, () => setState(() {
                    _noDamage = !_noDamage;
                    if (_noDamage) {
                      _hasDamage = false;
                      _damage.clear();
                    }
                  })),
                  _chip('Yes, there is', _hasDamage, () => setState(() {
                    _hasDamage = !_hasDamage;
                    _noDamage = false;
                    if (!_hasDamage) _damage.clear();
                  })),
                ]),
              ),
              if (_hasDamage) ...[
                const SizedBox(height: 14),
                SoftCard(
                  title: 'What kind, and how bad?',
                  icon: Icons.search_rounded,
                  hint: 'Pick all that apply.',
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _damageOptions.keys.map((d) {
                        final selected = _damage.containsKey(d);
                        return _chip(d, selected, () => setState(() {
                          if (selected) {
                            _damage.remove(d);
                          } else {
                            final options = _damageOptions[d]!;
                            _damage[d] = options.isEmpty ? null : options.first.value;
                          }
                        }));
                      }).toList(),
                    ),
                    if (_damage.containsKey('Tear')) ...[
                      _question('How many tears?', ['1–2', 'More than 2'], _manyTears ? 1 : 0, (i) => setState(() => _manyTears = i == 1)),
                      _question('How big is the largest?', ['3 cm or less', 'Over 3 cm'], _bigTears ? 1 : 0, (i) => setState(() => _bigTears = i == 1)),
                    ],
                    for (final d in _damage.keys.where((d) => _damageOptions[d]!.isNotEmpty)) _severityRow(d),
                  ]),
                ),
              ],
              const SizedBox(height: 14),
              SoftCard(
                title: 'Brand',
                icon: Icons.label_outline,
                hint: 'Optional. This changes the advice. Leave it blank if you don’t know.',
                child: _brandField(),
              ),
              const SizedBox(height: 14),
              SoftCard(
                title: 'What is it?',
                icon: Icons.checkroom_outlined,
                hint: 'Optional. Used for matches and impact estimates, not the advice.',
                child: Wrap(spacing: 8, runSpacing: 8, children: itemTypes.map((t) => _chip(t, _itemType == t, () => setState(() => _itemType = _itemType == t ? null : t))).toList()),
              ),
              const SizedBox(height: 14),
              SoftCard(
                title: 'Size and colour',
                icon: Icons.straighten_rounded,
                hint: 'Optional. Helps others find it in Up for grabs.',
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Wrap(spacing: 8, runSpacing: 8, children: [for (final x in sizeChoices) _chip(x, _size == x, () => setState(() => _size = _size == x ? null : x))]),
                  const SizedBox(height: 14),
                  Wrap(spacing: 8, runSpacing: 8, children: [for (final x in colourChoices) _chip(x, _colour == x, () => setState(() => _colour = _colour == x ? null : x))]),
                ]),
              ),
              const SizedBox(height: 14),
              SoftCard(
                title: 'Material',
                icon: Icons.texture_outlined,
                hint: 'Optional. Check your product label. This doesn’t change the advice.',
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (var i = 0; i < _materials.length; i++) _materialRow(i),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _addMaterial,
                      icon: const Icon(Icons.add, color: Figma.ink, size: 20),
                      label: Text('Add material', style: Figma.body(15, color: Figma.ink, weight: FontWeight.w600)),
                    ),
                  ),
                ]),
              ),
            ],
          ),
            // Hidden while typing, so it doesn't cover the field.
            if (!keyboardOpen) Positioned(left: 0, right: 0, bottom: 0, child: _scanBar()),
          ]),
        ),
      ),
    );
  }

  static const double _scanButtonHeight = 58;
  static const double _scanBarHeight = _scanButtonHeight + 24;

  /// Stays above the tab bar while the form scrolls behind it.
  Widget _scanBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (_analyzing) ...[_analysisCard(), const SizedBox(height: 12)],
        SizedBox(
          height: _scanButtonHeight,
          child: FilledButton(
            onPressed: _analyzing ? null : _scan,
            style: FilledButton.styleFrom(
              backgroundColor: Figma.lavenderDark,
              foregroundColor: Colors.white,
              // Solid, so the form doesn't show through while analysing.
              disabledBackgroundColor: Figma.lavenderDark,
              disabledForegroundColor: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(
              _front == null ? 'Add the front' : _back == null ? 'Add the back' : 'Scan now',
              style: Figma.heading(24, color: Colors.white, weight: FontWeight.w700),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _instructions() {
    return SoftCard(
      title: 'For a good photo',
      icon: Icons.photo_camera_outlined,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final tip in photoTips)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text('• $tip', style: Figma.body(15, color: Figma.ink)),
          ),
      ]),
    );
  }

  /// A photo slot, as on `main`: the front is the big box, the back and brand
  /// tag sit underneath as smaller cards with their name on the photo.
  Widget _photoBox(_Side side) {
    final photo = switch (side) { _Side.front => _front, _Side.back => _back, _Side.tag => _tag };
    final name = side.label.toLowerCase();
    final big = side == _Side.front;
    final radius = BorderRadius.circular(big ? 20 : 16);
    return Semantics(
      button: true,
      label: photo == null ? 'Add a photo of the $name' : 'Change the $name photo',
      excludeSemantics: true,
      // Same action, so screen readers can use it (excludeSemantics drops the child's).
      onTap: () => _choosePhoto(side),
      child: GestureDetector(
        onTap: () => _choosePhoto(side),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          height: big ? (photo == null ? 190 : 260) : 120,
          decoration: BoxDecoration(
            color: photo == null ? (big ? Figma.lilac : Colors.white) : null,
            borderRadius: radius,
            border: photo == null ? Border.all(color: big ? Figma.lavender : Figma.outline, width: big ? 2 : 1.5) : null,
            boxShadow: photo == null ? null : softShadow,
            image: photo != null ? DecorationImage(image: localPhoto(photo), fit: BoxFit.cover) : null,
          ),
          child: photo == null
              ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(
                    padding: EdgeInsets.all(big ? 16 : 8),
                    decoration: BoxDecoration(color: Figma.lavenderDark.withValues(alpha: 0.12), shape: BoxShape.circle),
                    child: Icon(Icons.camera_alt_rounded, size: big ? 36 : 24, color: Figma.lavenderDark),
                  ),
                  SizedBox(height: big ? 10 : 6),
                  Text(side.label, style: Figma.body(big ? 17 : 15, color: Figma.ink, weight: FontWeight.w700)),
                  Text(side.required ? 'Required' : 'Optional',
                      style: Figma.body(13, color: side.required ? Figma.lavenderDark : Figma.muted, weight: side.required ? FontWeight.w700 : FontWeight.w400)),
                ])
              : Stack(children: [
                  // Name on a dark fade along the bottom, so it reads on any photo.
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(10, 16, 10, 8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.black.withValues(alpha: 0.65), Colors.transparent]),
                        borderRadius: BorderRadius.vertical(bottom: radius.bottomLeft),
                      ),
                      child: Text(side.label, style: Figma.body(14, color: Colors.white, weight: FontWeight.w700)),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(20)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.edit, color: Colors.white, size: 14),
                        const SizedBox(width: 4),
                        Text('Change', style: Figma.body(13, color: Colors.white, weight: FontWeight.w600)),
                      ]),
                    ),
                  ),
                ]),
        ),
      ),
    );
  }

  /// A progress bar that steps through what the advice is based on: the
  /// damage and brand entered, never the photos. No percentage or
  /// "analysis" wording, so it doesn't suggest the photos are examined.
  Widget _analysisCard() {
    final brand = _brandController.text.trim();
    final told = [
      if (_damage.isEmpty) 'No damage' else ..._damage.keys,
      brand.isEmpty ? 'No brand given' : brand,
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: SoftCard(
        child: AnimatedBuilder(
          animation: _analysis,
          builder: (context, _) {
            final t = _analysis.value;
            final step = t < 0.34
                ? 'Checking the damage you entered…'
                : t < 0.67
                    ? 'Checking the brand…'
                    : 'Working out your options…';
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(gradient: Figma.heroGradient, borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.checklist_rounded, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text('Working out your result', style: Figma.body(17, color: Figma.ink, weight: FontWeight.w700))),
              ]),
              const SizedBox(height: 4),
              Text('From the damage and brand you entered. Photos aren’t assessed.', style: Figma.body(13, color: Figma.inkSoft)),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(value: t, minHeight: 6, color: Figma.lavenderDark, backgroundColor: Figma.lilac),
              ),
              const SizedBox(height: 8),
              Semantics(liveRegion: true, child: Text(step, style: Figma.body(14, color: Figma.inkSoft))),
              const SizedBox(height: 10),
              Wrap(spacing: 6, runSpacing: 6, children: [for (final x in told) TagChip(x, warning: x != 'No damage' && _damage.containsKey(x))]),
            ]);
          },
        ),
      ),
    );
  }

  Widget _chip(String text, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(text),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      labelStyle: Figma.body(14, color: selected ? Colors.white : Figma.ink, weight: selected ? FontWeight.w700 : FontWeight.w500),
      selectedColor: Figma.lavenderDark,
      backgroundColor: Colors.white,
      side: BorderSide(color: selected ? Figma.lavenderDark : Figma.outline),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  Widget _field(TextEditingController c, String hint, {TextInputType? keyboard, Widget? suffix}) {
    return TextField(
      controller: c,
      keyboardType: keyboard,
      style: Figma.body(15, color: Figma.ink),
      decoration: InputDecoration(
        suffixIcon: suffix,
        hintText: hint,
        hintStyle: Figma.body(15, color: Figma.muted),
        filled: true,
        fillColor: const Color(0xFFF1EEF4),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Figma.lavenderDark, width: 2)),
      ),
    );
  }

  /// Suggests known brands as you type. Anything else typed is kept as is.
  Widget _brandField() {
    return RawAutocomplete<String>(
      textEditingController: _brandController,
      focusNode: _brandFocus,
      optionsBuilder: (value) {
        final typed = value.text.trim();
        // Nothing to suggest once it already matches a brand exactly.
        if (DecisionService.knownBrand(typed) == typed) return const <String>[];
        return DecisionService.brandSuggestions(typed);
      },
      onSelected: (_) => _brandFocus.unfocus(),
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) => TextField(
        controller: controller,
        focusNode: focusNode,
        textCapitalization: TextCapitalization.words,
        onSubmitted: (_) => onSubmitted(),
        style: Figma.body(15, color: Figma.ink),
        decoration: InputDecoration(
          hintText: 'e.g. Levi’s, Patagonia, H&M',
          hintStyle: Figma.body(15, color: Figma.muted),
          filled: true,
          fillColor: const Color(0xFFF1EEF4),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Figma.lavenderDark, width: 2)),
        ),
      ),
      optionsViewBuilder: (context, onSelected, options) => Align(
        alignment: Alignment.topLeft,
        child: Material(
          elevation: 4,
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 260, maxWidth: MediaQuery.sizeOf(context).width - 72),
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 6),
              shrinkWrap: true,
              children: [
                for (final o in options)
                  ListTile(
                    dense: true,
                    title: Text(o, style: Figma.body(15, color: Figma.ink)),
                    onTap: () => onSelected(o),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _materialRow(int i) {
    final m = _materials[i];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Expanded(
          flex: 3,
          child: _field(
            m.name,
            'Type or pick',
            suffix: PopupMenuButton<String>(
              tooltip: 'Pick a material',
              icon: const Icon(Icons.arrow_drop_down, color: Figma.ink),
              color: Colors.white,
              onSelected: (v) => m.name.text = v,
              itemBuilder: (_) => [
                for (final choice in materialChoices) PopupMenuItem(value: choice, child: Text(choice, style: Figma.body(15, color: Figma.ink))),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: _field(m.percent, '%', keyboard: TextInputType.number)),
        IconButton(
          tooltip: 'Remove material',
          onPressed: () => _removeMaterial(i),
          icon: const Icon(Icons.cancel_outlined, color: Figma.inkSoft),
        ),
      ]),
    );
  }

  Widget _question(String label, List<String> answers, int selected, ValueChanged<int> onPick) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: Figma.body(13, color: Figma.inkSoft)),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [for (var i = 0; i < answers.length; i++) _chip(answers[i], selected == i, () => onPick(i))]),
      ]),
    );
  }

  Widget _severityRow(String damage) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(damage, style: Figma.body(13, color: Figma.inkSoft)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _damageOptions[damage]!
              .map((s) => _chip(s.label, _damage[damage] == s.value, () => setState(() => _damage[damage] = s.value)))
              .toList(),
        ),
      ]),
    );
  }
}

/// The three photo slots on the Sort screen.
enum _Side {
  front('Front', 'Photo of the front', true),
  back('Back', 'Photo of the back', true),
  tag('Brand tag', 'Photo of the brand tag', false);

  const _Side(this.label, this.sheetTitle, this.required);
  final String label;
  final String sheetTitle;
  final bool required;
}
