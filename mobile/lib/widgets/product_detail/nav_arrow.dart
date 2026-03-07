import 'package:flutter/material.dart';

class NavArrow extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const NavArrow({super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black38,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            icon,
            color: onTap != null ? Colors.white : Colors.white30,
            size: 24,
          ),
        ),
      ),
    );
  }
}
