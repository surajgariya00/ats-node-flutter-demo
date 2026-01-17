import 'package:flutter/material.dart';

class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFF5F1EA),
                Color(0xFFE1F1EE),
                Color(0xFFF7F4FF),
              ],
            ),
          ),
        ),
        Positioned(
          top: -120,
          right: -80,
          child: _Halo(color: const Color(0xFF0D5C5A).withOpacity(0.14)),
        ),
        Positioned(
          bottom: -140,
          left: -60,
          child: _Halo(color: const Color(0xFFEE7A5C).withOpacity(0.16)),
        ),
        Positioned(
          top: 140,
          left: -40,
          child: _Halo(color: const Color(0xFF2B4C7E).withOpacity(0.12)),
        ),
        child,
      ],
    );
  }
}

class _Halo extends StatelessWidget {
  const _Halo({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      height: 220,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}
