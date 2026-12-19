import 'package:cars/app/core/constants/strings_assets_constants.dart';
import 'package:cars/app/core/styles/colors.dart';
import 'package:cars/app/modules/explore/views/explore_view.dart';
import 'package:cars/app/modules/home/views/home_view.dart';
import 'package:cars/app/modules/main/controllers/main_controller.dart';
import 'package:cars/app/modules/orders/views/orders_view.dart';
import 'package:cars/app/modules/profile/views/profile_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class MainView extends GetView<MainController> {
  MainView({Key? key}) : super(key: key);

  final List<Widget> screens = [
    const HomeView(),
    const ExploreView(),
    const OrdersView(),
    ProfileView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() => IndexedStack(
            index: controller.selectedIndex.value,
            children: screens,
          )),
      bottomNavigationBar: Obx(
        () => NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: MainColors.primaryColor,
            indicatorColor: MainColors.accentColor,
            labelTextStyle: WidgetStateProperty.resolveWith(
              (states) => TextStyle(
                fontSize: 12.sp,
                fontWeight: states.contains(WidgetState.selected)
                    ? FontWeight.w700
                    : FontWeight.w500,
                color: states.contains(WidgetState.selected)
                    ? MainColors.whiteColor
                    : MainColors.whiteColor.withOpacity(0.65),
              ),
            ),
            iconTheme: WidgetStateProperty.resolveWith(
              (states) => IconThemeData(
                size: 22.sp,
                color: states.contains(WidgetState.selected)
                    ? MainColors.onAccentColor
                    : MainColors.whiteColor.withOpacity(0.65),
              ),
            ),
          ),
          child: NavigationBar(
            height: 68.h,
            selectedIndex: controller.selectedIndex.value,
            onDestinationSelected: controller.changeIndex,
            destinations: [
              NavigationDestination(
                icon: const Icon(Iconsax.home_2),
                selectedIcon: const Icon(Iconsax.home_25),
                label: StringsAssetsConstants.navHome,
              ),
              NavigationDestination(
                icon: const Icon(Iconsax.shop),
                selectedIcon: const Icon(Iconsax.shop5),
                label: StringsAssetsConstants.stores,
              ),
              NavigationDestination(
                icon: const Icon(Iconsax.receipt_item),
                selectedIcon: const Icon(Iconsax.receipt_item5),
                label: StringsAssetsConstants.navOrders,
              ),
              NavigationDestination(
                icon: const Icon(Iconsax.profile_circle),
                selectedIcon: const Icon(Iconsax.profile_circle5),
                label: StringsAssetsConstants.navProfile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
