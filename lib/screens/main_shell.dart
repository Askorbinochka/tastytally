import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import 'guest_gate_view.dart';
import 'home_screen.dart';
import '../models/user.dart';
import 'create_recipe_screen.dart';
import '../database/session.dart';
import 'style_selection_screen.dart';
import 'saved_screen.dart';

class MainShell extends StatefulWidget {
  final bool isGuest;
  final User? user;

  const MainShell({super.key, this.isGuest = false, this.user});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0; // номер активної вкладки

  Widget _buildBody() {
    if (_index == 0) {
      return HomeScreen(isGuest: widget.isGuest, userId: widget.user?.id);
    }
    if (widget.isGuest) {
      return GuestGateView(onBack: () => setState(() => _index = 0));
    }
        final user = widget.user;
    if (_index == 2 && user != null) {
      return CreateRecipeScreen(
        user: user,
        onSaved: () => setState(() => _index = 0),
      );
    }
    if (_index == 3 && user != null) {
      return SavedScreen(user: user);
    }
        return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Вітаємо, ${widget.user?.name ?? ''}!',
            style: TextStyle(color: AppColors.subtitleBrown, fontSize: 16),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () async {
              await Session.clear();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const StyleSelectionScreen(),
                ),
                (route) => false,
              );
            },
            child: const Text('Вийти'),
          ),
        ],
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
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month_outlined), label: 'Раціон'),
          BottomNavigationBarItem(icon: Icon(Icons.add), label: 'Створити'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark_border), label: 'Збережене'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Профіль'),
        ],
      ),
    );
  }
}