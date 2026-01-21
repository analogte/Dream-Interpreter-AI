import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/dream_model.dart';
import '../../../providers/dream_provider.dart';

class DreamHistoryCard extends ConsumerWidget {
  final DreamModel dream;
  final VoidCallback onDelete;
  final VoidCallback onToggleFavorite;

  const DreamHistoryCard({
    super.key,
    required this.dream,
    required this.onDelete,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        border: Border.all(
          color: dream.isFavorite
              ? AppColors.secondary.withOpacity(0.5)
              : AppColors.cardBorder,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSizes.radiusL),
          onTap: () => _showDetails(context),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  children: [
                    // Date
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.paddingS,
                        vertical: AppSizes.paddingXS,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSizes.radiusS),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            size: AppSizes.iconS,
                            color: AppColors.textMuted,
                          ),
                          AppSizes.hSpaceXS,
                          Text(
                            dream.formattedDate,
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: AppColors.textMuted,
                                ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    // Mood Tag
                    if (dream.mood != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.paddingS,
                          vertical: AppSizes.paddingXS,
                        ),
                        decoration: BoxDecoration(
                          color: _getMoodColor(dream.mood!).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(AppSizes.radiusS),
                        ),
                        child: Text(
                          dream.mood!,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: _getMoodColor(dream.mood!),
                              ),
                        ),
                      ),

                    AppSizes.hSpaceS,

                    // Favorite Button
                    IconButton(
                      onPressed: onToggleFavorite,
                      icon: Icon(
                        dream.isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: dream.isFavorite ? AppColors.error : AppColors.textMuted,
                      ),
                      iconSize: AppSizes.iconM,
                    ),

                    // Delete Button
                    IconButton(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline),
                      color: AppColors.textMuted,
                      iconSize: AppSizes.iconM,
                    ),
                  ],
                ),

                AppSizes.vSpaceM,

                // Dream Text
                Text(
                  dream.dreamText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textPrimary,
                      ),
                ),

                if (dream.interpretation != null) ...[
                  AppSizes.vSpaceS,
                  Text(
                    dream.interpretation!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ],

                AppSizes.vSpaceM,

                // Lucky Numbers
                if (dream.luckyNumbers.isNotEmpty)
                  Row(
                    children: [
                      const Icon(
                        Icons.casino,
                        size: AppSizes.iconS,
                        color: AppColors.secondary,
                      ),
                      AppSizes.hSpaceS,
                      ...dream.luckyNumbers.take(3).map((number) {
                        return Container(
                          margin: const EdgeInsets.only(right: AppSizes.paddingS),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.paddingS,
                            vertical: AppSizes.paddingXS,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(AppSizes.radiusS),
                            border: Border.all(
                              color: AppColors.secondary.withOpacity(0.5),
                            ),
                          ),
                          child: Text(
                            number,
                            style: const TextStyle(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.bold,
                              fontSize: AppSizes.fontS,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
              ],
            ),
          ),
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

  void _showDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _DreamDetailsSheet(dream: dream),
    );
  }
}

class _DreamDetailsSheet extends ConsumerWidget {
  final DreamModel dream;

  const _DreamDetailsSheet({required this.dream});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusXL),
        ),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(AppSizes.paddingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.textMuted,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                AppSizes.vSpaceL,

                // Date
                Text(
                  'วันที่ ${dream.formattedDate}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.textMuted,
                      ),
                ),

                AppSizes.vSpaceM,

                // Dream Text
                Text(
                  'ความฝัน',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.secondary,
                      ),
                ),
                AppSizes.vSpaceS,
                Text(
                  dream.dreamText,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),

                if (dream.interpretation != null) ...[
                  AppSizes.vSpaceL,
                  Text(
                    'คำทำนาย',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.secondary,
                        ),
                  ),
                  AppSizes.vSpaceS,
                  Text(
                    dream.interpretation!,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],

                if (dream.luckyNumbers.isNotEmpty) ...[
                  AppSizes.vSpaceL,
                  Text(
                    'เลขเด็ด',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.secondary,
                        ),
                  ),
                  AppSizes.vSpaceM,
                  Wrap(
                    spacing: AppSizes.paddingM,
                    runSpacing: AppSizes.paddingM,
                    children: dream.luckyNumbers.map((number) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.paddingM,
                          vertical: AppSizes.paddingS,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(AppSizes.radiusM),
                          border: Border.all(
                            color: AppColors.secondary,
                          ),
                        ),
                        child: Text(
                          number,
                          style: const TextStyle(
                            color: AppColors.secondary,
                            fontWeight: FontWeight.bold,
                            fontSize: AppSizes.fontXL,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],

                if (dream.luckyNumbersMeaning != null &&
                    dream.luckyNumbersMeaning!.isNotEmpty) ...[
                  AppSizes.vSpaceL,
                  Text(
                    'ความหมายของเลข',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.secondary,
                        ),
                  ),
                  AppSizes.vSpaceS,
                  ...dream.luckyNumbersMeaning!.entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSizes.paddingXS,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${entry.key}: ',
                            style: const TextStyle(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              entry.value,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],

                AppSizes.vSpaceXL,

                // Share Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final shareService = ref.read(shareServiceProvider);
                      shareService.shareDream(dream);
                    },
                    icon: const Icon(Icons.share),
                    label: const Text('แชร์'),
                  ),
                ),

                AppSizes.vSpaceL,
              ],
            ),
          );
        },
      ),
    );
  }
}
