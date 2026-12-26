import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/di/service_locator.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/invoices/data/services/invoice_pdf_service.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/settings/domain/usecases/get_shop_settings_usecase.dart';

/// Button that generates and shares the invoice PDF offline using Cairo fonts.
class ShareInvoicePdfButton extends StatefulWidget {
  const ShareInvoicePdfButton({required this.details, super.key});

  final InvoiceDetailsEntity details;

  @override
  State<ShareInvoicePdfButton> createState() => _ShareInvoicePdfButtonState();
}

class _ShareInvoicePdfButtonState extends State<ShareInvoicePdfButton> {
  bool _isExporting = false;

  Future<void> _sharePdf() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);

    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;

    try {
      final shopSettings = sl<GetShopSettingsUseCase>()();
      await sl<InvoicePdfService>().shareInvoicePdf(
        details: widget.details,
        shopSettings: shopSettings,
        sharePositionOrigin: origin,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('تعذر إنشاء أو مشاركة ملف PDF'),
            backgroundColor: AppColors.crimsonText,
          ),
        );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: _isExporting ? null : _sharePdf,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.deepSlateNavy,
        foregroundColor: AppColors.crispWhite,
        padding: const EdgeInsetsDirectional.symmetric(
          vertical: AppSpacing.gutterMd,
        ),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.cardMd),
      ),
      icon: _isExporting
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.crispWhite,
              ),
            )
          : const Icon(Icons.picture_as_pdf_outlined, size: 20),
      label: const Text('مشاركة PDF'),
    );
  }
}
