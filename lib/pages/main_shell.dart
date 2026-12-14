import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart';
import '../providers/favorites_provider.dart';
import 'favorites_page.dart';
import 'home_page.dart';
import 'profile_page.dart';

/// Kerangka setelah login: 3 tab di NavigationBar bawah.
/// IndexedStack menjaga posisi scroll tiap tab saat berpindah tab.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.user});

  final UserModel user;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // Muat favorit milik akun ini dari SQLite.
    context.read<FavoritesProvider>().loadFor(widget.user.uid);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          const HomePage(),
          const FavoritesPage(),
          ProfilePage(user: widget.user),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_sharp),
            label: 'Katalog',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favorit',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
