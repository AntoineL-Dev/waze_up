import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/location_service.dart';
import '../services/maps_service.dart';
import '../services/storage_service.dart';
import '../utils/app_colors.dart';
import '../widgets/address_autocomplete_field.dart';

class AddressSetupScreen extends StatefulWidget {
  const AddressSetupScreen({super.key});

  @override
  State<AddressSetupScreen> createState() => _AddressSetupScreenState();
}

class _AddressSetupScreenState extends State<AddressSetupScreen> {
  final StorageService _storageService = StorageService();
  final MapsService _mapsService = MapsService();
  final LocationService _locationService = LocationService();
  late final TextEditingController _homeController;
  late final TextEditingController _workController;
  int _stepIndex = 0;

  @override
  void initState() {
    super.initState();
    _homeController =
        TextEditingController(text: _storageService.getHomeAddress());
    _workController =
        TextEditingController(text: _storageService.getWorkAddress());
  }

  @override
  void dispose() {
    _homeController.dispose();
    _workController.dispose();
    super.dispose();
  }

  Future<void> _handleNext() async {
    FocusScope.of(context).unfocus();
    if (_stepIndex == 0) {
      await _storageService.saveHomeAddress(_homeController.text.trim());
      setState(() => _stepIndex = 1);
      return;
    }

    await _storageService.saveWorkAddress(_workController.text.trim());
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  void _handleSkip() {
    FocusScope.of(context).unfocus();
    if (_stepIndex == 0) {
      setState(() => _stepIndex = 1);
    } else {
      Navigator.of(context).pop(true);
    }
  }

  void _handleBack() {
    FocusScope.of(context).unfocus();
    if (_stepIndex == 0) {
      Navigator.of(context).pop(false);
    } else {
      setState(() => _stepIndex = 0);
    }
  }

  Future<void> _geolocateHome() async {
    FocusScope.of(context).unfocus();
    final position = await _locationService.getCurrentPosition();
    if (position == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Impossible d\'obtenir votre position. Vérifiez vos autorisations.',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final address = await _mapsService.getAddressFromCoordinates(
        position.latitude, position.longitude);
    if (!mounted) return;
    if (address == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Adresse introuvable pour cette position.',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() {
      _homeController.text = address;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isHomeStep = _stepIndex == 0;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: Text(
          'Configurer mes adresses',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: _handleBack,
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isHomeStep ? 'Adresse domicile' : 'Adresse travail',
                          style: GoogleFonts.poppins(
                            color: AppColors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isHomeStep
                              ? 'Renseignez l\'adresse de départ pour vos trajets.'
                              : 'Indiquez l\'adresse d\'arrivée à rejoindre.',
                          style: GoogleFonts.poppins(
                            color: AppColors.white.withOpacity(0.75),
                          ),
                        ),
                        const SizedBox(height: 32),
                        if (isHomeStep)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: _geolocateHome,
                              icon: const Icon(Icons.my_location,
                                  color: AppColors.accentSoft),
                              label: Text(
                                'Me géolocaliser',
                                style: GoogleFonts.poppins(
                                    color: AppColors.accentSoft),
                              ),
                            ),
                          ),
                        AddressAutocompleteField(
                          controller:
                              isHomeStep ? _homeController : _workController,
                          mapsService: _mapsService,
                          labelText: 'Adresse',
                          hintText: '12 rue de la Paix, Paris',
                          autofocus: true,
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: _handleSkip,
                      child: Text(
                        'Plus tard',
                        style: GoogleFonts.poppins(color: AppColors.accentSoft),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: _handleNext,
                      child: Text(isHomeStep ? 'Suivant' : 'Terminer'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
