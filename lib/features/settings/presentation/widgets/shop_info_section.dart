import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/theme/app_typography.dart';

/// Section 1: Shop details displayed on exported PDF invoices.
class ShopInfoSection extends StatelessWidget {
  const ShopInfoSection({
    required this.nameController,
    required this.phoneController,
    required this.addressController,
    required this.isSaving,
    required this.onSave,
    super.key,
  });

  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController addressController;
  final bool isSaving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'بيانات المحل — تظهر في الفاتورة PDF',
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        Container(
          padding: const EdgeInsetsDirectional.all(AppSpacing.gutterLg),
          decoration: BoxDecoration(
            color: AppColors.crispWhite,
            borderRadius: AppRadii.cardLg,
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SettingsTextField(
                controller: nameController,
                label: 'اسم المحل',
                hint: 'مثال: كايزن أوتو لزيوت السيارات',
                icon: Icons.storefront_outlined,
                enabled: !isSaving,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.gutterMd),
              _SettingsTextField(
                controller: phoneController,
                label: 'رقم الهاتف',
                hint: 'مثال: 01000000000',
                icon: Icons.phone_outlined,
                enabled: !isSaving,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                isNumeric: true,
              ),
              const SizedBox(height: AppSpacing.gutterMd),
              _SettingsTextField(
                controller: addressController,
                label: 'العنوان',
                hint: 'مثال: شارع التحرير، بجوار محطة الوقود',
                icon: Icons.location_on_outlined,
                enabled: !isSaving,
                maxLines: 2,
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: AppSpacing.gutterLg),
              FilledButton.icon(
                onPressed: isSaving ? null : onSave,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.deepSlateNavy,
                  foregroundColor: AppColors.crispWhite,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(borderRadius: AppRadii.cardMd),
                ),
                icon: isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.crispWhite,
                        ),
                      )
                    : const Icon(Icons.save_outlined, size: 20),
                label: const Text('حفظ بيانات المحل'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingsTextField extends StatelessWidget {
  const _SettingsTextField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.enabled,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.maxLines = 1,
    this.isNumeric = false,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool enabled;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final int maxLines;
  final bool isNumeric;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.labelMedium?.copyWith(
            color: AppColors.deepSlateNavy,
          ),
        ),
        const SizedBox(height: AppSpacing.gutterXs),
        TextFormField(
          controller: controller,
          enabled: enabled,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          maxLines: maxLines,
          style: isNumeric
              ? textTheme.bodyMedium?.copyWith(
                  fontFeatures: AppTypography.tabularFeatures,
                )
              : textTheme.bodyMedium,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 20, color: AppColors.onSurfaceVariant),
            contentPadding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.gutterMd,
              vertical: AppSpacing.gutterMd,
            ),
          ),
        ),
      ],
    );
  }
}
