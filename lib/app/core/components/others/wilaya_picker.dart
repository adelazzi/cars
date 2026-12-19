import 'package:cars/app/core/constants/strings_assets_constants.dart';
import 'package:cars/app/core/constants/wilayas.dart';
import 'package:cars/app/core/styles/colors.dart';
import 'package:cars/app/core/styles/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

/// Wilaya name in the current language.
String wilayaDisplayName(Wilaya wilaya) =>
    Get.locale?.languageCode == 'ar' ? wilaya.nameAr : wilaya.name;

/// Opens a searchable list of the 58 wilayas and returns the one picked.
Future<Wilaya?> showWilayaPicker(BuildContext context) {
  return showModalBottomSheet<Wilaya>(
    context: context,
    isScrollControlled: true,
    backgroundColor: MainColors.backgroundColor(context),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
    ),
    builder: (context) => const _WilayaPickerSheet(),
  );
}

class _WilayaPickerSheet extends StatefulWidget {
  const _WilayaPickerSheet();

  @override
  State<_WilayaPickerSheet> createState() => _WilayaPickerSheetState();
}

class _WilayaPickerSheetState extends State<_WilayaPickerSheet> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final q = query.trim().toLowerCase();
    final wilayas = WilayasData.allWilayas
        .where((w) => w.num > 0)
        .where((w) =>
            q.isEmpty ||
            w.name.toLowerCase().contains(q) ||
            w.nameAr.contains(q) ||
            w.num.toString() == q)
        .toList();

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(
          children: [
            SizedBox(height: 10.h),
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: MainColors.disableColor(context),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
              child: Text(StringsAssetsConstants.chooseWilaya,
                  style: TextStyles.labelMedium(context)),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: TextField(
                autofocus: false,
                onChanged: (v) => setState(() => query = v),
                decoration: InputDecoration(
                  hintText: StringsAssetsConstants.searchWilaya,
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
            ),
            SizedBox(height: 8.h),
            Expanded(
              child: ListView.builder(
                itemCount: wilayas.length,
                itemBuilder: (context, index) {
                  final w = wilayas[index];
                  return ListTile(
                    minVerticalPadding: 12.h,
                    leading: CircleAvatar(
                      backgroundColor: MainColors.accentSoftColor,
                      foregroundColor: MainColors.onAccentColor,
                      child: Text(w.num.toString().padLeft(2, '0'),
                          style: TextStyles.bodySmall(context).copyWith(
                              color: MainColors.onAccentColor,
                              fontWeight: FontWeight.w700)),
                    ),
                    title: Text(wilayaDisplayName(w),
                        style: TextStyles.bodyLarge(context)),
                    onTap: () => Navigator.of(context).pop(w),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
