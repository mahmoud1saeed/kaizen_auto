import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/settings/presentation/controllers/settings_cubit.dart';
import 'package:kaizen_auto/features/settings/presentation/controllers/settings_state.dart';
import 'package:kaizen_auto/features/settings/presentation/widgets/inventory_management_section.dart';
import 'package:kaizen_auto/features/settings/presentation/widgets/security_section.dart';
import 'package:kaizen_auto/features/settings/presentation/widgets/shop_info_section.dart';
import 'package:kaizen_auto/features/updates/presentation/widgets/update_check_tile.dart';

/// Settings screen (`الإعدادات`) aligned to `kaizen_auto_design_system.md`.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;

  @override
  void initState() {
    super.initState();
    final current = context.read<SettingsCubit>().state.shopSettings;
    _nameController = TextEditingController(text: current.shopName);
    _phoneController = TextEditingController(text: current.shopPhone);
    _addressController = TextEditingController(text: current.shopAddress);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    FocusScope.of(context).unfocus();
    final ok = await context.read<SettingsCubit>().saveShopSettings(
      shopName: _nameController.text,
      shopPhone: _phoneController.text,
      shopAddress: _addressController.text,
    );
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    if (ok) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('تم حفظ بيانات المحل بنجاح'),
          backgroundColor: AppColors.deepSlateNavy,
        ),
      );
    } else {
      final message =
          context.read<SettingsCubit>().state.errorMessage ??
          'تعذر حفظ الإعدادات';
      messenger.showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.crimsonText,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: AppSpacing.gutterSm),
          child: IconButton(
            tooltip: 'رجوع',
            onPressed: () => context.pop(),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.crispWhite,
              side: const BorderSide(color: AppColors.cardBorder),
            ),
            icon: const Icon(Icons.arrow_back, size: 20),
          ),
        ),
        title: Text('الإعدادات', style: textTheme.headlineMedium),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.cardBorder),
        ),
      ),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.pageMargin,
              AppSpacing.gutterLg,
              AppSpacing.pageMargin,
              AppSpacing.section,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ShopInfoSection(
                  nameController: _nameController,
                  phoneController: _phoneController,
                  addressController: _addressController,
                  isSaving: state.isSaving,
                  onSave: _saveSettings,
                ),
                const SizedBox(height: AppSpacing.gutterXl),
                const InventoryManagementSection(),
                const SizedBox(height: AppSpacing.gutterXl),
                const UpdateCheckTile(),
                const SizedBox(height: AppSpacing.gutterXl),
                const SecuritySection(),
              ],
            ),
          );
        },
      ),
    );
  }
}
