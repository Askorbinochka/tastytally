import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

class UserAvatar extends StatelessWidget {
  final String name;
  final String? path;
  final double radius;

  const UserAvatar({
    super.key,
    required this.name,
    this.path,
    this.radius = 44,
  });

  @override
  Widget build(BuildContext context) {
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();

    final letter = Center(
      child: Text(
        initial,
        style: TextStyle(
          fontSize: radius * 0.8,
          fontWeight: FontWeight.bold,
          color: AppColors.primaryBrown,
        ),
      ),
    );

    final p = path;
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.selectedCard,
      child: ClipOval(
        child: SizedBox(
          width: radius * 2,
          height: radius * 2,
          child: (p == null || p.isEmpty)
              ? letter
              : Image.file(
                  File(p),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) => letter,
                ),
        ),
      ),
    );
  }
}