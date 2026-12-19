import 'package:cars/app/core/constants/wilayas.dart';
import 'package:cars/app/models/frombackend/usermodel.dart';
import 'package:get/get.dart';

/// Explore tab: browse every store, search by name, filter by wilaya.
class ExploreController extends GetxController {
  final RxBool isLoading = true.obs;
  final RxList<UserModel> stores = <UserModel>[].obs;
  final RxString searchQuery = ''.obs;
  final Rxn<Wilaya> wilaya = Rxn<Wilaya>();

  @override
  void onInit() {
    super.onInit();
    fetchStores();
  }

  Future<void> fetchStores() async {
    isLoading.value = true;
    final page = await UserModel.fetchAllStores();
    stores.assignAll(page.results ?? []);
    isLoading.value = false;
  }

  List<UserModel> get filteredStores {
    final query = searchQuery.value.trim().toLowerCase();
    final w = wilaya.value;
    return stores.where((store) {
      if (query.isNotEmpty &&
          !(store.name ?? '').toLowerCase().contains(query)) {
        return false;
      }
      if (w != null) {
        final sw = (store.wilaya ?? '').trim().toLowerCase();
        final matches = sw == w.name.toLowerCase() ||
            sw == w.nameAr ||
            sw == w.num.toString() ||
            sw.startsWith('${w.num.toString().padLeft(2, '0')} ');
        if (!matches) return false;
      }
      return true;
    }).toList();
  }
}
