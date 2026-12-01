import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sorty/theme/app_colors.dart';

class AvatarSetupScreen extends StatefulWidget {
  const AvatarSetupScreen({super.key});

  @override
  State<AvatarSetupScreen> createState() => _AvatarSetupScreenState();
}

class _AvatarSetupScreenState extends State<AvatarSetupScreen> {
  static const Color _brandOrange = Color(0xFFD4762C);

  int _selectedSkinTone = 2;
  int _selectedHairStyle = 0;
  int _selectedShirt = 0;
  int _selectedPants = 0;
  int _selectedAccessory = -1;

  static const List<Color> _skinTones = [
    Color(0xFFFDEBD0),
    Color(0xFFF5CBA7),
    Color(0xFFD4A76A),
    Color(0xFFA67C52),
    Color(0xFF8D5524),
    Color(0xFF5C3317),
  ];

  static const List<_HairOption> _hairStyles = [
    _HairOption(label: 'Short', icon: Icons.face, color: Color(0xFF2C1810)),
    _HairOption(label: 'Long', icon: Icons.face_3, color: Color(0xFF4A2C17)),
    _HairOption(label: 'Curly', icon: Icons.face_4, color: Color(0xFF1A1A2E)),
    _HairOption(label: 'Wavy', icon: Icons.face_2, color: Color(0xFF8B4513)),
    _HairOption(label: 'Bun', icon: Icons.face_5, color: Color(0xFFD4762C)),
    _HairOption(label: 'Buzz', icon: Icons.face_6, color: Color(0xFF2C2C2C)),
  ];

  static const List<_OutfitOption> _shirts = [
    _OutfitOption(label: 'Tee', color: AppColors.primary),
    _OutfitOption(label: 'Tank', color: AppColors.accent),
    _OutfitOption(label: 'Hoodie', color: AppColors.resell),
    _OutfitOption(label: 'Blouse', color: AppColors.donate),
    _OutfitOption(label: 'Crop', color: Color(0xFFD4762C)),
  ];

  static const List<_OutfitOption> _pants = [
    _OutfitOption(label: 'Jeans', color: Color(0xFF3B5998)),
    _OutfitOption(label: 'Shorts', color: AppColors.recycle),
    _OutfitOption(label: 'Skirt', color: AppColors.accent),
    _OutfitOption(label: 'Joggers', color: AppColors.textSecondary),
    _OutfitOption(label: 'Cargo', color: AppColors.resell),
  ];

  static const List<_OutfitOption> _accessories = [
    _OutfitOption(label: 'Beanie', color: AppColors.repair),
    _OutfitOption(label: 'Shades', color: AppColors.textPrimary),
    _OutfitOption(label: 'Scarf', color: AppColors.primary),
    _OutfitOption(label: 'Watch', color: AppColors.recycle),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    _buildAvatarPreview(),
                    const SizedBox(height: 24),
                    _buildSkinToneSelector(),
                    const SizedBox(height: 24),
                    _buildHairStyleSelector(),
                    const SizedBox(height: 24),
                    _buildOutfitSection('Shirt', _shirts, _selectedShirt,
                        (i) => setState(() => _selectedShirt = i)),
                    const SizedBox(height: 24),
                    _buildOutfitSection('Pants', _pants, _selectedPants,
                        (i) => setState(() => _selectedPants = i)),
                    const SizedBox(height: 24),
                    _buildAccessorySection(),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Create Avatar',
                  style: GoogleFonts.alegreyaSans(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Design your sustainable style icon!',
                  style: GoogleFonts.alegreyaSans(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _brandOrange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.auto_awesome,
                color: _brandOrange, size: 26),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarPreview() {
    final skinColor = _skinTones[_selectedSkinTone];
    final shirtColor = _shirts[_selectedShirt].color;
    final pantsColor = _pants[_selectedPants].color;
    final hairStyle = _hairStyles[_selectedHairStyle];

    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 30),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary.withValues(alpha: 0.08),
              _brandOrange.withValues(alpha: 0.06),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.15),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            // Hair
            Container(
              width: 72,
              height: 28,
              decoration: BoxDecoration(
                color: hairStyle.color,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(36),
                  topRight: Radius.circular(36),
                ),
              ),
            ),
            // Head
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: skinColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: skinColor
                          .withValues(alpha: 0.5),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                ),
                // Eyes
                Positioned(
                  top: 22,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AppColors.textPrimary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AppColors.textPrimary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
                // Smile
                Positioned(
                  top: 42,
                  child: Container(
                    width: 18,
                    height: 9,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: AppColors.accent.withValues(alpha: 0.7),
                          width: 3,
                        ),
                      ),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                    ),
                  ),
                ),
                // Accessory
                if (_selectedAccessory == 0)
                  Positioned(
                    top: -8,
                    child: Container(
                      width: 76,
                      height: 24,
                      decoration: BoxDecoration(
                        color: _accessories[0].color,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                    ),
                  ),
                if (_selectedAccessory == 1)
                  Positioned(
                    top: 18,
                    child: Container(
                      width: 50,
                      height: 16,
                      decoration: BoxDecoration(
                        color: _accessories[1].color.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            // Neck
            Container(
              width: 20,
              height: 10,
              color: skinColor,
            ),
            // Shirt
            Container(
              width: 90,
              height: 60,
              decoration: BoxDecoration(
                color: shirtColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
                boxShadow: [
                  BoxShadow(
                    color: shirtColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            // Scarf accessory
            if (_selectedAccessory == 2)
              Container(
                width: 60,
                height: 8,
                margin: const EdgeInsets.only(bottom: 2),
                decoration: BoxDecoration(
                  color: _accessories[2].color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            const SizedBox(height: 2),
            // Pants
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 55,
                  decoration: BoxDecoration(
                    color: pantsColor,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(8),
                      bottomRight: Radius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 38,
                  height: 55,
                  decoration: BoxDecoration(
                    color: pantsColor,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(4),
                      bottomRight: Radius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
            // Watch accessory
            if (_selectedAccessory == 3)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 22,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _accessories[3].color,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: _accessories[3].color,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: GoogleFonts.alegreyaSans(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildSkinToneSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Skin Tone', Icons.palette_outlined, _brandOrange),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(_skinTones.length, (index) {
              final isSelected = _selectedSkinTone == index;
              return GestureDetector(
                onTap: () => setState(() => _selectedSkinTone = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: isSelected ? 44 : 38,
                  height: isSelected ? 44 : 38,
                  decoration: BoxDecoration(
                    color: _skinTones[index],
                    shape: BoxShape.circle,
                    border: isSelected
                        ? Border.all(color: AppColors.primary, width: 3)
                        : Border.all(
                            color: AppColors.border.withValues(alpha: 0.5),
                            width: 1),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            )
                          ]
                        : [],
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, color: Colors.white, size: 18)
                      : null,
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildHairStyleSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
            'Hair Style', Icons.content_cut, AppColors.primary),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.3,
            ),
            itemCount: _hairStyles.length,
            itemBuilder: (context, index) {
              final hair = _hairStyles[index];
              final isSelected = _selectedHairStyle == index;
              return GestureDetector(
                onTap: () => setState(() => _selectedHairStyle = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withValues(alpha: 0.1)
                        : AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                    border: isSelected
                        ? Border.all(color: AppColors.primary, width: 2)
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(hair.icon,
                          color: isSelected
                              ? AppColors.primary
                              : hair.color,
                          size: 28),
                      const SizedBox(height: 4),
                      Text(
                        hair.label,
                        style: GoogleFonts.alegreyaSans(
                          fontSize: 11,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildOutfitSection(
    String title,
    List<_OutfitOption> options,
    int selectedIndex,
    ValueChanged<int> onSelect,
  ) {
    final iconData =
        title == 'Shirt' ? Icons.checkroom : Icons.straighten;
    final sectionColor =
        title == 'Shirt' ? AppColors.accent : AppColors.donate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(title, iconData, sectionColor),
        const SizedBox(height: 12),
        SizedBox(
          height: 80,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: options.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final option = options[index];
              final isSelected = selectedIndex == index;
              return GestureDetector(
                onTap: () => onSelect(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 80,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? option.color.withValues(alpha: 0.15)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: isSelected
                        ? Border.all(color: option.color, width: 2)
                        : Border.all(color: AppColors.border, width: 1),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: option.color.withValues(alpha: 0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            )
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            )
                          ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: option.color,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: option.color.withValues(alpha: 0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        option.label,
                        style: GoogleFonts.alegreyaSans(
                          fontSize: 11,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected
                              ? option.color
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAccessorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
            'Accessories', Icons.auto_awesome, AppColors.recycle),
        const SizedBox(height: 12),
        SizedBox(
          height: 80,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _accessories.length + 1,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                final isNone = _selectedAccessory == -1;
                return GestureDetector(
                  onTap: () => setState(() => _selectedAccessory = -1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 80,
                    decoration: BoxDecoration(
                      color: isNone
                          ? AppColors.textTertiary.withValues(alpha: 0.15)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: isNone
                          ? Border.all(color: AppColors.textTertiary, width: 2)
                          : Border.all(color: AppColors.border, width: 1),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.block,
                            color: AppColors.textTertiary, size: 26),
                        const SizedBox(height: 4),
                        Text(
                          'None',
                          style: GoogleFonts.alegreyaSans(
                            fontSize: 11,
                            fontWeight:
                                isNone ? FontWeight.w600 : FontWeight.w400,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final accIndex = index - 1;
              final acc = _accessories[accIndex];
              final isSelected = _selectedAccessory == accIndex;

              return GestureDetector(
                onTap: () => setState(() => _selectedAccessory = accIndex),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 80,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? acc.color.withValues(alpha: 0.15)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: isSelected
                        ? Border.all(color: acc.color, width: 2)
                        : Border.all(color: AppColors.border, width: 1),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: acc.color.withValues(alpha: 0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            )
                          ]
                        : [],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: acc.color,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: acc.color.withValues(alpha: 0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        acc.label,
                        style: GoogleFonts.alegreyaSans(
                          fontSize: 11,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected
                              ? acc.color
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Avatar saved! Looking great! 🎉',
                style: GoogleFonts.alegreyaSans(fontWeight: FontWeight.w500),
              ),
              backgroundColor: _brandOrange,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: _brandOrange,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          shadowColor: _brandOrange.withValues(alpha: 0.4),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.save_outlined, size: 22),
            const SizedBox(width: 10),
            Text(
              'Save Avatar',
              style: GoogleFonts.alegreyaSans(
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HairOption {
  final String label;
  final IconData icon;
  final Color color;

  const _HairOption({
    required this.label,
    required this.icon,
    required this.color,
  });
}

class _OutfitOption {
  final String label;
  final Color color;

  const _OutfitOption({
    required this.label,
    required this.color,
  });
}
