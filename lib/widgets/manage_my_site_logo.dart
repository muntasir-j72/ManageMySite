import 'package:flutter/material.dart';

class ManageMySiteLogo extends StatelessWidget {
  const ManageMySiteLogo({
    super.key,
    required this.size,
    this.semanticLabel = 'ManageMySite logo',
  });

  final double size;
  final String semanticLabel;

  static const String assetPath =
      'lib/assets/images/manage_my_site_logo.png';

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      semanticLabel: semanticLabel,
    );
  }
}
