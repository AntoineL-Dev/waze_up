import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../models/morning_action.dart';
import '../services/storage_service.dart';
import '../utils/app_colors.dart';
import '../utils/onboarding_success_overlay.dart';
import '../widgets/action_editor_dialog.dart';
import 'home_screen.dart';

class RoutineComposerScreen extends StatefulWidget {
  const RoutineComposerScreen({super.key});

  @override
  State<RoutineComposerScreen> createState() => _RoutineComposerScreenState();
}

class _RoutineComposerScreenState extends State<RoutineComposerScreen> {
  final StorageService _storageService = StorageService();
  late List<MorningAction> _actions;
  final List<LinearGradient> _cardGradients = const [
    AppColors.heroCardGradient,
    AppColors.accentCardGradient,
    AppColors.calmCardGradient,
  ];

  final List<MorningAction> _predefinedActions = [
    MorningAction(
      name: 'Prendre une douche',
      durationInMinutes: 15,
      iconDataMap: {
        'codePoint': Icons.shower.codePoint,
        'fontFamily': 'MaterialIcons',
      },
    ),
    MorningAction(
      name: 'Se brosser les dents',
      durationInMinutes: 3,
      iconDataMap: {
        'codePoint': FontAwesomeIcons.tooth.codePoint,
        'fontFamily': FontAwesomeIcons.tooth.fontFamily,
        'fontPackage': FontAwesomeIcons.tooth.fontPackage,
      },
    ),
    MorningAction(
      name: 'Petit-déjeuner',
      durationInMinutes: 20,
      iconDataMap: {
        'codePoint': Icons.coffee.codePoint,
        'fontFamily': 'MaterialIcons',
      },
    ),
    MorningAction(
      name: 'S\'habiller',
      durationInMinutes: 10,
      iconDataMap: {
        'codePoint': FontAwesomeIcons.tshirt.codePoint,
        'fontFamily': FontAwesomeIcons.tshirt.fontFamily,
        'fontPackage': FontAwesomeIcons.tshirt.fontPackage,
      },
    ),
    MorningAction(
      name: 'Se coiffer',
      durationInMinutes: 5,
      iconDataMap: {
        'codePoint': Icons.cut.codePoint,
        'fontFamily': 'MaterialIcons',
      },
    ),
    MorningAction(
      name: 'Faire le lit',
      durationInMinutes: 5,
      iconDataMap: {
        'codePoint': Icons.bed.codePoint,
        'fontFamily': 'MaterialIcons',
      },
    ),
  ];

  @override
  void initState() {
    super.initState();
    _actions = List<MorningAction>.from(_storageService.getActions());
  }

  bool _isDuplicate(String name) {
    return _actions.any(
      (action) => action.name.toLowerCase() == name.toLowerCase(),
    );
  }

  Future<void> _addActionToRoutine(MorningAction action) async {
    if (_isDuplicate(action.name)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Cette action est déjà dans ta routine.',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.orangeAccent,
        ),
      );
      return;
    }

    setState(() {
      _actions.add(action);
    });
    await _storageService.saveActions(_actions);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Action ajoutée à ta routine.',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: AppColors.pink,
      ),
    );
  }

  Future<void> _handlePredefinedTap(MorningAction template, LinearGradient headerGradient) async {
    final result = await _showActionEditor(
      actionTemplate: template,
      headerGradient: headerGradient,
    );
    if (result != null) {
      await _addActionToRoutine(result);
    }
  }

  Future<void> _handleCreateCustom() async {
    final result = await _showActionEditor(
      headerGradient: AppColors.heroCardGradient,
    );
    if (result != null) {
      await _addActionToRoutine(result);
    }
  }

  Future<MorningAction?> _showActionEditor({
    MorningAction? actionTemplate,
    LinearGradient? headerGradient,
  }) {
    return showActionEditorDialog(
      context: context,
      initialAction: actionTemplate,
      headerGradient: headerGradient,
    );
  }

  Future<void> _finishSetup() async {
    await _storageService.saveActions(_actions);
    await _storageService.setOnboardingCompleted(true);
    if (!mounted) return;
    await OnboardingSuccessOverlay.play(
      context,
      navigate: () => Navigator.of(context).pushAndRemoveUntil(
        PageRouteBuilder(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (_, __, ___) => const HomeScreen(showWelcomeOverlay: true),
        ),
        (route) => false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.backgroundGradient,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(
            'Configurer ma routine',
            style: GoogleFonts.poppins(
              color: AppColors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: _buildBottomCTA(bottomInset),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24, 24, 24, bottomInset + 120),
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
                    final childAspectRatio = constraints.maxWidth > 700 ? 0.9 : 0.8;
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
                  onPressed: _handleCreateCustom,
                  icon: const Icon(Icons.add, color: AppColors.white),
                  label: Text(
                    'Ajouter une action personnalisée',
                    style: GoogleFonts.poppins(
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomCTA(double bottomInset) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24, bottomInset + 8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: AppColors.pink.withOpacity(0.35),
                blurRadius: 26,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _finishSetup,
              style: ElevatedButton.styleFrom(
                textStyle: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: const Text('Terminer'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPredefinedActionCard(MorningAction action, int index) {
    final gradient = _cardGradients[index % _cardGradients.length];

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        splashColor: Colors.white24,
        onTap: () => _handlePredefinedTap(action, gradient),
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
                child: (action.icon.fontFamily == 'FontAwesomeSolid' || action.icon.fontFamily == 'FontAwesomeBrands')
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
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${action.durationInMinutes} min',
                style: GoogleFonts.poppins(
                  color: AppColors.white.withOpacity(0.8),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
