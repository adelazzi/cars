import 'package:cars/app/core/constants/images_assets_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cars/app/core/constants/strings_assets_constants.dart';
import 'package:cars/app/core/styles/colors.dart';
import 'package:cars/app/core/styles/text_styles.dart';
import 'package:cars/app/modules/storedetails/controllers/storedetails_controller.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';

class StoredetailsView extends GetView<StoredetailsController> {
  const StoredetailsView({Key? key}) : super(key: key);

  String get _location => [
        controller.store.value.address,
        controller.store.value.commune,
        controller.store.value.wilaya,
      ].where((p) => p != null && p.trim().isNotEmpty).join(', ');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final store = controller.store.value;

        return NestedScrollView(
          controller: controller.scrollController,
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                expandedHeight: 220.0.h,
                pinned: true,
                backgroundColor: MainColors.primaryColor,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(Iconsax.arrow_left_2,
                      color: MainColors.whiteColor, size: 24.sp),
                  onPressed: () => Get.back(),
                ),
                title: Obx(() => AnimatedOpacity(
                      opacity: controller.showAppBarTitle.value ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: Text(
                        store.name ?? '',
                        style: TextStyles.titleSmall(context)
                            .copyWith(color: MainColors.whiteColor),
                      ),
                    )),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      store.profileImage != null &&
                              store.profileImage!.isNotEmpty
                          ? Image.network(
                              store.profileImage!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Image.asset(ImagesAssetsConstants.voiture,
                                      fit: BoxFit.cover),
                            )
                          : Image.asset(ImagesAssetsConstants.voiture,
                              fit: BoxFit.cover),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              MainColors.primaryColor.withOpacity(0.15),
                              MainColors.primaryColor.withOpacity(0.7),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            ];
          },
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 16.h),
                // Name and rating
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        store.name ?? '',
                        style: TextStyles.titleSmall(context),
                        maxLines: 2,
                      ),
                    ),
                    if (store.rating > 0) ...[
                      Icon(Icons.star_rounded,
                          color: MainColors.accentColor, size: 22.sp),
                      SizedBox(width: 4.w),
                      Text(
                        store.rating.toStringAsFixed(1),
                        style: TextStyles.bodyMedium(context)
                            .copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 8.h),
                if (_location.isNotEmpty)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Iconsax.location,
                          size: 18.sp,
                          color:
                              MainColors.textColor(context)?.withOpacity(0.65)),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          _location,
                          style: TextStyles.bodyMedium(context).copyWith(
                            color: MainColors.textColor(context)
                                ?.withOpacity(0.75),
                          ),
                        ),
                      ),
                    ],
                  ),
                SizedBox(height: 12.h),
                // Badges
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    if (store.verified)
                      _badge(
                          context,
                          Iconsax.verify,
                          StringsAssetsConstants.verified,
                          MainColors.successColor(context)!),
                    if (store.premium)
                      _badge(
                          context,
                          Iconsax.crown_1,
                          StringsAssetsConstants.premium,
                          MainColors.primaryColor),
                  ],
                ),
                SizedBox(height: 20.h),
                // Actions
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 52.h,
                        child: ElevatedButton.icon(
                          icon: Icon(Iconsax.call, size: 20.sp),
                          label: Text(StringsAssetsConstants.call,
                              style: TextStyles.button(context).copyWith(
                                  color: MainColors.onAccentColor,
                                  fontWeight: FontWeight.w800)),
                          onPressed: controller.contactStore,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: MainColors.accentColor,
                            foregroundColor: MainColors.onAccentColor,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: SizedBox(
                        height: 52.h,
                        child: OutlinedButton.icon(
                          icon: Icon(Iconsax.routing_2, size: 20.sp),
                          label: Text(StringsAssetsConstants.directions,
                              style: TextStyles.button(context).copyWith(
                                  color: MainColors.primaryColor,
                                  fontWeight: FontWeight.w800)),
                          onPressed: _location.isEmpty
                              ? null
                              : controller.openDirections,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: MainColors.primaryColor,
                            side: const BorderSide(
                                color: MainColors.primaryColor, width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24.h),
                // Closed days
                if (store.weekend != null && store.weekend!.trim().isNotEmpty)
                  _infoCard(
                    context,
                    icon: Iconsax.calendar,
                    title: StringsAssetsConstants.closedOn,
                    value: _translateDays(store.weekend!),
                  ),
                if (store.phoneNumber != null && store.phoneNumber!.isNotEmpty)
                  _infoCard(
                    context,
                    icon: Iconsax.call,
                    title: StringsAssetsConstants.phoneNumber,
                    value: store.phoneNumber!,
                  ),
                // Brands the store handles
                if (store.brands != null && store.brands!.isNotEmpty) ...[
                  SizedBox(height: 12.h),
                  Text(StringsAssetsConstants.brandsHandled,
                      style: TextStyles.labelMedium(context)),
                  SizedBox(height: 12.h),
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: store.brands!
                        .map((brand) => Chip(
                              label: Text(brand.name,
                                  style: TextStyles.bodySmall(context)
                                      .copyWith(fontWeight: FontWeight.w700)),
                              backgroundColor: MainColors.accentSoftColor,
                              side: BorderSide.none,
                            ))
                        .toList(),
                  ),
                ],
                SizedBox(height: 32.h),
              ],
            ),
          ),
        );
      }),
    );
  }

  /// "Friday,Saturday" → "Vendredi, Samedi" in the current language.
  String _translateDays(String days) => days
      .split(RegExp(r'[,;]'))
      .map((d) => d.trim())
      .where((d) => d.isNotEmpty)
      .map((d) => 'day_${d.toLowerCase()}'.tr)
      .join(', ');

  Widget _badge(BuildContext context, IconData icon, String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withOpacity(0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16.sp, color: color),
          SizedBox(width: 4.w),
          Text(text,
              style: TextStyles.bodySmall(context)
                  .copyWith(color: color, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _infoCard(BuildContext context,
      {required IconData icon, required String title, required String value}) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: MainColors.shadowColor(context)!),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.r),
            decoration: BoxDecoration(
              color: MainColors.accentSoftColor,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, color: MainColors.onAccentColor, size: 20.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyles.bodySmall(context).copyWith(
                        color:
                            MainColors.textColor(context)?.withOpacity(0.65))),
                Text(value,
                    style: TextStyles.bodyMedium(context)
                        .copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
