import 'package:cars/app/core/components/cards/ordertile.dart';
import 'package:cars/app/models/frombackend/ordermodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:cars/app/core/constants/strings_assets_constants.dart';
import 'package:cars/app/core/styles/colors.dart';
import 'package:cars/app/core/styles/text_styles.dart';
import 'package:cars/app/modules/orders/controllers/orders_controller.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OrdersView extends GetView<OrdersController> {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          StringsAssetsConstants.myOrders,
          style: TextStyles.titleSmall(context)
              .copyWith(color: MainColors.primaryColor),
        ),
      ),
      body: Obx(
        () => RefreshIndicator(
          onRefresh: controller.fetchOrders,
          child: controller.orders.isEmpty
              ? _buildEmpty(context)
              : ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  itemCount: controller.orders.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) return _buildHeader(context);
                    return OrderTile(order: controller.orders[index - 1]);
                  },
                ),
        ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    // ListView so pull-to-refresh still works on an empty screen.
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 32.w),
      children: [
        SizedBox(height: 120.h),
        Icon(Iconsax.receipt_item,
            size: 64.sp, color: MainColors.disableColor(context)),
        SizedBox(height: 16.h),
        Text(
          StringsAssetsConstants.noOrdersYet,
          textAlign: TextAlign.center,
          style: TextStyles.labelMedium(context),
        ),
        SizedBox(height: 8.h),
        Text(
          StringsAssetsConstants.noOrdersHint,
          textAlign: TextAlign.center,
          style: TextStyles.bodyMedium(context).copyWith(
            color: MainColors.textColor(context)?.withOpacity(0.65),
          ),
        ),
      ],
    );
  }

  int _count(OrderStatus status) =>
      controller.orders.where((order) => order.status == status).length;

  Widget _buildHeader(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: MainColors.shadowColor(context)!),
      ),
      padding: EdgeInsets.symmetric(vertical: 18.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildInfoColumn(context, controller.orders.length.toString(),
              StringsAssetsConstants.totalOrders, MainColors.primaryColor),
          _buildInfoColumn(
              context,
              _count(OrderStatus.completed).toString(),
              OrderStatus.completed.displayName(),
              MainColors.successColor(context)!),
          _buildInfoColumn(
              context,
              _count(OrderStatus.pending).toString(),
              OrderStatus.pending.displayName(),
              MainColors.textColor(context)!),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(
      BuildContext context, String value, String title, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyles.titleSmall(context).copyWith(color: color),
        ),
        SizedBox(height: 4.h),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyles.bodySmall(context).copyWith(
            color: MainColors.textColor(context)?.withOpacity(0.65),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
