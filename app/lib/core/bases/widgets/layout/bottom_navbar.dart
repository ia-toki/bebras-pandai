import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

Future<void> showGuestLoginModal(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Mode Tamu',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Dalam Mode Tamu, kamu bisa mengakses menu Materi. '
              'Masuk ke akun untuk menggunakan fitur lain.',
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                context.go('/login');
              },
              child: const Text('Masuk ke akun'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                context.push('/policy');
              },
              child: const Text('Kebijakan Privasi'),
            ),
          ],
        ),
      ),
    ),
  );
}

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({
    required this.currentIndex,
    this.isGuest = false,
    super.key,
  });

  final int currentIndex;
  final bool isGuest;

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  void _onTap(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go(widget.isGuest ? '/material?guest=true' : '/material');
        break;
      case 1:
        context.go(widget.isGuest ? '/setting?guest=true' : '/setting');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {

    // Custom method to build IconButton with color change based on selection
    Widget buildIconButton(IconData icon, String label, int index) {
      return SizedBox.fromSize(
        size: const Size(80, 56),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              _onTap(index, context);
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                FaIcon(
                  icon,
                  color: widget.currentIndex == index
                      ? const Color(0xFF1BB8E1) : const Color(0xFF666666),
                ),
                const SizedBox(
                  height: 5,
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: widget.currentIndex == index
                        ? const Color(0xFF1BB8E1) : const Color(0xFF666666),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 30,
          sigmaY: 30,
        ),
        child: SizedBox(
          height: 60,
          child: BottomAppBar(
            elevation: 2,
            shape: const CircularNotchedRectangle(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                buildIconButton(FontAwesomeIcons.fileLines, 'Materi', 0),
                Container(
                  margin: const EdgeInsets.only(
                    bottom: 9,
                  ),
                  alignment: Alignment.bottomCenter,
                  child: Text(
                    'Latihan',
                    style: TextStyle(
                      fontSize: 11,
                      color: widget.currentIndex == 2
                          ? const Color(0xFF1BB8E1) : const Color(0xFF666666),
                    ),
                  ),
                ),
                buildIconButton(FontAwesomeIcons.gear, 'Pengaturan', 1),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
