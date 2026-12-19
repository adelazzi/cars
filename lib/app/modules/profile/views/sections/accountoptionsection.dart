import 'package:cars/app/core/constants/strings_assets_constants.dart';
import 'package:cars/app/core/styles/colors.dart';
import 'package:cars/app/core/styles/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';

class AccountOptionSection extends StatelessWidget {
  final VoidCallback onLanguage;
  final VoidCallback onAbout;
  final VoidCallback onLogout;

  const AccountOptionSection({
    Key? key,
    required this.onLanguage,
    required this.onAbout,
    required this.onLogout,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: MainColors.shadowColor(context)!),
      ),
      child: Column(
        children: [
          AccountOptionItem(
            icon: Iconsax.global,
            label: StringsAssetsConstants.language,
            onTap: onLanguage,
          ),
          Divider(height: 1, color: MainColors.shadowColor(context)),
          AccountOptionItem(
            icon: Iconsax.info_circle,
            label: StringsAssetsConstants.aboutApp,
            onTap: onAbout,
          ),
          Divider(height: 1, color: MainColors.shadowColor(context)),
          AccountOptionItem(
            icon: Iconsax.logout,
            label: StringsAssetsConstants.logout,
            onTap: onLogout,
            textColor: MainColors.errorColor(context),
          ),
        ],
      ),
    );
  }
}

class AccountOptionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? textColor;

  const AccountOptionItem({
    Key? key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.textColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: 56.h,
      leading: Icon(
        icon,
        color: textColor ?? MainColors.primaryColor,
        size: 22.sp,
      ),
      title: Text(
        label,
        style: TextStyles.bodyMedium(context).copyWith(
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: Icon(Icons.chevron_right,
          size: 22.sp, color: MainColors.disableColor(context)),
      onTap: onTap,
    );
  }
}
