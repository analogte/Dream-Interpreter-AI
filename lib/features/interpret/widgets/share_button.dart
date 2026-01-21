import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/models/dream_model.dart';
import '../../../providers/dream_provider.dart';

class ShareButton extends ConsumerWidget {
  final String dreamText;
  final String interpretation;
  final List<String> numbers;

  const ShareButton({
    super.key,
    required this.dreamText,
    required this.interpretation,
    required this.numbers,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return OutlinedButton.icon(
      onPressed: () => _share(context, ref),
      icon: const Icon(Icons.share),
      label: const Text(AppStrings.share),
    );
  }

  Future<void> _share(BuildContext context, WidgetRef ref) async {
    final shareService = ref.read(shareServiceProvider);

    final dream = DreamModel(
      dreamText: dreamText,
      interpretation: interpretation,
      luckyNumbers: numbers,
      createdAt: DateTime.now(),
    );

    try {
      await shareService.shareDream(dream);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ไม่สามารถแชร์ได้: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}
