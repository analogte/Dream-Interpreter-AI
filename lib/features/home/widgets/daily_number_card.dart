import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/number_generator.dart';
import '../../../router/app_router.dart';

class DailyNumberCard extends ConsumerWidget {
  const DailyNumberCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Generate today's lucky numbers
    final today = DateTime.now();
    final dailyNumbers = NumberGenerator.generateDailyNumbers(today);

    return GestureDetector(
      onTap: () => context.go(AppRoutes.dailyNumber),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary.withOpacity(0.8),
              AppColors.mysticPurple.withOpacity(0.6),
            ],
          ),
          borderRadius: BorderRadius.circular(AppSizes.radiusL),
          border: Border.all(
            color: AppColors.secondary.withOpacity(0.3),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Row(
                children: [
                  const Icon(
                    Icons.casino,
                    color: AppColors.secondary,
                    size: AppSizes.iconL,
                  ),
                  AppSizes.hSpaceM,
                  Text(
                    AppStrings.todayLuckyNumber,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.textPrimary,
                        ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.arrow_forward_ios,
                    color: AppColors.textSecondary,
                    size: AppSizes.iconS,
                  ),
                ],
              ),

              AppSizes.vSpaceL,

              // Numbers Display
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Two digit numbers
                  _buildNumberBadge(
                    context,
                    dailyNumbers[0],
                    '2 ตัว',
                  ),
                  _buildNumberBadge(
                    context,
                    dailyNumbers[1],
                    '2 ตัว',
                  ),
                  // Three digit number
                  _buildNumberBadge(
                    context,
                    dailyNumbers[2],
                    '3 ตัว',
                    isLarge: true,
                  ),
                ],
              ),

              AppSizes.vSpaceM,

              // Date
              Center(
                child: Text(
                  'วันที่ ${today.day}/${today.month}/${today.year}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumberBadge(
    BuildContext context,
    String number,
    String label, {
    bool isLarge = false,
  }) {
    return Column(
      children: [
        Container(
          width: isLarge ? AppSizes.luckyNumberSize + 16 : AppSizes.luckyNumberSizeSmall,
          height: isLarge ? AppSizes.luckyNumberSize : AppSizes.luckyNumberSizeSmall,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            border: Border.all(
              color: AppColors.secondary.withOpacity(0.5),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.secondary.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Text(
              number,
              style: TextStyle(
                color: AppColors.secondary,
                fontSize: isLarge ? AppSizes.fontXXL : AppSizes.fontXL,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        AppSizes.vSpaceXS,
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textMuted,
              ),
        ),
      ],
    );
  }
}
