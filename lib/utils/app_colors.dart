import 'package:flutter/material.dart';

// Fichier pour centraliser les couleurs de l'application, inspirées de Waze.
class AppColors {
  static const Color primary = Color.fromARGB(255, 45, 47, 97); // Bleu foncé principal
  static const Color accent = Color(0xFF82D4F9); // Bleu clair pour les accents
  static const Color background = Color(0xFFF0F3F8); // Fond clair
  static const Color darkBackground = Color(0xFF1E2041); // Fond pour la barre de nav
  static const Color white = Colors.white;
  static const Color grey = Colors.grey;
  static const Color pink = Color.fromARGB(255, 175, 48, 114); // Touche de rose pour certains éléments

  static const Color surface = Color(0xFF26284D); // Surfaces sombres adoucies
  static const Color surfaceHighlight = Color(0xFF3A3E73); // Surfaces interactivité
  static const Color accentSoft = Color(0xFF9EE8FF); // Accent secondaire lumineux

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [
      Color(0xFF151732),
      Color(0xFF1F2144),
      Color(0xFF2B2F63),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient heroCardGradient = LinearGradient(
    colors: [
      Color(0xFF2E3171),
      Color(0xFF393B8C),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentCardGradient = LinearGradient(
    colors: [
      pink,
      Color(0xFFFF9EC3),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient calmCardGradient = LinearGradient(
    colors: [
      Color(0xFF1F9AFF),
      Color(0xFF6EC9FF),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
