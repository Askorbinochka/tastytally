import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

class RecipeImage extends StatelessWidget {
  final String? path;

  const RecipeImage({super.key, this.path});

  Widget _placeholder() {
    return Container(
      color: AppColors.selectedCard,
      child: Center(
        child: Icon(Icons.restaurant_menu, color: AppColors.hint, size: 36),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = path;
    if (p == null || p.isEmpty) return _placeholder();

    // 
    final image = p.startsWith('assets/')
        ? Image.asset(
            p,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stack) => _placeholder(),
          )
        : Image.file(
            File(p),
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stack) => _placeholder(),
          );

    return image;
  }
}