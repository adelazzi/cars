import 'package:cars/app/core/components/others/wilaya_picker.dart';
import 'package:cars/app/core/constants/strings_assets_constants.dart';
import 'package:cars/app/core/styles/colors.dart';
import 'package:cars/app/core/styles/text_styles.dart';
import 'package:cars/app/models/frombackend/usermodel.dart';
import 'package:cars/app/modules/explore/controllers/explore_controller.dart';
import 'package:cars/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class ExploreView extends GetView<ExploreController> {
  const ExploreView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          StringsAssetsConstants.stores,
          style: TextStyles.titleSmall(context)
              .copyWith(color: MainColors.primaryColor),
        ),
      ),
      body: Column(
        children: [
          _buildSearchBar(context),
          _buildWilayaFilter(context),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              final stores = controller.filteredStores;
              return RefreshIndicator(
                onRefresh: controller.fetchStores,
                child: stores.isEmpty
                    ? _buildEmpty(context)
                    : ListView.builder(
                        padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
                        itemCount: stores.length,
                        itemBuilder: (context, index) =>
                            _StoreTile(store: stores[index]),
                      ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 8.h),
      child: TextField(
        onChanged: (value) => controller.searchQuery.value = value,
        decoration: InputDecoration(
          hintText: StringsAssetsConstants.searchStores,
          prefixIcon: Icon(Iconsax.search_normal_1, size: 20.sp),
        ),
      ),
    );
  }

  Widget _buildWilayaFilter(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Obx(() {
          final w = controller.wilaya.value;
          return InputChip(
            avatar: Icon(Iconsax.location,
                size: 18.sp, color: MainColors.onAccentColor),
            label: Text(
              w == null
                  ? StringsAssetsConstants.allWilayas
                  : wilayaDisplayName(w),
              style: TextStyles.bodySmall(context).copyWith(
                  color: MainColors.onAccentColor, fontWeight: FontWeight.w700),
            ),
            backgroundColor: MainColors.accentSoftColor,
            side: BorderSide.none,
            onPressed: () async {
              final picked = await showWilayaPicker(context);
              if (picked != null) controller.wilaya.value = picked;
            },
            onDeleted: w == null ? null : () => controller.wilaya.value = null,
            deleteIconColor: MainColors.onAccentColor,
          );
        }),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 32.w),
      children: [
        SizedBox(height: 100.h),
        Icon(Iconsax.shop,
            size: 64.sp, color: MainColors.disableColor(context)),
        SizedBox(height: 16.h),
        Text(
          StringsAssetsConstants.noStoresFound,
          textAlign: TextAlign.center,
          style: TextStyles.labelMedium(context),
        ),
      ],
    );
  }
}

class _StoreTile extends StatelessWidget {
  final UserModel store;
  const _StoreTile({required this.store});

  @override
  Widget build(BuildContext context) {
    final place = [store.commune, store.wilaya]
        .where((p) => p != null && p.trim().isNotEmpty)
        .join(', ');
    final hasImage =
        store.profileImage != null && store.profileImage!.isNotEmpty;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: MainColors.shadowColor(context)!),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        onTap: () => Get.toNamed(Routes.STOREDETAILS, arguments: store.id),
        leading: Container(
          width: 52.r,
          height: 52.r,
          decoration: BoxDecoration(
            gradient: MainColors.primaryGradientColor,
            borderRadius: BorderRadius.circular(12.r),
            image: hasImage
                ? DecorationImage(
                    image: NetworkImage(store.profileImage!), fit: BoxFit.cover)
                : null,
          ),
          child: hasImage
              ? null
              : Icon(Iconsax.shop, color: MainColors.accentColor, size: 24.sp),
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                store.name ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyles.bodyLarge(context)
                    .copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            if (store.verified) ...[
              SizedBox(width: 4.w),
              Icon(Iconsax.verify5,
                  size: 16.sp, color: MainColors.successColor(context)),
            ],
          ],
        ),
        subtitle: place.isEmpty
            ? null
            : Text(
                place,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyles.bodySmall(context).copyWith(
                  color: MainColors.textColor(context)?.withOpacity(0.65),
                ),
              ),
        trailing: store.rating > 0
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded,
                      color: MainColors.accentColor, size: 18.sp),
                  Text(store.rating.toStringAsFixed(1),
                      style: TextStyles.bodySmall(context)
                          .copyWith(fontWeight: FontWeight.w700)),
                ],
              )
            : Icon(Icons.chevron_right,
                color: MainColors.disableColor(context)),
      ),
    );
  }
}
