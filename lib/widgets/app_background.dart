import 'dart:ui';
import 'package:flutter/material.dart';

class AppBackground extends StatelessWidget {
  final Widget child;
  final bool dark;

  const AppBackground({super.key, required this.child, this.dark = false});

  @override
  Widget build(BuildContext context) {
    final gradientColors = dark
        ? const [Color(0xFF07141C), Color(0xFF0B2633), Color(0xFF0F3B4D)]
        : const [Color(0xFFF2F6F8), Color(0xFFEAF9FF), Color(0xFFEFF4FF)];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -80,
            right: -60,
            child: _GlowOrb(
              size: 220,
              color: dark ? const Color(0xFF00C2FF) : const Color(0xFFB6FF3B),
            ),
          ),
          Positioned(
            bottom: -90,
            left: -60,
            child: _GlowOrb(
              size: 240,
              color: dark ? const Color(0xFFFF6B3D) : const Color(0xFF00C2FF),
            ),
          ),
          Positioned(
            top: 120,
            left: -30,
            child: _GlowOrb(
              size: 140,
              color: dark ? const Color(0xFFB6FF3B) : const Color(0xFFFF6B3D),
            ),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(color: Colors.transparent),
          ),
          child,
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withOpacity(0.35), color.withOpacity(0.0)],
        ),
      ),
    );
  }
}
