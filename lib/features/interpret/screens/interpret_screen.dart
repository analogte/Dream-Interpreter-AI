import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../providers/dream_provider.dart';
import '../../../providers/premium_provider.dart';
import '../widgets/interpretation_result.dart';
import '../widgets/lucky_numbers_display.dart';
import '../widgets/share_button.dart';

class InterpretScreen extends ConsumerStatefulWidget {
  final String dreamText;

  const InterpretScreen({
    super.key,
    required this.dreamText,
  });

  @override
  ConsumerState<InterpretScreen> createState() => _InterpretScreenState();
}

class _InterpretScreenState extends ConsumerState<InterpretScreen> {
  bool _isSaved = false;

  @override
  void initState() {
    super.initState();
    // Start interpretation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startInterpretation();
    });
  }

  Future<void> _startInterpretation() async {
    // Use free interpretation
    try {
      await ref.read(premiumNotifierProvider.notifier).useInterpretation();
    } catch (e) {
      // Show error if no free interpretations left
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppColors.error,
          ),
        );
        Navigator.pop(context);
        return;
      }
    }

    // Interpret dream
    await ref.read(interpretationNotifierProvider.notifier).interpretDream(
          widget.dreamText,
        );
  }

  Future<void> _saveDream() async {
    await ref.read(interpretationNotifierProvider.notifier).saveDream(
          widget.dreamText,
        );
    setState(() {
      _isSaved = true;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('บันทึกความฝันเรียบร้อย'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  @override
  void dispose() {
    // Reset interpretation state when leaving
    ref.read(interpretationNotifierProvider.notifier).reset();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final interpretationState = ref.watch(interpretationNotifierProvider);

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
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                    Expanded(
                      child: Text(
                        'ผลการทำนาย',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(width: 48), // Balance the close button
                  ],
                ),
              ),

              // Content
              Expanded(
                child: interpretationState.isLoading
                    ? _buildLoadingState()
                    : interpretationState.error != null
                        ? _buildErrorState(interpretationState.error!)
                        : _buildResultState(interpretationState),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.bedtime,
            size: 80,
            color: AppColors.moonYellow,
          )
              .animate(onPlay: (c) => c.repeat())
              .shimmer(duration: 1500.ms, color: AppColors.secondary)
              .animate(onPlay: (c) => c.repeat())
              .scale(
                begin: const Offset(1, 1),
                end: const Offset(1.1, 1.1),
                duration: 1000.ms,
              )
              .then()
              .scale(
                begin: const Offset(1.1, 1.1),
                end: const Offset(1, 1),
                duration: 1000.ms,
              ),
          AppSizes.vSpaceXL,
          Text(
            AppStrings.interpreting,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.textPrimary,
                ),
          ).animate().fadeIn(duration: 500.ms),
          AppSizes.vSpaceM,
          Text(
            'กำลังวิเคราะห์ความฝันของคุณ...',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ).animate(delay: 300.ms).fadeIn(duration: 500.ms),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.error,
            ),
            AppSizes.vSpaceL,
            Text(
              AppStrings.errorOccurred,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            AppSizes.vSpaceS,
            Text(
              error,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            AppSizes.vSpaceXL,
            ElevatedButton.icon(
              onPressed: _startInterpretation,
              icon: const Icon(Icons.refresh),
              label: const Text(AppStrings.tryAgain),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultState(InterpretationState state) {
    if (state.response == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Dream Text Preview
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.cloud, color: AppColors.textMuted),
                AppSizes.hSpaceM,
                Expanded(
                  child: Text(
                    widget.dreamText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.2),

          AppSizes.vSpaceXL,

          // Lucky Numbers
          LuckyNumbersDisplay(
            twoDigitNumbers: state.response!.twoDigitNumbers,
            threeDigitNumbers: state.response!.threeDigitNumbers,
            numbersMeaning: state.response!.numbersMeaning,
          ).animate(delay: 200.ms).fadeIn(duration: 500.ms).slideY(begin: 0.2),

          AppSizes.vSpaceXL,

          // Interpretation Result
          InterpretationResult(
            interpretation: state.response!.interpretation,
            mood: state.response!.mood,
            category: state.response!.category,
            advice: state.response!.advice,
          ).animate(delay: 400.ms).fadeIn(duration: 500.ms).slideY(begin: 0.2),

          AppSizes.vSpaceXL,

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ShareButton(
                  dreamText: widget.dreamText,
                  interpretation: state.response!.interpretation,
                  numbers: state.response!.allNumbers,
                ),
              ),
              AppSizes.hSpaceM,
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isSaved ? null : _saveDream,
                  icon: Icon(_isSaved ? Icons.check : Icons.bookmark_add),
                  label: Text(_isSaved ? AppStrings.saved : AppStrings.save),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _isSaved ? AppColors.success : AppColors.primary,
                  ),
                ),
              ),
            ],
          ).animate(delay: 600.ms).fadeIn(duration: 500.ms),

          AppSizes.vSpaceXL,
        ],
      ),
    );
  }
}
