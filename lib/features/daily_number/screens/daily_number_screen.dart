import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/models/lucky_number_model.dart';
import '../../../providers/ai_provider.dart';
import '../../../providers/dream_provider.dart';
import '../widgets/zodiac_selector.dart';

class DailyNumberScreen extends ConsumerStatefulWidget {
  const DailyNumberScreen({super.key});

  @override
  ConsumerState<DailyNumberScreen> createState() => _DailyNumberScreenState();
}

class _DailyNumberScreenState extends ConsumerState<DailyNumberScreen> {
  @override
  void initState() {
    super.initState();
    // Load default zodiac (first one)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(dailyNumbersNotifierProvider);
      if (state.selectedZodiac == null) {
        ref
            .read(dailyNumbersNotifierProvider.notifier)
            .loadDailyNumbers(ZodiacSign.aries.thaiName);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dailyNumbersNotifierProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                floating: true,
                backgroundColor: Colors.transparent,
                title: Row(
                  children: [
                    const Icon(
                      Icons.casino,
                      color: AppColors.secondary,
                      size: 28,
                    ),
                    AppSizes.hSpaceM,
                    Text(
                      AppStrings.todayLuckyNumber,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),

              // Content
              SliverPadding(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Zodiac Selector
                    ZodiacSelector(
                      selectedZodiac: state.selectedZodiac,
                      onSelect: (zodiac) {
                        ref
                            .read(dailyNumbersNotifierProvider.notifier)
                            .loadDailyNumbers(zodiac);
                      },
                    ),

                    AppSizes.vSpaceXL,

                    // Results
                    if (state.isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(AppSizes.paddingXL),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (state.error != null)
                      _buildErrorState(state.error!)
                    else if (state.dailyNumber != null)
                      _buildResultsState(state.dailyNumber!),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: AppColors.error,
          ),
          AppSizes.vSpaceL,
          Text(
            'เกิดข้อผิดพลาด',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          AppSizes.vSpaceS,
          Text(error),
        ],
      ),
    );
  }

  Widget _buildResultsState(DailyNumberModel dailyNumber) {
    final today = DateTime.now();

    return Column(
      children: [
        // Date Display
        Container(
          padding: const EdgeInsets.all(AppSizes.paddingM),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.calendar_today,
                color: AppColors.secondary,
                size: AppSizes.iconM,
              ),
              AppSizes.hSpaceM,
              Text(
                'วันที่ ${today.day}/${today.month}/${today.year}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),

        AppSizes.vSpaceXL,

        // Lucky Numbers Display
        Container(
          padding: const EdgeInsets.all(AppSizes.paddingL),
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
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.stars,
                    color: AppColors.secondary,
                    size: AppSizes.iconL,
                  ),
                  AppSizes.hSpaceM,
                  Text(
                    dailyNumber.zodiacSign,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),

              AppSizes.vSpaceXL,

              // Numbers
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: dailyNumber.luckyNumbers.map((number) {
                  final isLarge = number.length == 3;
                  return _buildNumberCard(number, isLarge: isLarge);
                }).toList(),
              ),

              AppSizes.vSpaceXL,

              // Lucky Color and Direction
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  if (dailyNumber.luckyColor != null)
                    _buildInfoChip(
                      Icons.palette,
                      AppStrings.luckyColor,
                      dailyNumber.luckyColor!,
                    ),
                  if (dailyNumber.luckyDirection != null)
                    _buildInfoChip(
                      Icons.explore,
                      AppStrings.luckyDirection,
                      dailyNumber.luckyDirection!,
                    ),
                ],
              ),
            ],
          ),
        ),

        AppSizes.vSpaceXL,

        // Advice
        if (dailyNumber.advice != null)
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingL),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusL),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.lightbulb_outline,
                  color: AppColors.moonYellow,
                ),
                AppSizes.hSpaceM,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'คำแนะนำประจำวัน',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: AppColors.secondary,
                            ),
                      ),
                      AppSizes.vSpaceS,
                      Text(
                        dailyNumber.advice!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

        AppSizes.vSpaceXL,

        // Share Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _share(dailyNumber),
            icon: const Icon(Icons.share),
            label: const Text('แชร์เลขเด็ด'),
          ),
        ),

        AppSizes.vSpaceXL,
      ],
    );
  }

  Widget _buildNumberCard(String number, {bool isLarge = false}) {
    final size = isLarge ? AppSizes.luckyNumberSize + 20 : AppSizes.luckyNumberSize;

    return Column(
      children: [
        Container(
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
        ),
        AppSizes.vSpaceS,
        Text(
          isLarge ? '3 ตัว' : '2 ตัว',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textMuted,
              ),
        ),
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingM,
        vertical: AppSizes.paddingS,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: AppSizes.iconS),
          AppSizes.vSpaceXS,
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.textMuted,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.textPrimary,
                ),
          ),
        ],
      ),
    );
  }

  void _share(DailyNumberModel dailyNumber) {
    final shareService = ref.read(shareServiceProvider);
    shareService.shareDailyNumbers(
      zodiacSign: dailyNumber.zodiacSign,
      numbers: dailyNumber.luckyNumbers,
      luckyColor: dailyNumber.luckyColor,
      advice: dailyNumber.advice,
    );
  }
}
