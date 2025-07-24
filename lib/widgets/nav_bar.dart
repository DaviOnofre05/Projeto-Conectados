import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sliding_clipped_nav_bar/sliding_clipped_nav_bar.dart';

class NavBar extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const NavBar({super.key, required this.navigationShell});

  @override
  State<NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> {
  int selectedIndex = 0;

  void _goToBranch(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: widget.navigationShell,
      ),
      //      floatingActionButton: FloatingActionButton(onPressed: () {}),
      bottomNavigationBar: SlidingClippedNavBar(
        barItems: [
          BarItem(title: "Manutenções", icon: Icons.build),
          BarItem(title: "Configurações", icon: Icons.settings),
        ],
        selectedIndex: selectedIndex,
        onButtonPressed: (index) {
          setState(() {
            selectedIndex = index;
          });
          _goToBranch(selectedIndex);
        },
        backgroundColor: Colors.white,
        activeColor: Colors.black,
        iconSize: 30,
      ),
    );
  }
}
