import 'package:cars/app/core/constants/images_assets_constants.dart';
import 'package:cars/app/core/constants/strings_assets_constants.dart';
import 'package:cars/app/core/styles/colors.dart';
import 'package:cars/app/core/styles/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:cars/app/core/utils/translation_util.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';

class LanguageBottomSheet extends StatelessWidget {
  const LanguageBottomSheet({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.0.w),
      decoration: BoxDecoration(
        color: MainColors.backgroundColor(context),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.0.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            StringsAssetsConstants.selectLanguage,
            style: TextStyles.labelMedium(context),
          ),
          SizedBox(height: 16.h),
          _buildLanguageOption(
            context: context,
            language: 'English',
            code: 'en',
            onTap: () {
              Navigator.of(context).pop(); // close first, then rebuild
              TranslationUtil.changeLang(lang: TranslationLanguages.english);
            },
            image: ImagesAssetsConstants.enLangIcon,
          ),
          _buildLanguageOption(
            context: context,
            language: 'العربية',
            code: 'ar',
            onTap: () {
              Navigator.of(context).pop(); // close first, then rebuild
              TranslationUtil.changeLang(lang: TranslationLanguages.arabic);
            },
            image: ImagesAssetsConstants.arLangIcon,
          ),
          _buildLanguageOption(
            context: context,
            language: 'Français',
            code: 'fr',
            onTap: () {
              Navigator.of(context).pop(); // close first, then rebuild
              TranslationUtil.changeLang(lang: TranslationLanguages.french);
            },
            image: ImagesAssetsConstants.frLangIcon,
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageOption({
    required BuildContext context,
    required String language,
    required String code,
    required VoidCallback onTap,
    required String image,
  }) {
    final isSelected = TranslationUtil.currentLang == Locale(code);

    return ListTile(
      selectedColor: MainColors.primaryColor,
      selected: isSelected,
      leading: Container(
        width: 50.w,
        height: 50.w,
        padding: EdgeInsets.all(6.w),
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4.r,
              offset: Offset(0, 2.h),
            ),
          ],
          gradient: isSelected
              ? MainColors.primaryGradientColor
              : LinearGradient(
                  colors: [
                    MainColors.inputColor(context)!,
                    MainColors.shadowColor(context)!,
                  ],
                ),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Container(
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            image:
                DecorationImage(image: AssetImage(image), fit: BoxFit.contain),
          ),
        ),
      ),
      title: Text(
        language,
        style: TextStyles.bodyLarge(context).copyWith(
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected
              ? MainColors.primaryColor
              : MainColors.textColor(context),
        ),
      ),
      onTap: onTap,
      trailing: Icon(
        isSelected ? Icons.check_circle_rounded : Icons.arrow_forward_ios,
        size: isSelected ? 22.sp : 16.sp,
        color: isSelected
            ? MainColors.accentColor
            : MainColors.disableColor(context),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 8.w),
    );
  }
}
