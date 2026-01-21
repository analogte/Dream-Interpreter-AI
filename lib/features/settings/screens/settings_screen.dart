import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../providers/premium_provider.dart';
import '../../../providers/auth_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final premiumState = ref.watch(premiumNotifierProvider);
    final authState = ref.watch(authNotifierProvider);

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
                      Icons.settings,
                      color: AppColors.secondary,
                      size: 28,
                    ),
                    AppSizes.hSpaceM,
                    Text(
                      AppStrings.settings,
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
                    // Premium Card
                    _buildPremiumCard(context, premiumState),

                    AppSizes.vSpaceXL,

                    // Account Section
                    _buildSectionTitle(context, 'บัญชี'),
                    AppSizes.vSpaceM,
                    _buildAccountCard(context, ref, authState),

                    AppSizes.vSpaceXL,

                    // App Section
                    _buildSectionTitle(context, 'แอปพลิเคชัน'),
                    AppSizes.vSpaceM,
                    _buildAppSettings(context),

                    AppSizes.vSpaceXL,

                    // About Section
                    _buildSectionTitle(context, 'เกี่ยวกับ'),
                    AppSizes.vSpaceM,
                    _buildAboutSettings(context),

                    AppSizes.vSpaceXL,

                    // Version
                    Center(
                      child: Text(
                        'เวอร์ชัน 1.0.0',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.textMuted,
                            ),
                      ),
                    ),

                    AppSizes.vSpaceXL,
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
    );
  }

  Widget _buildPremiumCard(BuildContext context, PremiumState state) {
    return Container(
      decoration: BoxDecoration(
        gradient: state.isPremiumActive
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.secondary.withOpacity(0.3),
                  AppColors.secondary.withOpacity(0.1),
                ],
              )
            : AppColors.cardGradient,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        border: Border.all(
          color: state.isPremiumActive
              ? AppColors.secondary
              : AppColors.cardBorder,
          width: state.isPremiumActive ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  state.isPremiumActive ? Icons.workspace_premium : Icons.star,
                  color: AppColors.secondary,
                  size: AppSizes.iconXL,
                ),
                AppSizes.hSpaceM,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.isPremiumActive ? 'Premium' : AppStrings.goPremium,
                        style:
                            Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: AppColors.secondary,
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      if (state.isPremiumActive &&
                          state.premiumUntil != null) ...[
                        AppSizes.vSpaceXS,
                        Text(
                          'หมดอายุ ${state.premiumUntil!.day}/${state.premiumUntil!.month}/${state.premiumUntil!.year}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),

            if (!state.isPremiumActive) ...[
              AppSizes.vSpaceL,
              const Divider(color: AppColors.cardBorder),
              AppSizes.vSpaceM,

              // Benefits
              _buildBenefitRow(Icons.block, AppStrings.noAds),
              _buildBenefitRow(
                  Icons.auto_awesome, AppStrings.detailedInterpretation),
              _buildBenefitRow(Icons.casino, AppStrings.specialNumbers),
              _buildBenefitRow(Icons.download, AppStrings.exportHistory),

              AppSizes.vSpaceL,

              // Free count
              Container(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.radiusM),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: AppColors.textMuted,
                      size: AppSizes.iconS,
                    ),
                    AppSizes.hSpaceS,
                    Text(
                      'ทำนายฟรีวันนี้เหลือ ${state.freeInterpretationsLeft} ครั้ง',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textMuted,
                          ),
                    ),
                  ],
                ),
              ),

              AppSizes.vSpaceL,

              // Subscribe Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // TODO: Implement in-app purchase
                    _showComingSoonDialog(context);
                  },
                  child: const Text('สมัคร Premium'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBenefitRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingXS),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.secondary,
            size: AppSizes.iconS,
          ),
          AppSizes.hSpaceM,
          Text(
            text,
            style: const TextStyle(color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountCard(
      BuildContext context, WidgetRef ref, AuthState state) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          if (state.isAuthenticated) ...[
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.primary,
                child: Icon(Icons.person, color: AppColors.textPrimary),
              ),
              title: Text(state.user?.name ?? 'ผู้ใช้'),
              subtitle: Text(state.user?.email ?? ''),
            ),
            const Divider(color: AppColors.cardBorder, height: 1),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.error),
              title: const Text('ออกจากระบบ'),
              onTap: () {
                ref.read(authNotifierProvider.notifier).signOut();
              },
            ),
          ] else ...[
            ListTile(
              leading: const Icon(Icons.login),
              title: const Text('เข้าสู่ระบบ'),
              subtitle: const Text('เข้าสู่ระบบเพื่อ sync ประวัติความฝัน'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                // TODO: Navigate to login
                _showComingSoonDialog(context);
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAppSettings(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text(AppStrings.notifications),
            trailing: Switch(
              value: false,
              onChanged: (value) {
                // TODO: Implement notifications
              },
              activeColor: AppColors.secondary,
            ),
          ),
          const Divider(color: AppColors.cardBorder, height: 1),
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text(AppStrings.language),
            trailing: const Text('ไทย'),
            onTap: () {
              // TODO: Language settings
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSettings(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text(AppStrings.privacyPolicy),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // TODO: Open privacy policy
            },
          ),
          const Divider(color: AppColors.cardBorder, height: 1),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text(AppStrings.termsOfService),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // TODO: Open terms of service
            },
          ),
          const Divider(color: AppColors.cardBorder, height: 1),
          ListTile(
            leading: const Icon(Icons.share_outlined),
            title: const Text('แนะนำแอปให้เพื่อน'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // TODO: Share app
            },
          ),
          const Divider(color: AppColors.cardBorder, height: 1),
          ListTile(
            leading: const Icon(Icons.star_outline),
            title: const Text('ให้คะแนนแอป'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // TODO: Rate app
            },
          ),
        ],
      ),
    );
  }

  void _showComingSoonDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Coming Soon'),
        content: const Text('ฟีเจอร์นี้กำลังพัฒนา จะเปิดให้ใช้งานเร็วๆ นี้'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ตกลง'),
          ),
        ],
      ),
    );
  }
}
