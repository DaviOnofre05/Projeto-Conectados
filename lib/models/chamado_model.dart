import 'package:flutter/material.dart';

class ChamadoModel extends StatelessWidget {
  final double? borderSize;
  final Color? borderColor;
  final BorderRadius borderRadius;
  final Color backgroudColor;
  final Widget child;
  final bool hasBorder;

  const ChamadoModel({
    super.key,
    this.borderSize,
    this.borderColor,
    required this.borderRadius,
    required this.backgroudColor,
    required this.child,
    required this.hasBorder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: hasBorder
            ? Border(
                bottom: BorderSide(width: borderSize!, color: borderColor!),
                left: BorderSide(width: borderSize!, color: borderColor!),
                right: BorderSide(width: borderSize!, color: borderColor!),
                top: BorderSide(width: borderSize!, color: borderColor!),
              )
            : null,
        borderRadius: borderRadius,
        color: backgroudColor,
      ),
      child: child,
    );
  }
}
