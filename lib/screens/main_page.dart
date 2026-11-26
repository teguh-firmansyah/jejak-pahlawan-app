import 'package:flutter/material.dart';
import 'package:jejak_pahlawan/models/app_user.dart';
import 'package:jejak_pahlawan/screens/explore_page.dart';
import 'package:jejak_pahlawan/screens/koleksi_page.dart';
import 'package:jejak_pahlawan/screens/profil_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key, required this.user});

  final AppUser user;

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _index = 0;
  int _versiKoleksi = 0;

  void _bukaKoleksi() {
    setState(() {
      _index = 1;
      _versiKoleksi++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          ExplorePage(onLihatKoleksi: _bukaKoleksi),
          KoleksiPage(refreshSignal: _versiKoleksi),
          ProfilPage(user: widget.user),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) {
          setState(() {
            _index = i;
            if (i == 1) _versiKoleksi++;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.collections_bookmark_outlined),
            selectedIcon: Icon(Icons.collections_bookmark),
            label: 'Koleksi',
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
