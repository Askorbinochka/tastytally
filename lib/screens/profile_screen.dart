import 'package:material_ui/material_ui.dart';
import '../database/recipe_repository.dart';
import '../database/session.dart';
import '../models/user.dart';
import '../theme/app_colors.dart';
import '../widgets/user_avatar.dart';
import 'edit_profile_screen.dart';
import 'style_selection_screen.dart';
import 'my_recipes_screen.dart';

class ProfileScreen extends StatefulWidget {
  final User user;
  final VoidCallback onOpenSaved; // перейти на вкладку "Збережене"
    final VoidCallback onOpenCreate; // перейти на вкладку "Створити"
  final void Function(User) onUserChanged; // профіль змінився

  const ProfileScreen({
    super.key,
    required this.user,
    required this.onOpenSaved,
    required this.onOpenCreate,
    required this.onUserChanged,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _created = 0;
  int _saved = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = RecipeRepository.instance;
    final created = await repo.countCreated(widget.user.id);
    final saved = await repo.countSaved(widget.user.id);
    if (!mounted) return;
    setState(() {
      _created = created;
      _saved = saved;
    });
  }

  Future<void> _editProfile() async {
    final updated = await Navigator.push<User>(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(user: widget.user),
      ),
    );
    if (updated == null || !mounted) return;
    widget.onUserChanged(updated);
  }

    Future<void> _openMyRecipes() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MyRecipesScreen(
          userId: widget.user.id,
          onCreate: widget.onOpenCreate,
        ),
      ),
    );
    _load(); 
  }
  Future<void> _logout() async {
    await Session.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const StyleSelectionScreen()),
      (route) => false,
    );
  }

    void _showAbout() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.background,
        title: const Text('TastyTally'),
        content: const Text(
          'Версія 1.0\n\n'
          'Книга рецептів із приготуванням крок за кроком.\n'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Гаразд'),
          ),
        ],
      ),
    );
  }

  void _soon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Скоро зʼявиться')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final bio = user.bio;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          const SizedBox(height: 16),
          Text(
            'Профіль',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryBrown,
            ),
          ),
          const SizedBox(height: 24),

          Center(
            child: UserAvatar(
              name: user.name,
              path: user.avatarPath,
              radius: 48,
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              user.name,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryBrown,
              ),
            ),
          ),
          if (bio != null && bio.isNotEmpty) ...[
            const SizedBox(height: 6),
            Center(
              child: Text(
                bio,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.subtitleBrown),
              ),
            ),
          ],
          const SizedBox(height: 4),
          Center(
            child: Text(
              user.email,
              style: TextStyle(fontSize: 12, color: AppColors.hint),
            ),
          ),
          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'МОЇ РЕЦЕПТИ',
                  value: '$_created',
                  caption: 'Створено',
                  onTap: _openMyRecipes,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'ЗБЕРЕЖЕНІ',
                  value: '$_saved',
                  caption: 'Переглянути',
                  onTap: widget.onOpenSaved,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

                    Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              children: [
                _MenuRow(
                  icon: Icons.person_outline,
                  title: 'Редагувати профіль',
                  onTap: _editProfile,
                ),
                Divider(height: 1, color: AppColors.cardBorder),
                _MenuRow(
                  icon: Icons.info_outline,
                  title: 'Про програму',
                  onTap: _showAbout,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          Center(
            child: TextButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text('Вийти', style: TextStyle(color: Colors.red)),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String caption;
  final VoidCallback? onTap;

  const _StatCard({
    required this.label,
    required this.value,
    required this.caption,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 1,
                color: AppColors.subtitleBrown,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryBrown,
                  ),
                ),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    caption,
                    style: TextStyle(
                      fontSize: 13,
                      color: onTap == null
                          ? AppColors.primaryBrown
                          : AppColors.button,
                      decoration:
                          onTap == null ? null : TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _MenuRow({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: AppColors.subtitleBrown),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(fontSize: 15, color: AppColors.primaryBrown),
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.hint),
          ],
        ),
      ),
    );
  }
}