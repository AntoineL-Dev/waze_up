import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/morning_action.dart';
import '../utils/app_colors.dart';
import '../widgets/action_editor_dialog.dart';

class AddActionScreen extends StatefulWidget {
  final MorningAction? actionToEdit;

  const AddActionScreen({Key? key, this.actionToEdit}) : super(key: key);

  @override
  _AddActionScreenState createState() => _AddActionScreenState();
}

class _AddActionScreenState extends State<AddActionScreen> {
  // Liste des actions pré-définies avec icônes et noms
  final List<MorningAction> _predefinedActions = [
    MorningAction(
        name: 'Prendre une douche',
        durationInMinutes: 15,
        iconDataMap: {
          'codePoint': Icons.shower.codePoint,
          'fontFamily': 'MaterialIcons'
        }),
    MorningAction(
        name: 'Se brosser les dents',
        durationInMinutes: 3,
        iconDataMap: {
          'codePoint': FontAwesomeIcons.tooth.codePoint,
          'fontFamily': FontAwesomeIcons.tooth.fontFamily,
          'fontPackage': FontAwesomeIcons.tooth.fontPackage,
        }),
    MorningAction(name: 'Petit-déjeuner', durationInMinutes: 20, iconDataMap: {
      'codePoint': Icons.coffee.codePoint,
      'fontFamily': 'MaterialIcons'
    }),
    MorningAction(name: 'S\'habiller', durationInMinutes: 10, iconDataMap: {
      'codePoint': FontAwesomeIcons.tshirt.codePoint,
      'fontFamily': FontAwesomeIcons.tshirt.fontFamily,
      'fontPackage': FontAwesomeIcons.tshirt.fontPackage,
    }),
    MorningAction(name: 'Se coiffer', durationInMinutes: 5, iconDataMap: {
      'codePoint': Icons.cut.codePoint,
      'fontFamily': 'MaterialIcons'
    }),
    MorningAction(name: 'Faire le lit', durationInMinutes: 5, iconDataMap: {
      'codePoint': Icons.bed.codePoint,
      'fontFamily': 'MaterialIcons'
    }),
    MorningAction(name: 'Méditer', durationInMinutes: 10, iconDataMap: {
      'codePoint': Icons.self_improvement.codePoint,
      'fontFamily': 'MaterialIcons'
    }),
    MorningAction(name: 'Faire du sport', durationInMinutes: 30, iconDataMap: {
      'codePoint': Icons.fitness_center.codePoint,
      'fontFamily': 'MaterialIcons'
    }),
    MorningAction(name: 'Lire les infos', durationInMinutes: 15, iconDataMap: {
      'codePoint': Icons.newspaper.codePoint,
      'fontFamily': 'MaterialIcons'
    }),
  ];

  final List<LinearGradient> _cardGradients = const [
    AppColors.heroCardGradient,
    AppColors.accentCardGradient,
    AppColors.calmCardGradient,
  ];

  @override
  void initState() {
    super.initState();
    if (widget.actionToEdit != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showActionDialog(
          actionToEdit: widget.actionToEdit,
          headerGradient: _resolveGradientForAction(widget.actionToEdit),
        );
      });
    }
  }

  LinearGradient? _resolveGradientForAction(MorningAction? action) {
    if (action == null) return null;
    final codePoint = action.iconDataMap?['codePoint'];
    if (codePoint == null) return null;
    final index = _predefinedActions.indexWhere((predefined) {
      final predefinedMap = predefined.iconDataMap;
      final predefinedCodePoint = predefinedMap?['codePoint'];
      return predefined.name == action.name &&
          predefined.durationInMinutes == action.durationInMinutes &&
          predefinedCodePoint == codePoint;
    });
    if (index < 0) return null;
    return _cardGradients[index % _cardGradients.length];
  }

  Future<void> _showActionDialog({
    MorningAction? actionToEdit,
    LinearGradient? headerGradient,
  }) async {
    final result = await showActionEditorDialog(
      context: context,
      initialAction: actionToEdit,
      headerGradient: headerGradient ?? _resolveGradientForAction(actionToEdit),
    );
    if (result != null) {
      Navigator.of(context).pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.backgroundGradient,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        extendBody: true,
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          title: Text('Ajouter une action',
              style: GoogleFonts.poppins(
                  color: AppColors.white, fontWeight: FontWeight.w700)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Actions pré-définies',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentSoft,
                  ),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.maxWidth > 700 ? 4 : 3;
                    final childAspectRatio =
                        constraints.maxWidth > 700 ? 0.9 : 0.8;
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: childAspectRatio,
                      ),
                      itemCount: _predefinedActions.length,
                      itemBuilder: (context, index) {
                        final action = _predefinedActions[index];
                        return _buildPredefinedActionCard(action, index);
                      },
                    );
                  },
                ),
                const SizedBox(height: 32),
                Text(
                  'Créer une action personnalisée',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentSoft,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => _showActionDialog(),
                  icon: const Icon(Icons.add, color: AppColors.white),
                  label: Text(
                    'Ajouter une action personnalisée',
                    style: GoogleFonts.poppins(
                        color: AppColors.white, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIntroChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.white, size: 18),
          const SizedBox(width: 6),
          Text(label,
              style: GoogleFonts.poppins(
                  color: AppColors.white, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  // Widget pour construire une carte d'action pré-définie
  Widget _buildPredefinedActionCard(MorningAction action, int index) {
    final gradient = _cardGradients[index % _cardGradients.length];

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        splashColor: Colors.white24,
        onTap: () => _showActionDialog(
          actionToEdit: action,
          headerGradient: gradient,
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 16,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.18),
                  shape: BoxShape.circle,
                ),
                child: (action.icon.fontFamily == 'FontAwesomeSolid' ||
                        action.icon.fontFamily == 'FontAwesomeBrands')
                    ? FaIcon(action.icon, size: 26, color: AppColors.white)
                    : Icon(action.icon, size: 26, color: AppColors.white),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  action.name,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                      color: AppColors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${action.durationInMinutes} min',
                style: GoogleFonts.poppins(
                    color: AppColors.white.withOpacity(0.8), fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
