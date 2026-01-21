import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';

class InterpretationResult extends StatelessWidget {
  final String interpretation;
  final String mood;
  final String category;
  final String advice;

  const InterpretationResult({
    super.key,
    required this.interpretation,
    required this.mood,
    required this.category,
    required this.advice,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                const Icon(
                  Icons.auto_awesome,
                  color: AppColors.secondary,
                  size: AppSizes.iconM,
                ),
                AppSizes.hSpaceS,
                Text(
                  AppStrings.interpretation,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.secondary,
                      ),
                ),
              ],
            ),

            AppSizes.vSpaceM,

            // Interpretation Text
            Text(
              interpretation,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textPrimary,
                    height: 1.6,
                  ),
            ),

            AppSizes.vSpaceL,

            // Mood and Category Tags
            Wrap(
              spacing: AppSizes.paddingS,
              runSpacing: AppSizes.paddingS,
              children: [
                _buildTag(context, 'อารมณ์: $mood', _getMoodColor(mood)),
                _buildTag(context, 'หมวดหมู่: $category', AppColors.dreamBlue),
              ],
            ),

            if (advice.isNotEmpty) ...[
              AppSizes.vSpaceL,
              const Divider(color: AppColors.cardBorder),
              AppSizes.vSpaceM,

              // Advice
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.lightbulb_outline,
                    color: AppColors.moonYellow,
                    size: AppSizes.iconS,
                  ),
                  AppSizes.hSpaceS,
                  Expanded(
                    child: Text(
                      advice,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                            fontStyle: FontStyle.italic,
                          ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTag(BuildContext context, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingM,
        vertical: AppSizes.paddingXS,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(AppSizes.radiusCircle),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
            ),
      ),
    );
  }

  Color _getMoodColor(String mood) {
    switch (mood) {
      case 'ดี':
        return AppColors.success;
      case 'ไม่ดี':
        return AppColors.error;
      default:
        return AppColors.warning;
    }
  }
}
