import 'package:cars/app/models/frombackend/usermodel.dart';
import 'package:cars/app/modules/user_controller.dart';
import 'package:cars/app/core/constants/strings_assets_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:cars/app/core/styles/colors.dart';
import 'package:cars/app/core/styles/text_styles.dart';
import 'package:cars/app/models/frombackend/ordermodel.dart';
import 'package:cars/app/modules/orderdetails/controllers/orderdetails_controller.dart';
import 'package:url_launcher/url_launcher.dart';

class OrderdetailsView extends GetView<OrderdetailsController> {
  OrderdetailsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          StringsAssetsConstants.orderDetails,
          style: TextStyles.titleSmall(context)
              .copyWith(color: MainColors.primaryColor),
        ),
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.order.value == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 60.r,
                  color: MainColors.disableColor(context),
                ),
                SizedBox(height: 16.h),
                Text(
                  StringsAssetsConstants.orderNotFound,
                  style: TextStyles.titleMedium(context),
                ),
              ],
            ),
          );
        }

        final order = controller.order.value!;

        return Stack(
          children: [
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusCard(context, order),
                  SizedBox(height: 16.h),
                  _buildOrderDetails(context, order),
                  SizedBox(height: 16.h),

                  if (order.carId != null) ...[
                    _buildCarDetails(context, order),
                    SizedBox(height: 16.h),
                  ],
                  if (order.firstName != null && order.lastName != null) ...[
                    _buildStoreDetails(context, order),
                    SizedBox(height: 16.h),
                  ],

                  SizedBox(height: 80.h), // Space for action buttons
                ],
              ),
            ),
          ],
        );
      }),
      bottomSheet: Obx(
        () => controller.order.value?.status == OrderStatus.pending &&
                Get.find<UserController>().currentUser.value.userType ==
                    UserType.store
            ? _buildActionButtons(context, controller.order.value!)
            : Container(
                decoration: BoxDecoration(
                  gradient: MainColors.primaryGradientColor,
                  boxShadow: [
                    BoxShadow(
                      spreadRadius: 1.r,
                      offset: Offset(0, -1),
                      color: MainColors.shadowColor(context)!,
                    )
                  ],
                ),
                height: 60.h,
                child: Center(
                  child: Text(
                    StringsAssetsConstants.thanksForUsing,
                    style: TextStyles.bodyLarge(context).copyWith(
                      color: MainColors.whiteColor,
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context, OrderModel order) {
    Color statusColor;

    switch (order.status) {
      case OrderStatus.pending:
        statusColor = MainColors.accentColor;
        break;
      case OrderStatus.lookingForStore:
        statusColor = MainColors.infoColor(context)!;
        break;
      case OrderStatus.confirmed:
        statusColor = MainColors.successColor(context)!;
        break;
      case OrderStatus.completed:
        statusColor = MainColors.successColor(context)!;
        break;
      case OrderStatus.cancelled:
        statusColor = MainColors.errorColor(context)!;
        break;
    }

    return Container(
      margin: EdgeInsets.all(16.r),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        border: Border.all(width: 1.r, color: statusColor),
        borderRadius: BorderRadius.circular(12.r),
        color: Color.alphaBlend(statusColor.withOpacity(0.10),
            Theme.of(context).colorScheme.surface),
        boxShadow: [
          BoxShadow(
            color: MainColors.shadowColor(context)!,
            spreadRadius: 1.r,
            blurRadius: 5.r,
            offset: Offset(0, 3.h),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60.w,
            height: 60.h,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              _getStatusIcon(order.status),
              color: statusColor,
              size: 30.r,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  StringsAssetsConstants.orderStatus,
                  style: TextStyles.bodyMedium(context),
                ),
                SizedBox(height: 4.h),
                Text(
                  order.status.displayName(),
                  style: TextStyles.titleSmall(context),
                ),
                SizedBox(height: 4.h),
                Text(
                  '${order.totalPrice} ${StringsAssetsConstants.currencyDa}',
                  style: TextStyles.titleMedium(context).copyWith(
                    color: MainColors.textColor(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderDetails(BuildContext context, OrderModel order) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: MainColors.backgroundColor(context),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: MainColors.shadowColor(context)!, width: 1),
        boxShadow: [
          BoxShadow(
            color: MainColors.shadowColor(context)!,
            spreadRadius: 1.r,
            blurRadius: 5.r,
            offset: Offset(0, 3.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            StringsAssetsConstants.orderInformation,
            style: TextStyles.titleMedium(context).copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(
            color: MainColors.primaryColor,
          ),
          _buildDetailRow(context, StringsAssetsConstants.product,
              order.productName ?? '—'),
          if (order.quantity != null)
            _buildDetailRow(context, StringsAssetsConstants.quantity,
                order.quantity.toString()),
          if (order.description != null && order.description!.isNotEmpty)
            _buildDetailRow(context, StringsAssetsConstants.description,
                order.description!),
          if (order.notes != null && order.notes!.isNotEmpty)
            _buildDetailRow(
                context, StringsAssetsConstants.notes, order.notes!),
        ],
      ),
    );
  }

  Widget _buildStoreDetails(BuildContext context, OrderModel order) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: MainColors.backgroundColor(context),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: MainColors.shadowColor(context)!, width: 1),
        boxShadow: [
          BoxShadow(
            color: MainColors.shadowColor(context)!,
            spreadRadius: 1.r,
            blurRadius: 5.r,
            offset: Offset(0, 3.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (order.storeName != null && order.storeName!.isNotEmpty)
                ? StringsAssetsConstants.storeInformation
                : StringsAssetsConstants.clientInformation,
            style: TextStyles.titleMedium(context).copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(
            color: MainColors.primaryColor,
          ),
          if (order.storeName != null && order.storeName!.isNotEmpty)
            _buildDetailRow(context, StringsAssetsConstants.storeName,
                order.storeName ?? '—'),
          if (order.firstName != null && order.firstName!.isNotEmpty)
            _buildDetailRow(context, StringsAssetsConstants.firstName,
                order.firstName ?? '—'),
          if (order.lastName != null && order.lastName!.isNotEmpty)
            _buildDetailRow(context, StringsAssetsConstants.familyName,
                order.lastName ?? '—'),
          if (order.phoneNumber != null && order.phoneNumber!.isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      StringsAssetsConstants.phoneNumber,
                      style: TextStyles.bodyMedium(context).copyWith(
                        color: MainColors.primaryColor,
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        final Uri phoneUri = Uri(
                          scheme: 'tel',
                          path: order.phoneNumber,
                        );
                        if (await canLaunchUrl(phoneUri)) {
                          await launchUrl(phoneUri);
                        }
                      },
                      child: Text(
                        order.phoneNumber!,
                        style: TextStyles.bodyMedium(context).copyWith(
                          fontWeight: FontWeight.w500,
                          color: MainColors.infoColor(context),
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCarDetails(BuildContext context, OrderModel order) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: MainColors.backgroundColor(context),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: MainColors.shadowColor(context)!, width: 1),
        boxShadow: [
          BoxShadow(
            color: MainColors.shadowColor(context)!,
            spreadRadius: 1.r,
            blurRadius: 5.r,
            offset: Offset(0, 3.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            StringsAssetsConstants.carInformation,
            style: TextStyles.titleMedium(context).copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(
            color: MainColors.primaryColor,
          ),
          _buildDetailRow(
              context, StringsAssetsConstants.model, order.carModel.toString()),
          _buildDetailRow(
              context, StringsAssetsConstants.brand, order.carMark.toString()),
          _buildDetailRow(context, StringsAssetsConstants.transmission,
              order.carBoiteVitesse.toString()),
          _buildDetailRow(context, StringsAssetsConstants.fuel_type,
              order.carEnergie.toString()),
          _buildDetailRow(context, StringsAssetsConstants.engine,
              order.carMoteur.toString()),
          _buildDetailRow(
              context, StringsAssetsConstants.year, order.carYear.toString()),
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyles.bodyMedium(context).copyWith(
                color: MainColors.primaryColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyles.bodyMedium(context).copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, OrderModel order) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: MainColors.backgroundColor(context),
        boxShadow: [
          BoxShadow(
            color: MainColors.shadowColor(context)!.withOpacity(0.2),
            spreadRadius: 1.r,
            blurRadius: 10.r,
            offset: Offset(0, -3.h),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: controller.isProcessing.value
                  ? null
                  : () => controller.refuseOrder(order.clientId),
              style: ElevatedButton.styleFrom(
                backgroundColor: MainColors.whiteColor,
                foregroundColor: MainColors.logoutColor,
                side: BorderSide(color: MainColors.logoutColor, width: 1.r),
                padding: EdgeInsets.symmetric(vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Text(
                StringsAssetsConstants.refuse,
                style: TextStyles.bodyMedium(context),
              ),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: ElevatedButton(
              onPressed: controller.isProcessing.value
                  ? null
                  : () => controller.markOrderAsPaid(order.id),
              style: ElevatedButton.styleFrom(
                backgroundColor: MainColors.successColor(context),
                padding: EdgeInsets.symmetric(vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: controller.isProcessing.value
                  ? SizedBox(
                      height: 20.h,
                      width: 20.w,
                      child: CircularProgressIndicator(
                        color: MainColors.whiteColor,
                        strokeWidth: 2.r,
                      ),
                    )
                  : Text(
                      StringsAssetsConstants.markAsCompleted,
                      style: TextStyles.bodyMedium(context).copyWith(
                        color: MainColors.whiteColor,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getStatusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Icons.pending_outlined;
      case OrderStatus.lookingForStore:
        return Icons.search;
      case OrderStatus.confirmed:
        return Icons.check_circle_outline;
      case OrderStatus.completed:
        return Icons.done_all;
      case OrderStatus.cancelled:
        return Icons.cancel_outlined;
    }
  }
}
