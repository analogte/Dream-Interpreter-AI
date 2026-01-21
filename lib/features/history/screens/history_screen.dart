import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../providers/dream_provider.dart';
import '../widgets/dream_history_card.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dreamsAsync = ref.watch(dreamsNotifierProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              Padding(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                child: Row(
                  children: [
                    const Icon(
                      Icons.history,
                      color: AppColors.secondary,
                      size: 28,
                    ),
                    AppSizes.hSpaceM,
                    Text(
                      AppStrings.dreamHistory,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: dreamsAsync.when(
                  data: (dreams) {
                    if (dreams.isEmpty) {
                      return _buildEmptyState(context);
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        await ref.read(dreamsNotifierProvider.notifier).loadDreams();
                      },
                      child: ListView.builder(
                        padding: const EdgeInsets.all(AppSizes.paddingM),
                        itemCount: dreams.length,
                        itemBuilder: (context, index) {
                          final dream = dreams[index];
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSizes.paddingM,
                            ),
                            child: DreamHistoryCard(
                              dream: dream,
                              onDelete: () => _confirmDelete(context, ref, dream.id!),
                              onToggleFavorite: () {
                                ref
                                    .read(dreamsNotifierProvider.notifier)
                                    .toggleFavorite(dream.id!, !dream.isFavorite);
                              },
                            ),
                          );
                        },
                      ),
                    );
                  },
                  loading: () => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  error: (e, st) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 64,
                          color: AppColors.error,
                        ),
                        AppSizes.vSpaceL,
                        Text('เกิดข้อผิดพลาด: $e'),
                        AppSizes.vSpaceM,
                        ElevatedButton(
                          onPressed: () {
                            ref.read(dreamsNotifierProvider.notifier).loadDreams();
                          },
                          child: const Text('ลองอีกครั้ง'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.cloud_off,
              size: 80,
              color: AppColors.textMuted,
            ),
            AppSizes.vSpaceL,
            Text(
              AppStrings.noDreams,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            AppSizes.vSpaceM,
            Text(
              'เริ่มทำนายฝันเพื่อบันทึกประวัติ',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String dreamId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.deleteDream),
        content: const Text(AppStrings.confirmDelete),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ยกเลิก'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(dreamsNotifierProvider.notifier).deleteDream(dreamId);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('ลบ'),
          ),
        ],
      ),
    );
  }
}
