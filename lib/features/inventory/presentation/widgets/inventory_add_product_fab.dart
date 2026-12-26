import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/features/inventory/presentation/controllers/inventory/inventory_cubit.dart';
import 'package:kaizen_auto/features/inventory/presentation/controllers/inventory/inventory_state.dart';

/// Extended floating action button for adding a new product from inventory.
class InventoryAddProductFab extends StatelessWidget {
  const InventoryAddProductFab({required this.onPressed, super.key});

  final ValueChanged<InventoryState> onPressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<InventoryCubit, InventoryState>(
      buildWhen: (prev, curr) =>
          prev.categories != curr.categories ||
          prev.selectedCategoryId != curr.selectedCategoryId,
      builder: (context, state) => FloatingActionButton.extended(
        heroTag: 'inventory_add_product_fab',
        onPressed: () => onPressed(state),
        backgroundColor: AppColors.automotiveAmber,
        foregroundColor: AppColors.onAmber,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: const StadiumBorder(
          side: BorderSide(color: AppColors.cardBorder, width: 1),
        ),
        label: Text(
          '+ إضافة صنف',
          style: textTheme.labelLarge?.copyWith(color: AppColors.onAmber),
        ),
      ),
    );
  }
}
