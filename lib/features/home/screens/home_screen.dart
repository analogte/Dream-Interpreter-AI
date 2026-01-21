import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../providers/dream_provider.dart';
import '../../../providers/premium_provider.dart';
import '../../../router/app_router.dart';
import '../widgets/dream_input_card.dart';
import '../widgets/daily_number_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _dreamController = TextEditingController();

  @override
  void dispose() {
    _dreamController.dispose();
    super.dispose();
  }

  void _interpretDream() {
    final dreamText = _dreamController.text.trim();

    if (dreamText.isEmpty) {
      _showError(AppStrings.emptyDream);
      return;
    }

    if (dreamText.length < 10) {
      _showError(AppStrings.dreamTooShort);
      return;
    }

    // Check if user can interpret
    final canInterpret = ref.read(canInterpretProvider);
    if (!canInterpret) {
      _showPremiumDialog();
      return;
    }

    // Navigate to interpret screen
    context.push(AppRoutes.interpret, extra: dreamText);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }

  void _showPremiumDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ครบจำนวนการทำนายฟรีแล้ว'),
        content: const Text(
          'คุณใช้การทำนายฟรีครบ 3 ครั้งในวันนี้แล้ว\n'
          'อัพเกรดเป็น Premium เพื่อทำนายไม่จำกัด',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ปิด'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.push(AppRoutes.settings);
            },
            child: const Text('ดู Premium'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final freeCount = ref.watch(freeInterpretationsLeftProvider);
    final isPremium = ref.watch(isPremiumProvider);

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
                      Icons.nightlight,
                      color: AppColors.secondary,
                      size: 28,
                    ),
                    AppSizes.hSpaceS,
                    Text(
                      AppStrings.appName,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: AppColors.textPrimary,
                          ),
                    ),
                  ],
                ),
                actions: [
                  if (!isPremium)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSizes.paddingM),
                      child: Chip(
                        avatar: const Icon(Icons.star, size: 16),
                        label: Text('เหลือ $freeCount ครั้ง'),
                        backgroundColor: AppColors.surface,
                      ),
                    ),
                ],
              ),

              // Content
              SliverPadding(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Header
                    Center(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.bedtime,
                            size: 64,
                            color: AppColors.moonYellow,
                          ),
                          AppSizes.vSpaceM,
                          Text(
                            AppStrings.appTagline,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),

                    AppSizes.vSpaceXL,

                    // Dream Input Card
                    DreamInputCard(
                      controller: _dreamController,
                      onInterpret: _interpretDream,
                    ),

                    AppSizes.vSpaceXL,

                    // Daily Number Preview Card
                    const DailyNumberCard(),

                    AppSizes.vSpaceXL,

                    // Recent Dreams Preview
                    _buildRecentDreamsSection(),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentDreamsSection() {
    final dreamsAsync = ref.watch(dreamsNotifierProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'ความฝันล่าสุด',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimary,
                  ),
            ),
            TextButton(
              onPressed: () => context.go(AppRoutes.history),
              child: const Text('ดูทั้งหมด'),
            ),
          ],
        ),
        AppSizes.vSpaceS,
        dreamsAsync.when(
          data: (dreams) {
            if (dreams.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(AppSizes.paddingL),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: const Center(
                  child: Text(
                    'ยังไม่มีประวัติความฝัน\nลองทำนายฝันดูสักครั้ง!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ),
              );
            }

            // Show only last 3 dreams
            final recentDreams = dreams.take(3).toList();

            return Column(
              children: recentDreams.map((dream) {
                return Container(
                  margin: const EdgeInsets.only(bottom: AppSizes.paddingS),
                  padding: const EdgeInsets.all(AppSizes.paddingM),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.radiusM),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dream.dreamText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppColors.textPrimary),
                            ),
                            AppSizes.vSpaceXS,
                            Text(
                              dream.formattedDate,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: AppSizes.fontS,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (dream.luckyNumbers.isNotEmpty) ...[
                        AppSizes.hSpaceM,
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
                            dream.luckyNumbers.first,
                            style: const TextStyle(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (e, st) => Center(
            child: Text('Error: $e'),
          ),
        ),
      ],
    );
  }
}
