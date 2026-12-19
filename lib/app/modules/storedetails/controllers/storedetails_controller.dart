import 'package:cars/app/core/constants/strings_assets_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cars/app/models/frombackend/usermodel.dart';
import 'package:url_launcher/url_launcher.dart';

class StoredetailsController extends GetxController {
  final Rx<UserModel> store = UserModel.empty().obs;
  final RxBool isLoading = true.obs;

  final ScrollController scrollController = ScrollController();
  final RxBool showAppBarTitle = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadStoreDetails();
    // Listen for scroll to change AppBar appearance
    scrollController.addListener(() {
      showAppBarTitle.value = scrollController.offset > 140;
    });
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  Future<void> loadStoreDetails() async {
    isLoading.value = true;
    try {
      final storeId = Get.arguments as int?;
      if (storeId != null) {
        final storeData = await UserModel.getUserById(storeId);
        if (storeData != null) {
          store.value = storeData;
        }
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Get.snackbar('Error', 'Store ID not provided');
        });
      }
    } catch (e) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.snackbar('Error', 'Failed to load store details');
      });
    } finally {
      isLoading.value = false;
    }
  }

  void contactStore() {
    if (store.value.phoneNumber != null &&
        store.value.phoneNumber!.isNotEmpty) {
      final phoneNumber =
          store.value.phoneNumber!.replaceAll(RegExp(r'[^\d+]'), '');
      try {
        launchUrl(Uri.parse('tel:$phoneNumber'));
      } catch (e) {
        Get.snackbar(
            StringsAssetsConstants.error, StringsAssetsConstants.couldNotCall);
      }
    } else {
      Get.snackbar(
          StringsAssetsConstants.contact, StringsAssetsConstants.noPhoneNumber);
    }
  }

  /// Opens the store's address in the phone's maps app.
  void openDirections() {
    final parts = [store.value.address, store.value.commune, store.value.wilaya]
        .where((p) => p != null && p.trim().isNotEmpty)
        .join(', ');
    if (parts.isEmpty) return;
    launchUrl(
      Uri.parse(
          'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(parts)}'),
      mode: LaunchMode.externalApplication,
    );
  }
}
