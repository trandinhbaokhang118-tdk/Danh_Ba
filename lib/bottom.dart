import 'package:flutter/material.dart';

class AppBottomNavigationBar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;

  const AppBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<AppBottomNavigationBar> createState() => _AppBottomNavigationBarState();
}

class _AppBottomNavigationBarState extends State<AppBottomNavigationBar> {
  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      backgroundColor: const Color.fromARGB(221, 47, 47, 47),
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color.fromARGB(255, 35, 130, 207),
      unselectedItemColor: Colors.white,
      currentIndex: widget.currentIndex,
      onTap: widget.onTap,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.star), label: 'Mục ưa thích'),
        BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Gần đây'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Danh bạ'),
        BottomNavigationBarItem(icon: Icon(Icons.dialpad), label: 'Bàn phím'),
      ],
    );
  }
}