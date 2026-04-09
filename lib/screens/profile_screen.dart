import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/morning_action.dart';
import '../services/location_service.dart';
import '../services/maps_service.dart';
import '../services/storage_service.dart';
import '../utils/app_colors.dart';
import '../widgets/action_editor_dialog.dart';
import '../widgets/address_autocomplete_field.dart';
import 'add_action_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final StorageService _storageService = StorageService();
  final MapsService _mapsService = MapsService();
  final LocationService _locationService = LocationService();
  late List<MorningAction> _actions;
  late TextEditingController _homeAddressController;
  late TextEditingController _workAddressController;
  late TextEditingController _newHomeAddressController;
  late TextEditingController _newWorkAddressController;
  bool _isLoading = true;
  final List<LinearGradient> _cardGradients = const [
    AppColors.heroCardGradient,
    AppColors.accentCardGradient,
    AppColors.calmCardGradient,
  ];
  bool _marginEnabled = false;
  int _marginMinutes = 0;
  bool _multipleAddressesEnabled = false;
  List<String> _homeAddresses = [];
  List<String> _workAddresses = [];
  String? _selectedHomeAddress;
  String? _selectedWorkAddress;
  Set<int> _daysOff = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final actions = _storageService.getActions();
    final homeAddress = _storageService.getHomeAddress();
    final workAddress = _storageService.getWorkAddress();
    final marginEnabled = _storageService.isMarginEnabled();
    final marginMinutes = _storageService.getMarginMinutes();
    final multipleEnabled = _storageService.isMultipleAddressesEnabled();
    final storedHomeAddresses = _storageService.getHomeAddresses();
    final storedWorkAddresses = _storageService.getWorkAddresses();
    final selectedHome = _storageService.getSelectedHomeAddress();
    final selectedWork = _storageService.getSelectedWorkAddress();
    final storedDaysOff = _storageService.getDaysOff();

    _homeAddressController = TextEditingController(text: homeAddress);
    _workAddressController = TextEditingController(text: workAddress);
    _newHomeAddressController = TextEditingController();
    _newWorkAddressController = TextEditingController();

    List<String> resolvedHomeAddresses = List<String>.from(storedHomeAddresses);
    if (resolvedHomeAddresses.isEmpty && homeAddress.isNotEmpty) {
      resolvedHomeAddresses.add(homeAddress);
    }
    List<String> resolvedWorkAddresses = List<String>.from(storedWorkAddresses);
    if (resolvedWorkAddresses.isEmpty && workAddress.isNotEmpty) {
      resolvedWorkAddresses.add(workAddress);
    }

    String? resolvedSelectedHome = selectedHome;
    if (resolvedSelectedHome == null && resolvedHomeAddresses.isNotEmpty) {
      resolvedSelectedHome = resolvedHomeAddresses.first;
    }
    resolvedSelectedHome ??=
        homeAddress.isNotEmpty ? homeAddress : resolvedSelectedHome;

    String? resolvedSelectedWork = selectedWork;
    if (resolvedSelectedWork == null && resolvedWorkAddresses.isNotEmpty) {
      resolvedSelectedWork = resolvedWorkAddresses.first;
    }
    resolvedSelectedWork ??=
        workAddress.isNotEmpty ? workAddress : resolvedSelectedWork;

    setState(() {
      _actions = actions;
      _marginEnabled = marginEnabled;
      _marginMinutes = marginMinutes;
      _multipleAddressesEnabled = multipleEnabled;
      _homeAddresses = resolvedHomeAddresses;
      _workAddresses = resolvedWorkAddresses;
      _selectedHomeAddress = resolvedSelectedHome;
      _selectedWorkAddress = resolvedSelectedWork;
      _daysOff = storedDaysOff.toSet();
      _isLoading = false;
    });
  }

  Future<void> _openSettings() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        bool localMarginEnabled = _marginEnabled;
        int localMarginMinutes = _marginMinutes;
        bool localMultipleAddressesEnabled = _multipleAddressesEnabled;
        final Set<int> localDaysOff = {..._daysOff};
        final marginOptions = <int>[0, 5, 10, 15, 20];
        const dayLabels = <String>[
          'Lun',
          'Mar',
          'Mer',
          'Jeu',
          'Ven',
          'Sam',
          'Dim',
        ];

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              margin: const EdgeInsets.only(top: 32),
              padding: EdgeInsets.fromLTRB(
                24,
                20,
                24,
                24 + MediaQuery.of(sheetContext).padding.bottom,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(32)),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.35),
                    blurRadius: 28,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Paramètres',
                    style: GoogleFonts.poppins(
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Temps de marge',
                      style: GoogleFonts.poppins(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      'Ajoute un délai tampon au calcul de votre réveil.',
                      style: GoogleFonts.poppins(
                        color: AppColors.white.withOpacity(0.7),
                      ),
                    ),
                    value: localMarginEnabled,
                    activeColor: AppColors.pink,
                    onChanged: (value) {
                      setModalState(() {
                        localMarginEnabled = value;
                      });
                    },
                  ),
                  if (localMarginEnabled) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final minutes in marginOptions)
                          ChoiceChip(
                            label: Text(
                              minutes == 0
                                  ? 'Aucune marge'
                                  : '+ ${minutes.toString()} min',
                              style: GoogleFonts.poppins(
                                color: localMarginMinutes == minutes
                                    ? AppColors.white
                                    : AppColors.white.withOpacity(0.7),
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            selected: localMarginMinutes == minutes,
                            selectedColor: AppColors.pink,
                            backgroundColor: Colors.white.withOpacity(0.08),
                            onSelected: (_) {
                              setModalState(() {
                                localMarginMinutes = minutes;
                              });
                            },
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 24),
                  Text(
                    'Jours de congé',
                    style: GoogleFonts.poppins(
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sélectionnez les jours où vous ne travaillez pas.',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: List.generate(dayLabels.length, (index) {
                      final weekday = index + 1; // 1 = lundi
                      final isSelected = localDaysOff.contains(weekday);
                      return FilterChip(
                        label: Text(
                          dayLabels[index],
                          style: GoogleFonts.poppins(
                            color: isSelected
                                ? AppColors.white
                                : AppColors.white.withOpacity(0.7),
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.pink,
                        backgroundColor: Colors.white.withOpacity(0.08),
                        onSelected: (value) {
                          setModalState(() {
                            if (value) {
                              localDaysOff.add(weekday);
                            } else {
                              localDaysOff.remove(weekday);
                            }
                          });
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Adresses multiples',
                      style: GoogleFonts.poppins(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      'Permet d\'enregistrer plusieurs adresses domicile ou travail.',
                      style: GoogleFonts.poppins(
                        color: AppColors.white.withOpacity(0.7),
                      ),
                    ),
                    value: localMultipleAddressesEnabled,
                    activeColor: AppColors.pink,
                    onChanged: (value) {
                      setModalState(() {
                        localMultipleAddressesEnabled = value;
                      });
                    },
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.accentSoft,
                            textStyle: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600),
                          ),
                          child: const Text('Annuler'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(sheetContext).pop({
                              'marginEnabled': localMarginEnabled,
                              'marginMinutes': localMarginMinutes,
                              'multipleAddressesEnabled':
                                  localMultipleAddressesEnabled,
                              'daysOff': localDaysOff.toList(),
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: AppColors.pink,
                            foregroundColor: AppColors.white,
                            textStyle: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600),
                          ),
                          child: const Text('Enregistrer'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (result == null) return;

    final bool newMarginEnabled = result['marginEnabled'] as bool? ?? false;
    final int newMarginMinutes = result['marginMinutes'] as int? ?? 0;
    final bool newMultipleEnabled =
        result['multipleAddressesEnabled'] as bool? ?? false;
    final List<int> newDaysOffList =
        (result['daysOff'] as List<dynamic>? ?? const <dynamic>[])
            .whereType<int>()
            .toList();

    setState(() {
      _marginEnabled = newMarginEnabled;
      _marginMinutes = newMarginMinutes;
      _daysOff = newDaysOffList.toSet();

      if (newMultipleEnabled && !_multipleAddressesEnabled) {
        final home = _homeAddressController.text.trim();
        if (home.isNotEmpty && !_homeAddresses.contains(home)) {
          _homeAddresses = [..._homeAddresses, home];
        }
        final work = _workAddressController.text.trim();
        if (work.isNotEmpty && !_workAddresses.contains(work)) {
          _workAddresses = [..._workAddresses, work];
        }
        if (_homeAddresses.isNotEmpty) {
          _selectedHomeAddress ??= _homeAddresses.first;
        }
        if (_workAddresses.isNotEmpty) {
          _selectedWorkAddress ??= _workAddresses.first;
        }
      } else if (!newMultipleEnabled && _multipleAddressesEnabled) {
        final fallbackHome = _selectedHomeAddress ??
            (_homeAddresses.isNotEmpty ? _homeAddresses.first : null);
        final fallbackWork = _selectedWorkAddress ??
            (_workAddresses.isNotEmpty ? _workAddresses.first : null);
        if (fallbackHome != null) {
          _homeAddressController.text = fallbackHome;
        }
        if (fallbackWork != null) {
          _workAddressController.text = fallbackWork;
        }
      }

      _multipleAddressesEnabled = newMultipleEnabled;
    });

    await _saveData(showFeedback: false);
  }

  Future<void> _saveData({bool showFeedback = true}) async {
    await _storageService.saveActions(_actions);
    await _storageService.setMarginEnabled(_marginEnabled);
    await _storageService.setMarginMinutes(_marginMinutes);
    await _storageService.setDaysOff(_daysOff.toList());

    final sanitizedHomeAddresses = <String>[];
    for (final address in _homeAddresses) {
      final trimmed = address.trim();
      if (trimmed.isNotEmpty && !sanitizedHomeAddresses.contains(trimmed)) {
        sanitizedHomeAddresses.add(trimmed);
      }
    }
    final sanitizedWorkAddresses = <String>[];
    for (final address in _workAddresses) {
      final trimmed = address.trim();
      if (trimmed.isNotEmpty && !sanitizedWorkAddresses.contains(trimmed)) {
        sanitizedWorkAddresses.add(trimmed);
      }
    }

    String? resolvedSelectedHome = _selectedHomeAddress?.trim();
    if (resolvedSelectedHome == null ||
        !sanitizedHomeAddresses.contains(resolvedSelectedHome)) {
      resolvedSelectedHome = sanitizedHomeAddresses.isNotEmpty
          ? sanitizedHomeAddresses.first
          : null;
    }

    String? resolvedSelectedWork = _selectedWorkAddress?.trim();
    if (resolvedSelectedWork == null ||
        !sanitizedWorkAddresses.contains(resolvedSelectedWork)) {
      resolvedSelectedWork = sanitizedWorkAddresses.isNotEmpty
          ? sanitizedWorkAddresses.first
          : null;
    }

    _homeAddresses = sanitizedHomeAddresses;
    _workAddresses = sanitizedWorkAddresses;
    _selectedHomeAddress = resolvedSelectedHome;
    _selectedWorkAddress = resolvedSelectedWork;

    await _storageService
        .setMultipleAddressesEnabled(_multipleAddressesEnabled);

    if (_multipleAddressesEnabled) {
      await _storageService.saveHomeAddresses(_homeAddresses);
      await _storageService.saveWorkAddresses(_workAddresses);
      if (_selectedHomeAddress != null &&
          _selectedHomeAddress!.trim().isNotEmpty) {
        await _storageService
            .setSelectedHomeAddress(_selectedHomeAddress!.trim());
      }
      if (_selectedWorkAddress != null &&
          _selectedWorkAddress!.trim().isNotEmpty) {
        await _storageService
            .setSelectedWorkAddress(_selectedWorkAddress!.trim());
      }
    } else {
      final home = _homeAddressController.text.trim();
      final work = _workAddressController.text.trim();
      await _storageService.saveHomeAddress(home);
      await _storageService.saveWorkAddress(work);
      _homeAddresses = _storageService.getHomeAddresses();
      _workAddresses = _storageService.getWorkAddresses();
      _selectedHomeAddress = _storageService.getSelectedHomeAddress();
      _selectedWorkAddress = _storageService.getSelectedWorkAddress();
    }

    if (!mounted || !showFeedback) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profil sauvegardé automatiquement.'),
        backgroundColor: AppColors.pink,
      ),
    );
  }

  void _showInlineMessage(String message, {Color background = AppColors.pink}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: background,
      ),
    );
  }

  void _addHomeAddress() {
    final value = _newHomeAddressController.text.trim();
    if (value.isEmpty) {
      _showInlineMessage('Veuillez saisir une adresse à ajouter.',
          background: Colors.redAccent);
      return;
    }
    if (_homeAddresses.contains(value)) {
      _showInlineMessage('Cette adresse est déjà enregistrée.',
          background: Colors.orangeAccent);
      return;
    }
    setState(() {
      _homeAddresses = [..._homeAddresses, value];
      _selectedHomeAddress = value;
    });
    _newHomeAddressController.clear();
    FocusScope.of(context).unfocus();
    unawaited(_saveData(showFeedback: false));
  }

  void _addWorkAddress() {
    final value = _newWorkAddressController.text.trim();
    if (value.isEmpty) {
      _showInlineMessage('Veuillez saisir une adresse à ajouter.',
          background: Colors.redAccent);
      return;
    }
    if (_workAddresses.contains(value)) {
      _showInlineMessage('Cette adresse est déjà enregistrée.',
          background: Colors.orangeAccent);
      return;
    }
    setState(() {
      _workAddresses = [..._workAddresses, value];
      _selectedWorkAddress = value;
    });
    _newWorkAddressController.clear();
    FocusScope.of(context).unfocus();
    unawaited(_saveData(showFeedback: false));
  }

  void _removeHomeAddress(String address) {
    setState(() {
      _homeAddresses = _homeAddresses.where((item) => item != address).toList();
      if (_selectedHomeAddress == address) {
        _selectedHomeAddress =
            _homeAddresses.isNotEmpty ? _homeAddresses.first : null;
      }
    });
    unawaited(_saveData(showFeedback: false));
  }

  void _removeWorkAddress(String address) {
    setState(() {
      _workAddresses = _workAddresses.where((item) => item != address).toList();
      if (_selectedWorkAddress == address) {
        _selectedWorkAddress =
            _workAddresses.isNotEmpty ? _workAddresses.first : null;
      }
    });
    unawaited(_saveData(showFeedback: false));
  }

  void _selectHomeAddress(String address) {
    setState(() {
      _selectedHomeAddress = address;
    });
    unawaited(_storageService.setSelectedHomeAddress(address));
  }

  void _selectWorkAddress(String address) {
    setState(() {
      _selectedWorkAddress = address;
    });
    unawaited(_storageService.setSelectedWorkAddress(address));
  }

  Widget _buildSavedAddressTile({
    required String address,
    required bool isSelected,
    required VoidCallback onSelect,
    required VoidCallback onRemove,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(isSelected ? 0.14 : 0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected
              ? AppColors.accentSoft.withOpacity(0.6)
              : Colors.white.withOpacity(0.04),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Icon(
          isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
          color:
              isSelected ? AppColors.accentSoft : Colors.white.withOpacity(0.6),
        ),
        title: Text(
          address,
          style: GoogleFonts.poppins(
            color: AppColors.white,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: IconButton(
          icon: const Icon(Icons.close, color: Colors.redAccent),
          tooltip: 'Supprimer',
          onPressed: onRemove,
        ),
        onTap: onSelect,
      ),
    );
  }

  Widget _buildMultiAddressContainer({
    required String header,
    required String emptyLabel,
    required List<String> addresses,
    required String? selectedAddress,
    required TextEditingController controller,
    required String inputLabel,
    required String inputHint,
    required IconData icon,
    required VoidCallback onAdd,
    required ValueChanged<String> onSelect,
    required ValueChanged<String> onRemove,
    Widget? helperAction,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            header,
            style: GoogleFonts.poppins(
              color: AppColors.accentSoft,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          if (addresses.isEmpty)
            Text(
              emptyLabel,
              style: GoogleFonts.poppins(
                color: AppColors.white.withOpacity(0.6),
              ),
            )
          else ...[
            ...addresses.map(
              (address) => _buildSavedAddressTile(
                address: address,
                isSelected: selectedAddress == address,
                onSelect: () => onSelect(address),
                onRemove: () => onRemove(address),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            inputLabel,
            style: GoogleFonts.poppins(
              color: AppColors.white.withOpacity(0.7),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          AddressAutocompleteField(
            controller: controller,
            mapsService: _mapsService,
            labelText: inputLabel,
            hintText: inputHint,
            prefixIcon: Icon(icon, color: AppColors.accentSoft),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add, color: AppColors.white),
                label: Text(
                  'Ajouter',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
              ),
              if (helperAction != null) ...[
                const SizedBox(width: 12),
                helperAction,
              ],
            ],
          ),
          if (addresses.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Touchez une adresse pour la définir comme valeur par défaut.',
              style: GoogleFonts.poppins(
                color: AppColors.white.withOpacity(0.6),
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Gère l'ajout d'une nouvelle action. Navigue vers AddActionScreen.
  void _addNewAction() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const AddActionScreen()),
    );
    if (result != null && result is MorningAction) {
      setState(() {
        _actions.add(result);
      });
    }
  }

  // Gère la modification d'une action existante. Navigue vers AddActionScreen en passant l'action à modifier.
  void _editAction(MorningAction actionToEdit, int index) async {
    final gradient = _cardGradients[index % _cardGradients.length];
    final result = await showActionEditorDialog(
      context: context,
      initialAction: actionToEdit,
      headerGradient: gradient,
    );
    if (result != null) {
      setState(() {
        _actions[index] = result;
      });
    }
  }

  Future<bool> _handleAutoSaveOnExit() async {
    await _saveData(showFeedback: false);
    return true;
  }

  @override
  void dispose() {
    if (!_isLoading) {
      // Fire-and-forget to persist latest edits before leaving the screen.
      unawaited(_saveData(showFeedback: false));
      _homeAddressController.dispose();
      _workAddressController.dispose();
      _newHomeAddressController.dispose();
      _newWorkAddressController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _handleAutoSaveOnExit,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: Text('Mon Profil',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
          actions: [
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              tooltip: 'Paramètres',
              onPressed: _openSettings,
            ),
          ],
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.backgroundGradient,
          ),
          child: SafeArea(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                    children: [
                      _buildSectionTitle('Adresses'),
                      const SizedBox(height: 12),
                      _buildHomeAddressSection(),
                      const SizedBox(height: 16),
                      _buildWorkAddressSection(),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildSectionTitle('Actions matinales'),
                          TextButton.icon(
                            onPressed: _addNewAction,
                            icon: const Icon(Icons.add_circle_outline,
                                color: AppColors.accentSoft),
                            label: Text('Ajouter',
                                style: GoogleFonts.poppins(
                                    color: AppColors.accentSoft)),
                            style: TextButton.styleFrom(
                                foregroundColor: AppColors.accentSoft),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_actions.isEmpty)
                        _buildEmptyStateCard()
                      else
                        ..._actions.asMap().entries.map((entry) =>
                            _buildActionTile(entry.value, entry.key)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.accentSoft, size: 18),
          const SizedBox(width: 6),
          Text(label,
              style: GoogleFonts.poppins(
                  color: AppColors.white, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.accentSoft),
    );
  }

  Widget _buildAddressField(
      TextEditingController controller, String label, IconData icon) {
    return AddressAutocompleteField(
      controller: controller,
      mapsService: _mapsService,
      labelText: label,
      hintText: '12 rue de la Paix, Paris',
      prefixIcon: Icon(icon, color: AppColors.accentSoft),
    );
  }

  Widget _buildHomeAddressSection() {
    if (!_multipleAddressesEnabled) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AddressAutocompleteField(
            controller: _homeAddressController,
            mapsService: _mapsService,
            labelText: 'Domicile',
            hintText: '12 rue de la Paix, Paris',
            prefixIcon: const Icon(Icons.home, color: AppColors.accentSoft),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _handleGeoLocateHome,
            icon: const Icon(Icons.my_location, color: AppColors.accentSoft),
            label: Text(
              'Me géolocaliser',
              style: GoogleFonts.poppins(color: AppColors.accentSoft),
            ),
          ),
        ],
      );
    }

    return _buildMultiAddressContainer(
      header: 'Adresses domicile',
      emptyLabel: 'Aucune adresse domicile enregistrée pour le moment.',
      addresses: _homeAddresses,
      selectedAddress: _selectedHomeAddress,
      controller: _newHomeAddressController,
      inputLabel: 'Ajouter une adresse domicile',
      inputHint: '12 rue de la Paix, Paris',
      icon: Icons.home,
      onAdd: _addHomeAddress,
      onSelect: _selectHomeAddress,
      onRemove: _removeHomeAddress,
      helperAction: TextButton.icon(
        onPressed: _handleGeoLocateHome,
        icon: const Icon(Icons.my_location, color: AppColors.accentSoft),
        label: Text(
          'Me géolocaliser',
          style: GoogleFonts.poppins(color: AppColors.accentSoft),
        ),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accentSoft,
        ),
      ),
    );
  }

  Widget _buildWorkAddressSection() {
    if (!_multipleAddressesEnabled) {
      return _buildAddressField(_workAddressController, 'Travail', Icons.work);
    }

    return _buildMultiAddressContainer(
      header: 'Adresses travail',
      emptyLabel: 'Aucune adresse travail enregistrée pour le moment.',
      addresses: _workAddresses,
      selectedAddress: _selectedWorkAddress,
      controller: _newWorkAddressController,
      inputLabel: 'Ajouter une adresse travail',
      inputHint: '10 avenue de la Liberté, Paris',
      icon: Icons.work,
      onAdd: _addWorkAddress,
      onSelect: _selectWorkAddress,
      onRemove: _removeWorkAddress,
    );
  }

  Future<void> _handleGeoLocateHome() async {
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
      position.latitude,
      position.longitude,
    );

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
      if (_multipleAddressesEnabled) {
        _newHomeAddressController.text = address;
      } else {
        _homeAddressController.text = address;
      }
    });
  }

  Widget _buildEmptyStateCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.self_improvement,
              color: AppColors.accentSoft, size: 36),
          const SizedBox(height: 12),
          Text(
            'Ajoutez votre première action pour construire votre routine idéale.',
            textAlign: TextAlign.center,
            style:
                GoogleFonts.poppins(color: AppColors.white.withOpacity(0.82)),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile(MorningAction action, int index) {
    final gradient = _cardGradients[index % _cardGradients.length];

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 18,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(action.icon, color: AppColors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  action.name,
                  style: GoogleFonts.poppins(
                      color: AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600),
                ),
              ),
              Switch.adaptive(
                value: action.isEnabled,
                activeColor: AppColors.pink,
                onChanged: (value) {
                  setState(() {
                    action.isEnabled = value;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '${action.durationInMinutes} min',
                  style: GoogleFonts.poppins(
                      color: AppColors.white, fontWeight: FontWeight.w500),
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.white70),
                onPressed: () => _editAction(action, index),
                tooltip: 'Modifier',
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                onPressed: () {
                  setState(() {
                    _actions.removeAt(index);
                  });
                },
                tooltip: 'Supprimer',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
