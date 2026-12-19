import 'package:cars/app/core/constants/strings_assets_constants.dart';
import 'package:cars/app/core/styles/colors.dart';
import 'package:cars/app/core/styles/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Section heading. The "See all" link only shows when [onpressed] is set.
class TitleSection extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onpressed;
  const TitleSection({
    Key? key,
    this.onpressed,
    required this.title,
    this.subtitle = '',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyles.labelMedium(context),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: TextStyles.bodySmall(context).copyWith(
                      color: MainColors.textColor(context)?.withOpacity(0.65),
                    ),
                  ),
              ],
            ),
          ),
          if (onpressed != null)
            TextButton(
              onPressed: onpressed,
              child: Text(
                StringsAssetsConstants.seeAll,
                style: TextStyles.bodyMedium(context).copyWith(
                  color: MainColors.primaryColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
