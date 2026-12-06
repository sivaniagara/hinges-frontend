import 'package:flutter/material.dart';

class GradientText extends StatelessWidget {
  final String title;
  final List<Color> colors;
  final double? fontSize;
  final TextAlign? textAlign;

  const GradientText({
    super.key,
    required this.title,
    required this.colors,
    this.fontSize,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (Rect bounds) {
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ).createShader(bounds);
      },
      blendMode: BlendMode.srcIn,
      child: Text(
        title,
        textAlign: textAlign,
        style: TextStyle(
          fontSize: fontSize ?? 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}