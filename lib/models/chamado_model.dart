import 'package:flutter/material.dart';

class ChamadoModel extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;

  const ChamadoModel({
    super.key,
    required this.child,
    this.backgroundColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const .all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: .circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
