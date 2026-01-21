import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/models/lucky_number_model.dart';

class ZodiacSelector extends StatelessWidget {
  final String? selectedZodiac;
  final Function(String) onSelect;

  const ZodiacSelector({
    super.key,
    this.selectedZodiac,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.selectZodiac,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.textPrimary,
              ),
        ),
        AppSizes.vSpaceM,
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: AppSizes.paddingS,
            mainAxisSpacing: AppSizes.paddingS,
            childAspectRatio: 1.5,
          ),
          itemCount: ZodiacSign.values.length,
          itemBuilder: (context, index) {
            final zodiac = ZodiacSign.values[index];
            final isSelected = selectedZodiac == zodiac.thaiName;

            return _ZodiacCard(
              zodiac: zodiac,
              isSelected: isSelected,
              onTap: () => onSelect(zodiac.thaiName),
            );
          },
        ),
      ],
    );
  }
}

class _ZodiacCard extends StatelessWidget {
  final ZodiacSign zodiac;
  final bool isSelected;
  final VoidCallback onTap;

  const _ZodiacCard({
    required this.zodiac,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.secondary.withOpacity(0.2) : AppColors.surface,
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            border: Border.all(
              color: isSelected ? AppColors.secondary : AppColors.cardBorder,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _getZodiacIcon(zodiac),
                color: isSelected ? AppColors.secondary : AppColors.textSecondary,
                size: AppSizes.iconM,
              ),
              AppSizes.vSpaceXS,
              Text(
                zodiac.thaiName,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: isSelected ? AppColors.secondary : AppColors.textPrimary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getZodiacIcon(ZodiacSign zodiac) {
    // Using generic star icons since Flutter doesn't have zodiac-specific icons
    switch (zodiac) {
      case ZodiacSign.aries:
        return Icons.local_fire_department; // Fire sign
      case ZodiacSign.taurus:
        return Icons.terrain; // Earth sign
      case ZodiacSign.gemini:
        return Icons.air; // Air sign
      case ZodiacSign.cancer:
        return Icons.water_drop; // Water sign
      case ZodiacSign.leo:
        return Icons.wb_sunny; // Fire sign
      case ZodiacSign.virgo:
        return Icons.eco; // Earth sign
      case ZodiacSign.libra:
        return Icons.balance; // Air sign
      case ZodiacSign.scorpio:
        return Icons.waves; // Water sign
      case ZodiacSign.sagittarius:
        return Icons.flight; // Fire sign
      case ZodiacSign.capricorn:
        return Icons.landscape; // Earth sign
      case ZodiacSign.aquarius:
        return Icons.cloud; // Air sign
      case ZodiacSign.pisces:
        return Icons.pool; // Water sign
    }
  }
}
