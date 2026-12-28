import 'package:material_ui/material_ui.dart';
import '../models/user.dart';
import '../theme/app_colors.dart';
import 'create_recipe_screen.dart';
import 'guest_gate_view.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'saved_screen.dart';
import 'my_recipes_screen.dart';

class MainShell extends StatefulWidget {
  final bool isGuest;
  final User? user;

  const MainShell({super.key, this.isGuest = false, this.user});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0; 
  late User? _user; 
  @override
  void initState() {
    super.initState();
    _user = widget.user;
  }

  Widget _buildBody() {
    if (_index == 0) {
        return HomeScreen(
        isGuest: widget.isGuest,
        userId: _user?.id,
        user: _user,
      );
    }

    if (widget.isGuest) {
      return GuestGateView(onBack: () => setState(() => _index = 0));
    }

    final user = _user;
    if (user != null) {
        if (_index == 1) {
        return MyRecipesScreen(
          userId: user.id,
          embedded: true,
          onCreate: () => setState(() => _index = 2),
        );
      }
      if (_index == 2) {
          return CreateRecipeScreen(
          userId: user.id,
          onSaved: () => setState(() => _index = 0),
        );
      }
      if (_index == 3) {
        return SavedScreen(user: user);
      }
      if (_index == 4) {
        return ProfileScreen(
          user: user,
          onOpenSaved: () => setState(() => _index = 3),
          onOpenCreate: () => setState(() => _index = 2),
          onUserChanged: (updated) => setState(() => _user = updated),
        );
      }
    }

    return Center(
      child: Text(
        'Цей екран ми зробимо пізніше',
        style: TextStyle(color: AppColors.subtitleBrown),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.background,
        selectedItemColor: AppColors.primaryBrown,
        unselectedItemColor: AppColors.subtitleBrown,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Головна'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book_outlined), label: 'Мої рецепти'),
          BottomNavigationBarItem(icon: Icon(Icons.add), label: 'Створити'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark_border), label: 'Збережене'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Профіль'),
        ],
      ),
    );
  }
}