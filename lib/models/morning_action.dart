import 'package:hive/hive.dart';
import 'package:flutter/material.dart';
part 'morning_action.g.dart'; // Fichier qui sera généré par build_runner

@HiveType(typeId: 0)
class MorningAction extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  int durationInMinutes; // Durée en minutes

  @HiveField(2)
  bool isEnabled;

  @HiveField(3)
  Map<String, dynamic>? iconDataMap; // Données de l'icône, sérialisées

  MorningAction({
    required this.name,
    required this.durationInMinutes,
    this.isEnabled = true,
    this.iconDataMap,
  });

  // Méthode utilitaire pour obtenir l'icône à partir des données sérialisées.
  IconData get icon {
    if (iconDataMap != null) {
      return IconData(
        iconDataMap!['codePoint'],
        fontFamily: iconDataMap!['fontFamily'],
        fontPackage: iconDataMap!['fontPackage'],
      );
    }
    // Icône par défaut si aucune n'est définie
    return Icons.check_circle_outline;
  }
}
