import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grow_stroberi/features/auth/presentation/bloc/auth_bloc.dart';

// Definisi Tab (tetap sama)
enum HomeTab {
  home,
  guides,
  reminders,
  troubleshoot,
}

class MainNavigationShell extends StatelessWidget {
  final Widget child;
  final HomeTab selectedTab;

  const MainNavigationShell({
    super.key,
    required this.child,
    required this.selectedTab,
  });

  static const List<String> tabRoutes = [
    '/home',
    '/home/guides',
    '/home/reminders',
    '/home/troubleshoot'
  ];

  int _getTabIndex(String location) {
    return tabRoutes.indexOf(location);
  }

  String _getAppBarTitle(HomeTab tab, String username) {
    switch (tab) {
      case HomeTab.home:
        return 'GrowStrawberry';
      case HomeTab.guides:
        return 'Roadmap Panduan';
      case HomeTab.reminders:
        return 'Pengingat Perawatan';
      case HomeTab.troubleshoot:
        return 'Panduan Masalah';
    }
  }

  // Ikon Stroberi sebagai asset
  Widget _buildStrawberryAssetIcon() {
    return Image.asset(
      'assets/images/tombol.png',
      height: 40,
      width: 40,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    final username = user?.username ?? 'Pengguna';
    final currentTab = selectedTab;

    final Color selectedColor = Colors.red.shade700;
    final Color unselectedColor = Colors.grey.shade600;

    return Scaffold(
      backgroundColor: const Color(0xFFFCF5F5),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,

        title: Text(
          _getAppBarTitle(currentTab, username),
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade800,
          ),
        ),

        actions: [
          // 🔥 PERBAIKAN: Mengganti context.go menjadi context.push
          IconButton(
            icon: Icon(
              Icons.person_outline,
              color: Colors.blue.shade600,
            ),
            onPressed: () {
              // ⭐ Menggunakan push agar tombol 'back' bekerja
              context.push('/profile');
            },
          )
        ],
      ),

      body: child,

      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        items: <BottomNavigationBarItem>[
          const BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Home',
          ),

          BottomNavigationBarItem(
            icon: _buildStrawberryAssetIcon(),
            label: 'Panduan',
          ),

          const BottomNavigationBarItem(
            icon: Icon(Icons.notifications_active_outlined),
            label: 'Pengingat',
          ),

          const BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Masalah',
          ),
        ],
        currentIndex: currentTab.index,
        selectedItemColor: selectedColor,
        unselectedItemColor: unselectedColor,
        unselectedLabelStyle: GoogleFonts.poppins(fontSize: 12),
        selectedLabelStyle: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        onTap: (index) {
          context.go(MainNavigationShell.tabRoutes[index]);
        },
      ),
    );
  }
}