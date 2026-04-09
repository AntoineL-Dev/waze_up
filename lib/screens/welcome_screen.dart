import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/storage_service.dart';
import '../utils/app_colors.dart';
import '../utils/onboarding_success_overlay.dart';
import 'address_setup_screen.dart';
import 'home_screen.dart';
import 'routine_composer_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  final StorageService _storageService = StorageService();
  int _currentPage = 0;

  final List<_OnboardingStep> _steps = const [
    _OnboardingStep(
      icon: Icons.auto_awesome,
      title: 'Bienvenue sur WazeUp',
      description:
          'Planifiez des matinées sereines : configurez vos adresses, personnalisez votre routine et laissez l\'app calculer l\'heure de réveil idéale.',
      buttonLabel: 'Suivant',
    ),
    _OnboardingStep(
      icon: Icons.place_outlined,
      title: 'Ajoutez vos adresses',
      description:
          'Renseignez vos adresses domicile et travail en quelques étapes pour estimer précisément votre trajet.',
      buttonLabel: 'Configurer mes adresses',
    ),
    _OnboardingStep(
      icon: Icons.self_improvement_outlined,
      title: 'Personnalisez votre routine',
      description:
          'Activez ou ajoutez vos actions matinales pour calculer la préparation nécessaire avant votre départ.',
      buttonLabel: 'Configurer ma routine',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _handlePrimaryAction() async {
    switch (_currentPage) {
      case 0:
        _goToPage(1);
        break;
      case 1:
        final completed = await Navigator.of(context).push<bool>(
          MaterialPageRoute(builder: (_) => const AddressSetupScreen()),
        );
        if (!mounted) return;
        if (completed == true) {
          _goToPage(2);
        }
        break;
      case 2:
        await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const RoutineComposerScreen()),
        );
        break;
    }
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _completeOnboarding() async {
    await _storageService.setOnboardingCompleted();
    if (!mounted) return;
    final navigator = Navigator.of(context);
    await OnboardingSuccessOverlay.play(
      context,
      navigate: () => navigator.pushAndRemoveUntil(
        PageRouteBuilder(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (_, __, ___) =>
              const HomeScreen(showWelcomeOverlay: true),
        ),
        (route) => false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _completeOnboarding,
                    child: Text(
                      'Passer',
                      style: GoogleFonts.poppins(color: AppColors.accentSoft),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _steps.length,
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                    },
                    itemBuilder: (context, index) {
                      final step = _steps[index];
                      return _OnboardingSlide(step: step);
                    },
                  ),
                ),
                const SizedBox(height: 24),
                _buildPageIndicators(),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _handlePrimaryAction,
                    child: Text(_steps[_currentPage].buttonLabel),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPageIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        _steps.length,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 6),
          width: _currentPage == index ? 28 : 10,
          height: 10,
          decoration: BoxDecoration(
            color: _currentPage == index
                ? AppColors.accentSoft
                : Colors.white.withOpacity(0.25),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.step});

  final _OnboardingStep step;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Icon(step.icon, color: AppColors.white, size: 48),
        ),
        const SizedBox(height: 32),
        Text(
          step.title,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            color: AppColors.white,
            fontSize: 26,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          step.description,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            color: AppColors.white.withOpacity(0.75),
            fontSize: 16,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _OnboardingStep {
  const _OnboardingStep({
    required this.icon,
    required this.title,
    required this.description,
    required this.buttonLabel,
  });

  final IconData icon;
  final String title;
  final String description;
  final String buttonLabel;
}
