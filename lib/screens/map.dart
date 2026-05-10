import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sorty/screens/main_navigation.dart';
import 'package:sorty/theme/app_colors.dart';

const Color dreamstillOrange = Color(0xFFD4762C);
const String _googleMapUrl = 'https://www.google.com/maps/d/u/0/viewer?ll=49.26109323073162%2C-123.13315022156513&z=13&mid=1WXXfq41FiZDKdUmWJeq09lVuv_wBK-Q';
const String _googleMapEmbed = 'https://www.google.com/maps/d/u/0/embed?ll=49.26109323073162%2C-123.13315022156513&z=13&mid=1WXXfq41FiZDKdUmWJeq09lVuv_wBK-Q';

class MapScreen extends StatefulWidget {
  final String? decision;
  const MapScreen({super.key, this.decision});

  @override
  MapScreenState createState() => MapScreenState();
}

class MapScreenState extends State<MapScreen> {
  String? _selectedCategory;

  final Map<String, List<_LocationItem>> _locationCategories = {
    'Resell': [
      _LocationItem('Hunter & Hare', '311 W Cordova St, Gastown', Icons.sell_outlined),
      _LocationItem('Mintage Vintage', '242 E Hastings St', Icons.sell_outlined),
      _LocationItem('Front & Company', '3772 Main St', Icons.sell_outlined),
      _LocationItem('Turnabout Luxury Resale', '3121 Granville St', Icons.sell_outlined),
      _LocationItem('Mine & Yours', '2302 Main St', Icons.sell_outlined),
    ],
    'Donate': [
      _LocationItem('Salvation Army Thrift Store', 'Multiple locations', Icons.volunteer_activism_outlined),
      _LocationItem('Value Village Vancouver', '1820 E Hastings St', Icons.volunteer_activism_outlined),
      _LocationItem('Big Brothers Clothing', '1338 W 6th Ave', Icons.volunteer_activism_outlined),
      _LocationItem('DTES Women\'s Centre', '302 Columbia St', Icons.volunteer_activism_outlined),
    ],
    'Recycle': [
      _LocationItem('Our Social Fabric', '310 W Hastings St', Icons.recycling),
      _LocationItem('FabCycle', '312 Main St', Icons.recycling),
      _LocationItem('H&M Clothing Recycling', 'Robson St', Icons.recycling),
      _LocationItem('UNIQLO Recycling', '725 Granville St', Icons.recycling),
    ],
    'Repair': [
      _LocationItem('Busy Bee Tailor', '2183 W 4th Ave, Kitsilano', Icons.build_outlined),
      _LocationItem('Main Street Mending Co.', '4391 Main St', Icons.build_outlined),
      _LocationItem('Vancouver Repair Café', 'Various community centres', Icons.build_outlined),
      _LocationItem('Sew & Sew Alterations', '873 Beatty St', Icons.build_outlined),
    ],
  };

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.decision;
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Resell': return AppColors.resell;
      case 'Donate': return AppColors.donate;
      case 'Recycle': return AppColors.recycle;
      case 'Repair': return dreamstillOrange;
      default: return AppColors.primary;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Resell': return Icons.sell_outlined;
      case 'Donate': return Icons.volunteer_activism_outlined;
      case 'Recycle': return Icons.recycling;
      case 'Repair': return Icons.build_outlined;
      default: return Icons.location_on;
    }
  }

  Future<void> _openMap() async {
    final uri = Uri.parse(_googleMapUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _searchLocation(String name, String address) async {
    final query = Uri.encodeComponent('$name $address Vancouver BC');
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () {
            if (widget.decision != null) {
              Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
              MainNavigation.navigationKey.currentState?.updateIndex(0);
            } else {
              Navigator.pop(context);
            }
          },
        ),
        title: Text(
          widget.decision != null ? '${widget.decision} Locations' : 'Find Locations',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        ),
        actions: [
          TextButton.icon(
            onPressed: _openMap,
            icon: const Icon(Icons.open_in_new, size: 18, color: dreamstillOrange),
            label: Text('Full Map', style: GoogleFonts.poppins(fontSize: 13, color: dreamstillOrange, fontWeight: FontWeight.w500)),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.divider),
        ),
      ),
      body: Column(
        children: [
          // Map preview
          GestureDetector(
            onTap: _openMap,
            child: Container(
              height: 220,
              width: double.infinity,
              color: Colors.grey[200],
              child: kIsWeb
                  ? HtmlElementView(viewType: 'map-iframe-$_googleMapEmbed')
                  : Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter, end: Alignment.bottomCenter,
                              colors: [dreamstillOrange.withValues(alpha: 0.1), dreamstillOrange.withValues(alpha: 0.05)],
                            ),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.map_rounded, size: 48, color: dreamstillOrange.withValues(alpha: 0.5)),
                                const SizedBox(height: 8),
                                Text('Tap to open interactive map', style: GoogleFonts.poppins(fontSize: 14, color: dreamstillOrange, fontWeight: FontWeight.w500)),
                                const SizedBox(height: 4),
                                Text('Vancouver drop-off locations', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textTertiary)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          // Category filter
          _buildCategoryFilter(),
          // Location list
          Expanded(child: _buildLocationList()),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    final categories = ['Resell', 'Donate', 'Recycle', 'Repair'];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      color: Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            _buildFilterChip(null, 'All', AppColors.primary),
            ...categories.map((c) => _buildFilterChip(c, c, _getCategoryColor(c))),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String? value, String label, Color color) {
    final isSelected = _selectedCategory == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (value != null) ...[
              Icon(_getCategoryIcon(value), size: 14, color: isSelected ? Colors.white : color),
              const SizedBox(width: 4),
            ],
            Text(label),
          ],
        ),
        labelStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: isSelected ? Colors.white : AppColors.textSecondary),
        selected: isSelected,
        selectedColor: color,
        backgroundColor: AppColors.surfaceVariant,
        showCheckmark: false,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        onSelected: (_) => setState(() => _selectedCategory = _selectedCategory == value ? null : value),
      ),
    );
  }

  Widget _buildLocationList() {
    final entries = _selectedCategory != null
        ? {_selectedCategory!: _locationCategories[_selectedCategory!] ?? []}
        : _locationCategories;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: entries.entries.expand((entry) {
        final category = entry.key;
        final locations = entry.value;
        final color = _getCategoryColor(category);
        return [
          Padding(
            padding: const EdgeInsets.only(bottom: 8, top: 8),
            child: Row(children: [
              Icon(_getCategoryIcon(category), size: 18, color: color),
              const SizedBox(width: 8),
              Text(category, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                child: Text('${locations.length}', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
              ),
            ]),
          ),
          ...locations.map((loc) => _buildLocationCard(loc, color)),
          const SizedBox(height: 4),
        ];
      }).toList(),
    );
  }

  Widget _buildLocationCard(_LocationItem location, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
          child: Icon(location.icon, color: color, size: 20),
        ),
        title: Text(location.name, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
        subtitle: Text(location.address, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textTertiary)),
        trailing: GestureDetector(
          onTap: () => _searchLocation(location.name, location.address),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: dreamstillOrange.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.directions, color: dreamstillOrange, size: 20),
          ),
        ),
        onTap: () => _searchLocation(location.name, location.address),
      ),
    );
  }
}

class _LocationItem {
  final String name;
  final String address;
  final IconData icon;
  const _LocationItem(this.name, this.address, this.icon);
}
