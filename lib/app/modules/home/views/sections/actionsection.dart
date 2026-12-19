import 'package:cars/app/core/constants/strings_assets_constants.dart';
import 'package:cars/app/core/styles/colors.dart';
import 'package:cars/app/core/styles/text_styles.dart';
import 'package:cars/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

/// The main call to action on Home: "What part do you need?".
/// Opens the part request flow (fastrequest module).
class SearchPartCard extends StatelessWidget {
  const SearchPartCard({Key? key}) : super(key: key);

  void _openRequest() => Get.toNamed(Routes.FASTREQUEST);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        gradient: MainColors.primaryGradientColor,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            StringsAssetsConstants.searchPartTitle,
            style: TextStyles.titleSmall(context).copyWith(
              color: MainColors.whiteColor,
              fontWeight: FontWeight.w800,
            ),
            maxLines: 2,
          ),
          SizedBox(height: 14.h),
          Material(
            color: MainColors.whiteColor,
            borderRadius: BorderRadius.circular(14.r),
            child: InkWell(
              onTap: _openRequest,
              borderRadius: BorderRadius.circular(14.r),
              child: Container(
                height: 50.h,
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                child: Row(
                  children: [
                    Icon(Iconsax.search_normal_1,
                        size: 20.sp, color: MainColors.categoryColor),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        StringsAssetsConstants.searchPartHint,
                        style: TextStyles.bodyMedium(context)
                            .copyWith(color: MainColors.categoryColor),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(Iconsax.camera,
                        size: 22.sp, color: MainColors.primaryColor),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          SizedBox(
            height: 52.h,
            child: ElevatedButton(
              onPressed: _openRequest,
              style: ElevatedButton.styleFrom(
                backgroundColor: MainColors.accentColor,
                foregroundColor: MainColors.onAccentColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
              child: Text(
                StringsAssetsConstants.askNearbyStores,
                style: TextStyles.bodyLarge(context).copyWith(
                  color: MainColors.onAccentColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
