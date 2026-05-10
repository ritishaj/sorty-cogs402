import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sorty/models/damage_marker.dart';
import 'package:sorty/models/manual_input_data.dart';
import 'package:sorty/models/sort_data.dart';
import 'package:sorty/models/survey_data.dart';
import 'package:sorty/widgets/damage_marker_dialog.dart';
import 'dart:io';
import 'package:sorty/services/sort_service.dart';
import 'package:sorty/theme/app_colors.dart';
import 'package:sorty/screens/map.dart';
import 'package:sorty/screens/my_bundles.dart';
import 'package:sorty/screens/online_resellers.dart';

import 'package:uuid/uuid.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';

const Color dreamstillOrange = Color(0xFFD4762C);

class SortClothesScreen extends StatefulWidget {
  const SortClothesScreen({super.key});
  @override
  State<SortClothesScreen> createState() => _SortClothesScreenState();
}

class _SortClothesScreenState extends State<SortClothesScreen> {
  List<File?> _images = [null, null, null];
  List<List<DamageMarker>> _damageMarkers = [[], [], []];
  final ImagePicker _picker = ImagePicker();
  bool _isAnalyzing = false;
  bool _analysisComplete = false;
  bool _isSaving = false;
  String _decision = '';
  int _conditionScore = 0;
  List<String> _detectedDamages = [];
  int _resellPrice = 0;
  String? _brandName;
  bool? _accepted;

  Future<void> _pickImage(ImageSource source, int index) async {
    try {
      final XFile? f = await _picker.pickImage(source: source, imageQuality: 85, maxWidth: 1800, maxHeight: 1800);
      if (f != null) {
        setState(() {
          _images[index] = File(f.path);
          _damageMarkers[index] = [];
          _analysisComplete = false;
          _accepted = null;
        });
        if (index == 0) _runAnalysis();
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to pick image')));
    }
  }

  Future<void> _pickVideo() async {
    try {
      final XFile? f = await _picker.pickVideo(source: ImageSource.camera, maxDuration: const Duration(seconds: 30));
      if (f != null) {
        setState(() { _images[0] = File(f.path); _analysisComplete = false; _accepted = null; });
        _runAnalysis();
      }
    } catch (_) {}
  }

  void _runAnalysis() {
    setState(() { _isAnalyzing = true; _analysisComplete = false; });
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      final hasMarkers = _damageMarkers.any((l) => l.isNotEmpty);
      List<String> damages = [];
      int score = 4;
      if (hasMarkers) {
        for (final ml in _damageMarkers) {
          for (final m in ml) {
            if (m.damageType != null && !damages.contains(m.damageType)) damages.add(m.damageType!);
          }
        }
        score = damages.length >= 3 ? 1 : damages.length >= 2 ? 2 : 3;
      } else {
        damages = ['Minor wear detected'];
        score = 3;
      }

      String decision;
      switch (score) {
        case 4: decision = 'Resell'; break;
        case 3: decision = 'Donate'; break;
        case 2: decision = 'Repair'; break;
        default: decision = 'Recycle';
      }

      int price = 0;
      if (decision == 'Resell') {
        price = _brandName != null && _brandName!.isNotEmpty ? 30 : 15;
        if (score >= 4) price += 10;
      }

      setState(() {
        _isAnalyzing = false;
        _analysisComplete = true;
        _detectedDamages = damages;
        _conditionScore = score;
        _decision = decision;
        _resellPrice = price;
      });
    });
  }

  Color _decisionColor() {
    switch (_decision) {
      case 'Resell': return AppColors.resell;
      case 'Donate': return AppColors.donate;
      case 'Recycle': return AppColors.recycle;
      case 'Repair': return dreamstillOrange;
      default: return AppColors.primary;
    }
  }

  IconData _decisionIcon() {
    switch (_decision) {
      case 'Resell': return Icons.sell_outlined;
      case 'Donate': return Icons.volunteer_activism_outlined;
      case 'Recycle': return Icons.recycling;
      case 'Repair': return Icons.build_outlined;
      default: return Icons.help_outline;
    }
  }

  void _showImageSourceSheet(int index) {
    showModalBottomSheet(
      context: context, backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Text(index == 0 ? 'Add your garment' : 'Add photo', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          _sourceOption(Icons.camera_alt_rounded, 'Take a Photo', () { Navigator.pop(ctx); _pickImage(ImageSource.camera, index); }),
          _sourceOption(Icons.photo_library_rounded, 'Choose from Gallery', () { Navigator.pop(ctx); _pickImage(ImageSource.gallery, index); }),
          if (index == 0) _sourceOption(Icons.videocam_rounded, 'Record a Video', () { Navigator.pop(ctx); _pickVideo(); }),
          const SizedBox(height: 12),
        ]),
      ),
    );
  }

  Widget _sourceOption(IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: AppColors.primary)),
      title: Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textTertiary),
      onTap: onTap,
    );
  }

  void _saveDecision(bool accepted) {
    setState(() { _accepted = accepted; _isSaving = true; });

    final allMarkers = [..._damageMarkers[0], ..._damageMarkers[1], ..._damageMarkers[2]];
    final hasTears = allMarkers.any((m) => m.damageType == 'Tear');
    final tearCount = hasTears ? allMarkers.where((m) => m.damageType == 'Tear').length : 0;

    final manualInputData = ManualInputData.fromMarkers(
      damage: allMarkers.isNotEmpty || _detectedDamages.isNotEmpty,
      markers: allMarkers, tearsMoreThan2: tearCount > 2,
      tearsSizeMoreThan3: false, seamBreakageSizeMoreThan5: false,
    );

    final sortId = const Uuid().v4();
    final sortData = SortData(
      sid: sortId,
      front: _images[0] != null ? XFile(_images[0]!.path) : null,
      back: _images[1] != null ? XFile(_images[1]!.path) : null,
      tag: _images[2] != null ? XFile(_images[2]!.path) : null,
      surveyData: SurveyData(reason: 'Not provided', timeOwning: 'Not provided', brand: _brandName ?? 'Not provided', thrifted: false, style: 'Not provided', timesWorn: 'Not provided', price: 'Not provided'),
      manualInputData: manualInputData,
      price: _resellPrice,
      decision: accepted ? _decision : 'Rejected',
      conditionScore: _conditionScore,
    );

    SortService.backgroundStoreSortData(sortData, (success) {
      if (mounted) setState(() => _isSaving = false);
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(accepted ? 'Decision saved! ✓' : 'Feedback recorded'),
      backgroundColor: accepted ? AppColors.resell : AppColors.textSecondary,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final hasFront = _images[0] != null;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Sort Your Clothes', style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 4),
              Text('Snap a photo and we\'ll assess the condition', style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textTertiary)),
              const SizedBox(height: 20),
              _buildPhotoArea(),
              if (hasFront) ...[
                const SizedBox(height: 16),
                _buildBrandInput(),
                const SizedBox(height: 16),
                _buildOptionalPhotos(),
                const SizedBox(height: 16),
                _buildAnalysisSection(),
                if (_analysisComplete) ...[
                  const SizedBox(height: 16),
                  _buildDecisionCard(),
                  if (_decision == 'Resell') ...[
                    const SizedBox(height: 12),
                    _buildResellActions(),
                  ],
                  const SizedBox(height: 12),
                  _buildMapPreview(),
                  const SizedBox(height: 12),
                  _buildBundleButton(),
                  const SizedBox(height: 12),
                  _buildAcceptReject(),
                ],
                const SizedBox(height: 40),
              ],
            ]),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoArea() {
    return GestureDetector(
      onTap: () => _showImageSourceSheet(0),
      child: Container(
        width: double.infinity, height: _images[0] != null ? 280 : 200,
        decoration: BoxDecoration(
          color: _images[0] != null ? null : AppColors.cardPurple,
          borderRadius: BorderRadius.circular(20),
          border: _images[0] == null ? Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 2) : null,
          image: _images[0] != null ? DecorationImage(image: FileImage(_images[0]!), fit: BoxFit.cover) : null,
        ),
        child: _images[0] == null
            ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), shape: BoxShape.circle), child: const Icon(Icons.camera_alt_rounded, size: 40, color: AppColors.primary)),
                const SizedBox(height: 12),
                Text('Tap to photograph your garment', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.primary)),
                Text('Photo or Video', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textTertiary)),
              ])
            : Stack(children: [
                Positioned(top: 10, right: 10, child: GestureDetector(
                  onTap: () => _showImageSourceSheet(0),
                  child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(20)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.edit, color: Colors.white, size: 14), const SizedBox(width: 4), Text('Change', style: GoogleFonts.poppins(color: Colors.white, fontSize: 12))])),
                )),
              ]),
      ),
    );
  }

  Widget _buildBrandInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('What brand is this?', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        Text('Helps estimate resell value', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textTertiary)),
        const SizedBox(height: 10),
        TextFormField(
          onChanged: (v) { _brandName = v; if (_analysisComplete) _runAnalysis(); },
          style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'e.g. Nike, Levi\'s, H&M...', hintStyle: GoogleFonts.poppins(color: AppColors.textTertiary),
            prefixIcon: const Icon(Icons.label_outline, color: AppColors.textTertiary, size: 20),
            filled: true, fillColor: AppColors.surfaceVariant,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ]),
    );
  }

  Widget _buildOptionalPhotos() {
    return Row(children: [
      Expanded(child: _buildOptPhotoCard(1, 'Back View', Icons.flip_to_back)),
      const SizedBox(width: 12),
      Expanded(child: _buildOptPhotoCard(2, 'Brand Tag', Icons.label_outline)),
    ]);
  }

  Widget _buildOptPhotoCard(int idx, String label, IconData icon) {
    final has = _images[idx] != null;
    return GestureDetector(
      onTap: () => _showImageSourceSheet(idx),
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          color: has ? null : AppColors.surfaceVariant, borderRadius: BorderRadius.circular(14),
          border: has ? null : Border.all(color: AppColors.divider),
          image: has ? DecorationImage(image: FileImage(_images[idx]!), fit: BoxFit.cover) : null,
        ),
        child: has
            ? Stack(children: [
                Positioned(bottom: 0, left: 0, right: 0, child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.black.withValues(alpha: 0.6), Colors.transparent]), borderRadius: const BorderRadius.vertical(bottom: Radius.circular(14))),
                  child: Text(label, style: GoogleFonts.poppins(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500)),
                )),
                Positioned(top: 4, right: 4, child: GestureDetector(onTap: () => setState(() { _images[idx] = null; _damageMarkers[idx] = []; }),
                  child: Container(padding: const EdgeInsets.all(3), decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.5), shape: BoxShape.circle), child: const Icon(Icons.close, color: Colors.white, size: 14)))),
              ])
            : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(icon, size: 24, color: AppColors.textTertiary),
                const SizedBox(height: 4),
                Text(label, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                Text('Optional', style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textTertiary)),
              ]),
      ),
    );
  }

  Widget _buildAnalysisSection() {
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.auto_awesome, color: Colors.white, size: 18)),
          const SizedBox(width: 10),
          Text('Analysis', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          const Spacer(),
          if (_analysisComplete) GestureDetector(onTap: _runAnalysis, child: Text('Re-analyze', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w500))),
        ]),
        const SizedBox(height: 12),
        if (_isAnalyzing) ...[
          LinearProgressIndicator(backgroundColor: AppColors.surfaceVariant, color: AppColors.primary, borderRadius: BorderRadius.circular(4)),
          const SizedBox(height: 8),
          Text('Analyzing...', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary)),
        ] else if (_analysisComplete && _detectedDamages.isNotEmpty) ...[
          Wrap(spacing: 6, runSpacing: 6, children: _detectedDamages.map((d) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(16)),
            child: Text(d, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
          )).toList()),
        ],
      ]),
    );
  }

  Widget _buildDecisionCard() {
    final color = _decisionColor();
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.7)]), borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 6))]),
      child: Column(children: [
        Icon(_decisionIcon(), size: 36, color: Colors.white),
        const SizedBox(height: 8),
        Text('We recommend', style: GoogleFonts.poppins(fontSize: 13, color: Colors.white.withValues(alpha: 0.85))),
        Text(_decision, style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 6),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(4, (i) => Icon(i < _conditionScore ? Icons.star_rounded : Icons.star_outline_rounded, size: 22, color: Colors.white.withValues(alpha: i < _conditionScore ? 1 : 0.4)))),
        if (_decision == 'Resell') ...[
          const SizedBox(height: 10),
          Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(16)),
            child: Text('Est. value: \$$_resellPrice - \$${_resellPrice + 10}', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white))),
        ],
      ]),
    );
  }

  Widget _buildResellActions() {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OnlineResellersScreen())),
      child: Container(
        width: double.infinity, padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)]),
        child: Row(children: [
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppColors.resell.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.storefront, color: AppColors.resell, size: 20)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Sell Online', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            Text('Poshmark, Depop, Etsy & more', style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textTertiary)),
          ])),
          const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 20),
        ]),
      ),
    );
  }

  Widget _buildMapPreview() {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MapScreen(decision: _decision))),
      child: Container(
        width: double.infinity, padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)]),
        child: Row(children: [
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: _decisionColor().withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: Icon(Icons.map_outlined, color: _decisionColor(), size: 20)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Find Nearby Locations', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            Text('$_decision drop-off points', style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textTertiary)),
          ])),
          const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 20),
        ]),
      ),
    );
  }

  Widget _buildBundleButton() {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyBundlesScreen())),
      child: Container(
        width: double.infinity, padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)]),
        child: Row(children: [
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: dreamstillOrange.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.inventory_2_outlined, color: dreamstillOrange, size: 20)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Add to My Bundles', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            Text('Group by drop-off location', style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textTertiary)),
          ])),
          const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 20),
        ]),
      ),
    );
  }

  Widget _buildAcceptReject() {
    if (_accepted != null) {
      return Container(
        width: double.infinity, padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: _accepted! ? AppColors.resell.withValues(alpha: 0.1) : AppColors.surfaceVariant, borderRadius: BorderRadius.circular(14)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(_accepted! ? Icons.check_circle : Icons.cancel_outlined, color: _accepted! ? AppColors.resell : AppColors.textTertiary, size: 20),
          const SizedBox(width: 8),
          Text(_accepted! ? 'Decision accepted' : 'Decision rejected', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: _accepted! ? AppColors.resell : AppColors.textSecondary)),
        ]),
      );
    }
    return Row(children: [
      Expanded(child: GestureDetector(
        onTap: () => _saveDecision(true),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(color: AppColors.resell, borderRadius: BorderRadius.circular(14)),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
            const SizedBox(width: 6),
            Text('Accept', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
          ]),
        ),
      )),
      const SizedBox(width: 12),
      Expanded(child: GestureDetector(
        onTap: () => _saveDecision(false),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.divider)),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.close, color: AppColors.textSecondary, size: 20),
            const SizedBox(width: 6),
            Text('Not Right', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          ]),
        ),
      )),
    ]);
  }
}
