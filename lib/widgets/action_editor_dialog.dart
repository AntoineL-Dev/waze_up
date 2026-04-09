import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/morning_action.dart';
import '../screens/icon_selection_screen.dart';
import '../utils/app_colors.dart';

/// Ouvre une boîte de dialogue pour ajouter ou modifier une action matinale.
Future<MorningAction?> showActionEditorDialog({
  required BuildContext context,
  MorningAction? initialAction,
  LinearGradient? headerGradient,
}) async {
  final isEditing = initialAction != null;
  final nameController = TextEditingController(text: initialAction?.name ?? '');
  final durationController = TextEditingController(
    text: initialAction?.durationInMinutes.toString() ?? '',
  );
  IconData? selectedIcon = initialAction?.icon;

  final result = await showDialog<MorningAction>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setStateSB) {
          final previewIcon = selectedIcon ?? Icons.auto_awesome;
          final resolvedGradient = headerGradient ??
              (isEditing
                  ? AppColors.accentCardGradient
                  : AppColors.heroCardGradient);

          InputDecoration buildInputDecoration({
            required String label,
            required IconData icon,
          }) {
            return InputDecoration(
              labelText: label,
              labelStyle: GoogleFonts.poppins(color: AppColors.accentSoft),
              prefixIcon: Icon(icon, color: AppColors.accentSoft),
              filled: true,
              fillColor: Colors.white.withOpacity(0.04),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: AppColors.pink, width: 1.4),
              ),
            );
          }

          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: SingleChildScrollView(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: Colors.white.withOpacity(0.06)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.45),
                        blurRadius: 30,
                        offset: const Offset(0, 28),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(26, 28, 26, 24),
                        decoration: BoxDecoration(
                          gradient: resolvedGradient,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(32),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.28),
                                shape: BoxShape.circle,
                              ),
                              child: (previewIcon.fontFamily ==
                                          'FontAwesomeSolid' ||
                                      previewIcon.fontFamily ==
                                          'FontAwesomeBrands')
                                  ? FaIcon(
                                      previewIcon,
                                      size: 34,
                                      color: AppColors.white,
                                    )
                                  : Icon(
                                      previewIcon,
                                      size: 34,
                                      color: AppColors.white,
                                    ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              isEditing
                                  ? 'Modifier une action'
                                  : 'Ajouter une action',
                              style: GoogleFonts.poppins(
                                color: AppColors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 22,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isEditing
                                  ? 'Ajustez les détails de votre routine.'
                                  : 'Personnalisez votre nouvelle étape matinale.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                color: Colors.white.withOpacity(0.78),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(28, 28, 28, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextField(
                              controller: nameController,
                              cursorColor: AppColors.pink,
                              style: GoogleFonts.poppins(
                                color: AppColors.white,
                              ),
                              decoration: buildInputDecoration(
                                label: 'Nom de l\'action',
                                icon: Icons.title,
                              ),
                              textCapitalization: TextCapitalization.sentences,
                              textInputAction: TextInputAction.done,
                              onTapOutside: (_) =>
                                  FocusScope.of(dialogContext).unfocus(),
                              onEditingComplete: () =>
                                  FocusScope.of(dialogContext).unfocus(),
                            ),
                            const SizedBox(height: 18),
                            TextField(
                              controller: durationController,
                              cursorColor: AppColors.pink,
                              style: GoogleFonts.poppins(
                                color: AppColors.white,
                              ),
                              decoration: buildInputDecoration(
                                label: 'Durée en minutes',
                                icon: Icons.timer_outlined,
                              ),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                signed: false,
                                decimal: false,
                              ),
                              textInputAction: TextInputAction.done,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              onTapOutside: (_) =>
                                  FocusScope.of(dialogContext).unfocus(),
                              onEditingComplete: () =>
                                  FocusScope.of(dialogContext).unfocus(),
                            ),
                            const SizedBox(height: 22),
                            Text(
                              'Icône',
                              style: GoogleFonts.poppins(
                                color: AppColors.accentSoft,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.surfaceHighlight,
                                foregroundColor: AppColors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                  horizontal: 20,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              onPressed: () async {
                                final result =
                                    await Navigator.of(dialogContext).push(
                                  MaterialPageRoute(
                                    builder: (ctx) => IconSelectionScreen(
                                      onIconSelected: (icon) {
                                        setStateSB(() {
                                          selectedIcon = icon;
                                        });
                                      },
                                    ),
                                  ),
                                );
                                if (result is IconData) {
                                  setStateSB(() {
                                    selectedIcon = result;
                                  });
                                }
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.22),
                                      shape: BoxShape.circle,
                                    ),
                                    child: (previewIcon.fontFamily ==
                                                'FontAwesomeSolid' ||
                                            previewIcon.fontFamily ==
                                                'FontAwesomeBrands')
                                        ? FaIcon(
                                            previewIcon,
                                            size: 20,
                                            color: AppColors.white,
                                          )
                                        : Icon(
                                            previewIcon,
                                            size: 20,
                                            color: AppColors.white,
                                          ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Choisir une icône',
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(
                        height: 0,
                        color: Colors.white24,
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(22, 16, 22, 26),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.accentSoft,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  textStyle: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop(),
                                child: const Text('Annuler'),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.pink,
                                  foregroundColor: AppColors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  textStyle: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                onPressed: () {
                                  final name = nameController.text.trim();
                                  final duration = int.tryParse(
                                    durationController.text.trim(),
                                  );
                                  final icon =
                                      selectedIcon ?? Icons.auto_awesome;

                                  if (name.isNotEmpty &&
                                      duration != null &&
                                      duration > 0) {
                                    final action = MorningAction(
                                      name: name,
                                      durationInMinutes: duration,
                                      isEnabled:
                                          initialAction?.isEnabled ?? true,
                                      iconDataMap: {
                                        'codePoint': icon.codePoint,
                                        'fontFamily': icon.fontFamily,
                                        'fontPackage': icon.fontPackage,
                                      },
                                    );
                                    FocusScope.of(dialogContext).unfocus();
                                    Navigator.of(dialogContext).pop(action);
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Veuillez entrer un nom et une durée valide.',
                                          style: GoogleFonts.poppins(),
                                        ),
                                        backgroundColor: Colors.redAccent,
                                      ),
                                    );
                                  }
                                },
                                child:
                                    Text(isEditing ? 'Enregistrer' : 'Ajouter'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );

  return result;
}
