import 'package:flutter/material.dart';
import '../../data/models/crew_role.dart';

/// Widget hiển thị badge vai trò của thuyền viên
class RoleBadgeWidget extends StatelessWidget {
  final CrewRole role;
  final double fontSize;

  const RoleBadgeWidget({super.key, required this.role, this.fontSize = 11});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: role.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: role.color.withOpacity(0.3), width: 1),
      ),
      child: Text(
        role.displayName,
        style: TextStyle(
          color: role.color,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
