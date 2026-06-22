import 'package:flutter/material.dart';

/// Warm color tokens shared by the Romantic mobile experience.
class AppColors {
  AppColors._();

  // Preview tokens
  static const Color cream0 = Color(0xFFFFFDF9);
  static const Color cream1 = Color(0xFFFFF8EF);
  static const Color cream2 = Color(0xFFFFEFD9);
  static const Color card = Color(0xFFFFFEFA);
  static const Color line = Color(0xFFEFD6C8);
  static const Color line2 = Color(0xFFE4BCAE);
  static const Color text = Color(0xFF613C42);
  static const Color soft = Color(0xFF825B61);
  static const Color muted = Color(0xFFA98272);
  static const Color strawberry = Color(0xFFE95572);
  static const Color strawberryDeep = Color(0xFFC93455);
  static const Color strawberrySoft = Color(0xFFFFE3EA);
  static const Color peach = Color(0xFFFFC7AA);
  static const Color peachSoft = Color(0xFFFFE3D1);
  static const Color honey = Color(0xFFF5B84B);
  static const Color honeyDeep = Color(0xFF855A08);
  static const Color honeySoft = Color(0xFFFFF0C2);
  static const Color mint = Color(0xFF72C9AD);
  static const Color mintDeep = Color(0xFF2F755F);
  static const Color mintSoft = Color(0xFFDAF6ED);
  static const Color sky = Color(0xFF79B8F2);
  static const Color skyDeep = Color(0xFF3D74A7);
  static const Color skySoft = Color(0xFFDDECFF);
  static const Color lavender = Color(0xFFB69BE8);
  static const Color lavenderSoft = Color(0xFFEEE7FF);
  static const Color danger = Color(0xFFD94758);
  static const Color dangerDeep = Color(0xFFA6273A);
  static const Color dangerSoft = Color(0xFFFFE0E3);

  // Compatibility aliases retained for existing screens.
  static const Color primary = strawberry;
  static const Color primaryLight = Color(0xFFFF8FA3);
  static const Color primaryDark = strawberryDeep;
  static const Color secondary = peach;
  static const Color accent = honeyDeep;
  static const Color accentGold = honeyDeep;
  static const Color romanticRose = strawberryDeep;
  static const Color romanticPink = primaryLight;
  static const Color romanticPeach = peachSoft;
  static const Color romanticBlush = strawberrySoft;
  static const Color romanticMist = lavenderSoft;
  static const Color success = mintDeep;
  static const Color successLight = mintSoft;
  static const Color warning = honeyDeep;
  static const Color warningLight = honeySoft;
  static const Color dangerLight = dangerSoft;
  static const Color info = skyDeep;
  static const Color infoLight = skySoft;
  static const Color textPrimary = text;
  static const Color textSecondary = soft;
  static const Color textHint = soft;
  static const Color border = line;
  static const Color divider = line;
  static const Color background = cream0;
  static const Color surface = card;
  static const Color surfaceVariant = cream1;

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [cream1, cream0, cream2],
    stops: [0, 0.55, 1],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [strawberry, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient primarySoftGradient = backgroundGradient;

  static const LinearGradient accentGradient = LinearGradient(
    colors: [honey, peach],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warmGradient = primaryGradient;

  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: const Color(0xFF9A5848).withValues(alpha: 0.10),
      blurRadius: 18,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> get softShadowMd => [
    BoxShadow(
      color: const Color(0xFF9A5848).withValues(alpha: 0.14),
      blurRadius: 26,
      offset: const Offset(0, 12),
    ),
  ];

  static List<BoxShadow> primaryGlow(double opacity) => [
    BoxShadow(
      color: strawberry.withValues(alpha: opacity),
      blurRadius: 18,
      offset: const Offset(0, 7),
    ),
  ];
}
