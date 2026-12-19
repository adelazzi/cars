import 'package:cars/app/core/components/cards/carsbrandcomponent.dart';
import 'package:cars/app/core/components/cards/wilayacard.dart';
import 'package:cars/app/core/components/others/titelsection.dart';
import 'package:cars/app/core/constants/wilayas.dart';
import 'package:cars/app/modules/home/views/sections/storessection.dart';
import 'package:cars/app/modules/home/views/sections/actionsection.dart';
import 'package:cars/app/modules/home/views/sections/bannersection.dart';
import 'package:cars/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:cars/app/core/constants/strings_assets_constants.dart';
import 'package:cars/app/core/styles/colors.dart';
import 'package:cars/app/core/styles/text_styles.dart';
import 'package:cars/app/modules/home/controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: MainColors.backgroundColor(context),
        centerTitle: false,
        titleSpacing: 16.w,
        title: Text(
          StringsAssetsConstants.appName,
          style: TextStyles.titleSmall(context).copyWith(
            color: MainColors.primaryColor,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            tooltip: StringsAssetsConstants.notifications,
            icon: Icon(Iconsax.notification,
                color: MainColors.textColor(context)),
            onPressed: () => Get.toNamed(Routes.NOTIFICATIONS),
          ),
          SizedBox(width: 8.w),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          controller.fetchmydata();
          controller.update();
        },
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics()),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 8.h),
                const SearchPartCard(),
                SizedBox(height: 16.h),
                Obx(() {
                  return controller.ads.isEmpty
                      ? const SizedBox.shrink()
                      : const ModernBannerSection();
                }),
                SizedBox(height: 8.h),
                Obx(() => controller.topStores.isEmpty
                    ? const SizedBox.shrink()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TitleSection(
                            title: StringsAssetsConstants.topStores,
                            subtitle: StringsAssetsConstants.trustedSellers,
                          ),
                          TopStores(topStores: controller.topStores.toList()),
                        ],
                      )),
                SizedBox(height: 12.h),
                TitleSection(title: StringsAssetsConstants.wilayas),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: WilayasData.allWilayas
                        .sublist(1, 9)
                        .map((wilaya) => wilayacard(wilaya: wilaya))
                        .toList(),
                  ),
                ),
                SizedBox(height: 20.h),
                Obx(() => controller.topBrands.isEmpty
                    ? const SizedBox.shrink()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TitleSection(title: StringsAssetsConstants.carBrands),
                          SizedBox(
                            height: 140.h,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: controller.topBrands.length,
                              itemBuilder: (context, index) {
                                final brand = controller.topBrands[index];
                                return Padding(
                                  padding:
                                      EdgeInsetsDirectional.only(end: 12.w),
                                  child: CarsBrandComponent(
                                    brandName: brand.name,
                                    logoUrl: brand.image,
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      )),
                SizedBox(height: 24.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
