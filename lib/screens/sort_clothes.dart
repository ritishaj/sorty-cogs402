import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sorty/data/demo_wishlists.dart';
import 'package:sorty/models/manual_input_data.dart';
import 'package:sorty/models/sort_data.dart';
import 'package:sorty/models/survey_data.dart';
import 'package:sorty/screens/sort_result.dart';
import 'package:sorty/services/decision_service.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/local_photo.dart';
import 'package:uuid/uuid.dart';

/// Sort (Figma: "Sort"): front and back photos, then optional details,
/// then "Scan now".
class SortClothesScreen extends StatefulWidget {
  const SortClothesScreen({super.key});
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
  'Tear': [_Severity('1–2 small', 0), _Severity('1–2 over 3 cm', 1), _Severity('More than 2', 2)],
  'Seam Breakage': [_Severity('Up to 5 cm', 0), _Severity('Over 5 cm', 1)],
  'Missing Button': [],
};

class _SortClothesScreenState extends State<SortClothesScreen> {
  final ImagePicker _picker = ImagePicker();
  final _brandController = TextEditingController();
  XFile? _front;
  XFile? _back;
  String? _itemType;
  final List<({TextEditingController name, TextEditingController percent})> _materials = [];
  final Map<String, int?> _damage = {}; // damage type -> chosen severity value

  @override
  void initState() {
    super.initState();
    _addMaterial();
  }

  @override
  void dispose() {
    _brandController.dispose();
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
      _itemType = null;
      _damage.clear();
      _brandController.clear();
      for (final m in _materials) {
        m.name.dispose();
        m.percent.dispose();
      }
      _materials.clear();
    });
    _addMaterial();
  }

  Future<void> _pick(ImageSource source, {required bool back}) async {
    try {
      final f = await _picker.pickImage(source: source, imageQuality: 85, maxWidth: 1800, maxHeight: 1800);
      if (f != null) setState(() => back ? _back = f : _front = f);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open the camera or photos.')));
    }
  }

  void _choosePhoto({required bool back}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(back ? 'Photo of the back' : 'Photo of the front', style: Figma.heading(22)),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined, color: Figma.ink),
            title: Text('Take a photo', style: Figma.body(16, color: Figma.ink)),
            onTap: () { Navigator.pop(ctx); _pick(ImageSource.camera, back: back); },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined, color: Figma.ink),
            title: Text('Choose from photos', style: Figma.body(16, color: Figma.ink)),
            onTap: () { Navigator.pop(ctx); _pick(ImageSource.gallery, back: back); },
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
      tearsMoreThan2: types.contains('Tear') ? _damage['Tear'] == 2 : null,
      tearsSizeMoreThan3: types.contains('Tear') ? _damage['Tear'] == 1 : null,
      seamBreakageSizeMoreThan5: types.contains('Seam Breakage') ? _damage['Seam Breakage'] == 1 : null,
    );
  }

  Future<void> _scan() async {
    // Both sides are needed: damage on the back changes the decision too.
    if (_front == null || _back == null) {
      _choosePhoto(back: _front != null);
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
      sid: const Uuid().v4(),
      front: _front,
      back: _back,
      tag: null,
      surveyData: SurveyData(reason: 'Not provided', timeOwning: 'Not provided', brand: brand.isEmpty ? 'Not provided' : brand, thrifted: false, style: 'Not provided', timesWorn: 'Not provided', price: 'Not provided'),
      manualInputData: input,
      price: result.estimatedOriginalPrice,
      decision: result.decision,
      conditionScore: result.conditionScore,
      itemType: _itemType,
      materials: materials,
      resaleLow: result.resaleLow,
      resaleHigh: result.resaleHigh,
      reason: result.reason,
    );

    final finished = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => SortResultScreen(sortData: sortData, photo: _front)),
    );
    if (finished == true && mounted) _reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
            children: [
              Text('Let’s get to it', style: Figma.heading(28)),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(child: _photoBox(back: false)),
                const SizedBox(width: 12),
                Expanded(child: _photoBox(back: true)),
              ]),
              const SizedBox(height: 20),
              SizedBox(
                height: 58,
                child: FilledButton(
                  onPressed: _scan,
                  style: FilledButton.styleFrom(
                    backgroundColor: Figma.lavender,
                    foregroundColor: Figma.ink,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    _front == null ? 'Add the front' : _back == null ? 'Add the back' : 'Scan now',
                    style: Figma.heading(26, weight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  _front == null
                      ? 'Take a photo of the front and the back, then we will make a decision for you'
                      : _back == null
                          ? 'Front added. Now turn it over and add the back.'
                          : 'Both sides added. Add details below if you like, then tap Scan now.',
                  style: Figma.body(14, color: Figma.muted),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 28),
              Text('Additional Details', style: Figma.body(18, color: Figma.ink, weight: FontWeight.w600)),
              Text('Optional, but it helps the decision', style: Figma.body(13, color: Figma.muted)),
              const SizedBox(height: 16),
              _label('What is it?'),
              Wrap(spacing: 8, runSpacing: 8, children: itemTypes.map((t) => _chip(t, _itemType == t, () => setState(() => _itemType = _itemType == t ? null : t))).toList()),
              const SizedBox(height: 20),
              _label('Brand'),
              _field(_brandController, 'e.g. Levi’s, Patagonia, H&M'),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(child: _label('Material')),
                IconButton(
                  tooltip: 'Add material',
                  onPressed: _addMaterial,
                  icon: const Icon(Icons.add, color: Figma.ink),
                ),
              ]),
              for (var i = 0; i < _materials.length; i++) _materialRow(i),
              Text('check your product label', style: Figma.body(12, color: Figma.muted)),
              const SizedBox(height: 20),
              _label('Any damage?'),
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
              for (final d in _damage.keys.where((d) => _damageOptions[d]!.isNotEmpty)) _severityRow(d),
            ],
          ),
        ),
      ),
    );
  }

  Widget _photoBox({required bool back}) {
    final photo = back ? _back : _front;
    final side = back ? 'Back' : 'Front';
    return Semantics(
      button: true,
      label: photo == null ? 'Add a photo of the ${side.toLowerCase()}' : 'Change the ${side.toLowerCase()} photo',
      child: GestureDetector(
        onTap: () => _choosePhoto(back: back),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(side, style: Figma.body(15, color: Figma.ink, weight: FontWeight.w600)),
          const SizedBox(height: 6),
          AspectRatio(
            aspectRatio: 0.8,
            child: Container(
              decoration: BoxDecoration(
                color: Figma.pink,
                borderRadius: BorderRadius.circular(20),
                image: photo != null ? DecorationImage(image: localPhoto(photo), fit: BoxFit.cover) : null,
              ),
              child: photo == null
                  ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(back ? Icons.flip_outlined : Icons.add_a_photo_outlined, size: 56, color: Figma.ink),
                      const SizedBox(height: 6),
                      Text('Add ${side.toLowerCase()}', style: Figma.body(14, color: Figma.ink)),
                    ])
                  : Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Chip(
                          avatar: const Icon(Icons.edit, size: 14),
                          label: Text('Change', style: Figma.body(12, color: Figma.ink)),
                          backgroundColor: Colors.white,
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: Figma.body(15, color: Figma.ink, weight: FontWeight.w500)),
      );

  Widget _chip(String text, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(text),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      labelStyle: Figma.body(14, color: Figma.ink),
      selectedColor: Figma.pink,
      backgroundColor: Colors.white,
      side: BorderSide(color: selected ? Figma.lavenderDark : const Color(0xFFE2DDE6)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  Widget _field(TextEditingController c, String hint, {TextInputType? keyboard}) {
    return TextField(
      controller: c,
      keyboardType: keyboard,
      style: Figma.body(15, color: Figma.ink),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: Figma.body(15, color: Figma.muted),
        filled: true,
        fillColor: const Color(0xFFF6F3F7),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _materialRow(int i) {
    final m = _materials[i];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Expanded(flex: 3, child: _field(m.name, 'Material, e.g. cotton')),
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
