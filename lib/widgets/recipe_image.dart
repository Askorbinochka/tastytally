import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class RecipeImage extends StatelessWidget {
  final String? path;

  const RecipeImage({super.key, this.path});

  @override
  Widget build(BuildContext context) {
    if (path != null) {
      return Image.asset(
        path!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }
    return Container(
      color: AppColors.selectedCard,
      child: Center(
        child: Icon(Icons.restaurant_menu, color: AppColors.hint, size: 36),
      ),
    );
  }
}