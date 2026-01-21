import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';

class LuckyNumbersDisplay extends StatelessWidget {
  final List<String> twoDigitNumbers;
  final List<String> threeDigitNumbers;
  final Map<String, String> numbersMeaning;

  const LuckyNumbersDisplay({
    super.key,
    required this.twoDigitNumbers,
    required this.threeDigitNumbers,
    required this.numbersMeaning,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.mysticPurple,
          ],
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        border: Border.all(
          color: AppColors.secondary.withOpacity(0.5),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.casino,
                  color: AppColors.secondary,
                  size: AppSizes.iconL,
                ),
                AppSizes.hSpaceM,
                Text(
                  AppStrings.luckyNumbers,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),

            AppSizes.vSpaceL,

            // Two Digit Numbers
            if (twoDigitNumbers.isNotEmpty) ...[
              Text(
                AppStrings.twoDigit,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              AppSizes.vSpaceM,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: twoDigitNumbers.map((number) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingS,
                    ),
                    child: _buildNumberCard(context, number),
                  );
                }).toList(),
              ),
            ],

            AppSizes.vSpaceL,

            // Three Digit Numbers
            if (threeDigitNumbers.isNotEmpty) ...[
              Text(
                AppStrings.threeDigit,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              AppSizes.vSpaceM,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: threeDigitNumbers.map((number) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingS,
                    ),
                    child: _buildNumberCard(context, number, isLarge: true),
                  );
                }).toList(),
              ),
            ],

            // Numbers Meaning
            if (numbersMeaning.isNotEmpty) ...[
              AppSizes.vSpaceL,
              const Divider(color: AppColors.textMuted),
              AppSizes.vSpaceM,
              ...numbersMeaning.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSizes.paddingXS,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.paddingS,
                          vertical: AppSizes.paddingXS,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(AppSizes.radiusS),
                        ),
                        child: Text(
                          entry.key,
                          style: const TextStyle(
                            color: AppColors.secondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      AppSizes.hSpaceM,
                      Expanded(
                        child: Text(
                          entry.value,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNumberCard(
    BuildContext context,
    String number, {
    bool isLarge = false,
  }) {
    final size = isLarge ? AppSizes.luckyNumberSize + 20 : AppSizes.luckyNumberSize;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(
          color: AppColors.secondary,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: Text(
          number,
          style: TextStyle(
            color: AppColors.secondary,
            fontSize: isLarge ? AppSizes.fontDisplay : AppSizes.fontXXL,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
