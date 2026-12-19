// ignore_for_file: library_prefixes, prefer_const_constructors

import 'package:flutter/material.dart';

class MainColors {
  static Color? backgroundColor(BuildContext context) =>
      Theme.of(context).extension<ColorsStyles>()?.backgroundColor;
  static Color? shadowColor(BuildContext context) =>
      Theme.of(context).extension<ColorsStyles>()?.shadowColor;
  static Color? textColor(BuildContext context) =>
      Theme.of(context).extension<ColorsStyles>()?.textColor;
  static Color? inputColor(BuildContext context) =>
      Theme.of(context).extension<ColorsStyles>()?.inputColor;
  static Color? disableColor(BuildContext context) =>
      Theme.of(context).extension<ColorsStyles>()?.disableColor;
  static Color? infoColor(BuildContext context) =>
      Theme.of(context).extension<ColorsStyles>()?.infoColor;
  static Color? errorColor(BuildContext context) =>
      Theme.of(context).extension<ColorsStyles>()?.errorColor;
  static Color? successColor(BuildContext context) =>
      Theme.of(context).extension<ColorsStyles>()?.successColor;
  static Color? warningColor(BuildContext context) =>
      Theme.of(context).extension<ColorsStyles>()?.warningColor;

  // Biyasa identity — "Night garage": deep navy + amber.
  static const Color primaryColor = Color(0xFF0E1B2C); // Navy
  static const Color accentColor = Color(0xFFF5A524); // Amber
  static const Color onAccentColor = Color(0xFF0E1B2C); // Text/icons on amber
  static const Color accentSoftColor = Color(0xFFFDF1DC); // Amber tint for chips/badges
  static const Color secondaryColor = accentColor;
  static const Color categoryColor = Color(0xFF5B6676); // Slate

  static const Color whiteColor = Colors.white;
  static const Color backgroundColorBottomSheet = Color(0xFFF6F5F2); // Ground
  static const Color logoutColor = Color(0xFFD93025); // Red
  static const Color transparentColor = Colors.transparent;

  static const Color blackColor = Color(0xFF0E1B2C); // Navy ink

  static const LinearGradient primaryGradientColor = LinearGradient(
    colors: [Color(0xFF0E1B2C), Color(0xFF1F3550)],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    stops: [0.2, 0.9],
  );

  static const LinearGradient acceptGradientColor = LinearGradient(
    colors: [Color(0xFF1E8E4E), Color(0xFF4CAF7A)],
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    stops: [0.2, 0.9],
  );
}

class LightColors {
  static const Color backgroundColor = Color(0xFFF6F5F2); // Ground (warm off-white)
  static const Color shadowColor = Color(0xFFE4E2DC); // Warm line grey
  static const Color textColor = Color(0xFF0E1B2C); // Navy ink
  static const Color inputColor = Color(0xFFEFEEEA); // Input fill
  static const Color disableColor = Color(0xFF8A93A0); // Muted slate
  static const Color infoColor = Color(0xFF2F6FB5); // Info blue
  static const Color errorColor = Color(0xFFD93025); // Red
  static const Color warningColor = Color(0xFFF5A524); // Amber
  static const Color successColor = Color(0xFF1E8E4E); // Green
}

class DarkColors {
  static const Color backgroundColor = Color(0xFF0B1522); // Night navy
  static const Color shadowColor = Color(0xFF1F2C40); // Navy line
  static const Color textColor = Color(0xFFECEEF1); // Off-white
  static const Color inputColor = Color(0xFF16233A); // Input fill
  static const Color disableColor = Color(0xFF6B7686); // Muted slate
  static const Color infoColor = Color(0xFF8AB4F8); // Soft blue
  static const Color errorColor = Color(0xFFF28B82); // Soft red
  static const Color warningColor = Color(0xFFFFC566); // Soft amber
  static const Color successColor = Color(0xFF6FCF97); // Soft green
}

@immutable
class ColorsStyles extends ThemeExtension<ColorsStyles> {
  const ColorsStyles({
    required this.backgroundColor,
    required this.disableColor,
    required this.textColor,
    required this.infoColor,
    required this.errorColor,
    required this.warningColor,
    required this.successColor,
    required this.shadowColor,
    required this.inputColor,
    // required this.fullLogo,
    // required this.iconLogo,
  });

  final Color? backgroundColor;
  final Color? disableColor;
  final Color? textColor;
  final Color? infoColor;
  final Color? errorColor;
  final Color? warningColor;
  final Color? successColor;
  final Color? shadowColor;
  final Color? inputColor;
  // final String? fullLogo;
  //final String? iconLogo;

  @override
  ColorsStyles copyWith({
    Color? backgroundColor,
    Color? disableColor,
    Color? textColor,
    Color? infoColor,
    Color? warningColor,
    Color? errorColor,
    Color? successColor,
    Color? shadowColor,
    Color? inputColor,
    Color? unSelectedColor,
    Color? cardColor,
    String? logo,
  }) {
    return ColorsStyles(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      disableColor: disableColor ?? this.disableColor,
      textColor: textColor ?? this.textColor,
      infoColor: infoColor ?? this.infoColor,
      warningColor: warningColor ?? this.warningColor,
      errorColor: errorColor ?? this.errorColor,
      successColor: successColor ?? this.successColor,
      inputColor: inputColor ?? this.inputColor,
      shadowColor: shadowColor ?? this.shadowColor,
      //fullLogo: fullLogo ?? fullLogo,
      // iconLogo: iconLogo ?? iconLogo,
    );
  }

  @override
  ColorsStyles lerp(ThemeExtension<ColorsStyles>? other, double t) {
    if (other is! ColorsStyles) {
      return this;
    }
    return ColorsStyles(
      backgroundColor: Color.lerp(backgroundColor, other.backgroundColor, t),
      disableColor: Color.lerp(disableColor, other.disableColor, t),
      textColor: Color.lerp(textColor, other.textColor, t),
      infoColor: Color.lerp(infoColor, other.infoColor, t),
      warningColor: Color.lerp(warningColor, other.warningColor, t),
      errorColor: Color.lerp(errorColor, other.errorColor, t),
      successColor: Color.lerp(successColor, other.successColor, t),
      inputColor: Color.lerp(inputColor, other.inputColor, t),
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t),
      //fullLogo: fullLogo,
      //iconLogo: iconLogo,
    );
  }
}
