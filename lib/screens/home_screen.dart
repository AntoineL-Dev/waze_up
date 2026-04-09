import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/maps_service.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../utils/app_colors.dart';
import '../utils/onboarding_success_overlay.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key, this.showWelcomeOverlay = false})
      : super(key: key);

  final bool showWelcomeOverlay;

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storageService = StorageService();
  final MapsService _mapsService = MapsService();
  TimeOfDay? _workStartTime;

  // Variables d'état pour le tableau de bord
  String _wakeUpTimeDisplay = 'Non calculé';
  String _routineDurationDisplay = '0 min';
  bool _hasCalculated = false; // Pour savoir si un calcul a déjà été effectué
  int? _travelTimeInMinutes;
  bool _isTravelLoading = false;
  bool _multipleAddressesEnabled = false;
  bool _marginEnabled = false;
  int _marginMinutes = 0;
  DateTime? _nextAlarmTime;
  bool _isNextAlarmInApp = false;
  Timer? _alarmExpiryTimer;
  Timer? _eveningReminderRefreshTimer;
  Set<int> _daysOff = {};
  int? _lastRoutineMinutes;
  int? _lastTravelMinutes;
  int? _lastMarginMinutes;
  TimeOfDay? _lastWorkStartTimeSnapshot;
  String? _lastHomeAddress;
  String? _lastWorkAddress;

  Widget _buildDialogStatRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.accentSoft, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            '$label · $value',
            style: GoogleFonts.poppins(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow({
    IconData? icon,
    Widget? leading,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.18),
            borderRadius: BorderRadius.circular(16),
          ),
          child: leading ??
              Icon(
                icon,
                color: AppColors.accentSoft,
                size: 20,
              ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  color: AppColors.white.withOpacity(0.7),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: GoogleFonts.poppins(
                  color: AppColors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showNotificationTestSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          margin: const EdgeInsets.only(top: 32),
          padding: EdgeInsets.fromLTRB(
            24,
            20,
            24,
            20 + MediaQuery.of(sheetContext).padding.bottom,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 28,
                offset: const Offset(0, -6),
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
                'Tests de notifications',
                style: GoogleFonts.poppins(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Permet de déclencher immédiatement les notifications de rappel ou d\'alarme pour vérification.',
                style: GoogleFonts.poppins(
                  color: Colors.white.withOpacity(0.72),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () async {
                  Navigator.of(sheetContext).pop();
                  await _showEveningReminderNotificationNow();
                },
                icon: const Icon(Icons.notifications_active_outlined),
                label: const Text('Envoyer un rappel immédiat'),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () async {
                  Navigator.of(sheetContext).pop();
                  await _showAlarmNotificationNow();
                },
                icon: const Icon(Icons.alarm_on_outlined),
                label: const Text('Envoyer une alarme immédiate'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _loadInitialData(); // Charger les données initiales au démarrage
    if (widget.showWelcomeOverlay) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          OnboardingSuccessOverlay.play(context);
        }
      });
    }
  }

  void _loadInitialData() {
    // Charger le temps total de routine au démarrage
    _calculateRoutineDuration();
    _refreshSettingsFromStorage();
  }

  void _refreshSettingsFromStorage({bool shouldNotify = false}) {
    final marginEnabled = _storageService.isMarginEnabled();
    final marginMinutes = _storageService.getMarginMinutes();
    final multipleAddresses = _storageService.isMultipleAddressesEnabled();
    final daysOff = _storageService.getDaysOff();

    void apply() {
      _marginEnabled = marginEnabled;
      _marginMinutes = marginEnabled ? marginMinutes : 0;
      _multipleAddressesEnabled = multipleAddresses;
      _daysOff = daysOff.toSet();
    }

    if (shouldNotify) {
      setState(apply);
    } else {
      apply();
    }

    unawaited(_updateEveningReminder());
  }

  void _calculateRoutineDuration() {
    final actions = _storageService.getActions();
    final routineDuration = actions
        .where((a) => a.isEnabled)
        .fold(0, (sum, item) => sum + item.durationInMinutes);

    setState(() {
      _routineDurationDisplay = '$routineDuration min';
    });
  }

  Future<void> _openProfile() async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (context) => const ProfileScreen()));
    if (!mounted) return;
    setState(() {
      _travelTimeInMinutes = null;
      _isTravelLoading = false;
      _hasCalculated = false;
      _wakeUpTimeDisplay = 'Non calculé';
    });
    // Recalculer le temps de routine après retour du profil
    _calculateRoutineDuration();
    _refreshSettingsFromStorage(shouldNotify: true);
  }

  Future<void> _calculateTravelTime() async {
    final homeAddress = _storageService.getHomeAddress().trim();
    final workAddress = _storageService.getWorkAddress().trim();

    if (homeAddress.isEmpty || workAddress.isEmpty) {
      await _openProfile();
      return;
    }

    if (_isTravelLoading) return;

    setState(() {
      _isTravelLoading = true;
    });

    try {
      final travelTime =
          await _mapsService.getTravelTime(homeAddress, workAddress);
      if (!mounted) return;
      setState(() {
        _travelTimeInMinutes = travelTime;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Impossible de calculer le trajet : ${e.toString()}',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _isTravelLoading = false;
      });
    }
  }

  Future<void> _calculateAndSetAlarm() async {
    // 1. Demander l'heure de début du travail
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: _workStartTime ?? TimeOfDay.now(),
      helpText: 'À QUELLE HEURE COMMENCEZ-VOUS ?',
      cancelText: 'Annuler',
      confirmText: 'Valider',
      builder: (context, child) {
        final theme = Theme.of(context);
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: AppColors.pink,
              surface: AppColors.surface,
              onSurface: AppColors.white,
              onPrimary: AppColors.white,
              secondary: AppColors.accentSoft,
              tertiary: AppColors.accent,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.accentSoft,
                textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
            ),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: AppColors.surface,
              hourMinuteColor: AppColors.surfaceHighlight,
              hourMinuteTextColor: AppColors.white,
              hourMinuteShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              hourMinuteTextStyle: GoogleFonts.poppins(
                fontSize: 52,
                fontWeight: FontWeight.w700,
                color: AppColors.white,
              ),
              helpTextStyle: GoogleFonts.poppins(
                color: AppColors.accentSoft,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
              ),
              dialBackgroundColor: AppColors.surfaceHighlight,
              dialHandColor: AppColors.pink,
              dialTextColor: AppColors.white,
              entryModeIconColor: AppColors.accentSoft,
              dayPeriodTextColor: AppColors.white,
              dayPeriodColor: AppColors.surfaceHighlight,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (selectedTime == null) return; // L'utilisateur a annulé

    setState(() {
      _workStartTime = selectedTime;
    });

    // Afficher un indicateur de chargement
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          const Center(child: CircularProgressIndicator(color: AppColors.pink)),
    );

    try {
      setState(() {
        _isTravelLoading = true;
      });
      // 2. Récupérer les données du profil
      final homeAddress = _storageService.getHomeAddress();
      final workAddress = _storageService.getWorkAddress();
      final actions = _storageService.getActions();

      if (homeAddress.isEmpty || workAddress.isEmpty) {
        Navigator.of(context).pop(); // Fermer le loader
        setState(() {
          _isTravelLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Veuillez définir vos adresses Domicile et Travail dans le profil avant de calculer.",
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 4),
          ),
        );
        return; // Important pour arrêter l'exécution ici
      }

      // 3. Calculer la durée totale de la routine
      final routineDuration = actions
          .where((a) => a.isEnabled)
          .fold(0, (sum, item) => sum + item.durationInMinutes);
      print(
          'Durée de la routine calculée: $routineDuration min'); // Debug print

      // 4. Obtenir le temps de trajet
      final travelTime =
          await _mapsService.getTravelTime(homeAddress, workAddress);
      print('Temps de trajet calculé: $travelTime min'); // Debug print
      if (!mounted) return;

      final marginEnabled = _storageService.isMarginEnabled();
      final marginMinutesSetting =
          marginEnabled ? _storageService.getMarginMinutes() : 0;

      // 5. Calculer l'heure de réveil
      final totalPrepTime = Duration(
          minutes: routineDuration + travelTime + marginMinutesSetting);
      final workStartTimeDateTime = DateTime(
        DateTime.now().year,
        DateTime.now().month,
        DateTime.now().day,
        _workStartTime!.hour,
        _workStartTime!.minute,
      );
      var wakeUpTime = workStartTimeDateTime.subtract(totalPrepTime);
      if (wakeUpTime.isBefore(DateTime.now())) {
        wakeUpTime = wakeUpTime.add(const Duration(days: 1));
      }

      Navigator.of(context).pop(); // Fermer le loader

      // Mettre à jour les variables d'état pour le tableau de bord
      setState(() {
        _wakeUpTimeDisplay = TimeOfDay.fromDateTime(wakeUpTime).format(context);
        _routineDurationDisplay = '$routineDuration min';
        _hasCalculated = true; // Indiquer qu'un calcul a été effectué
        _travelTimeInMinutes = travelTime;
        _isTravelLoading = false;
        _marginEnabled = marginEnabled;
        _marginMinutes = marginMinutesSetting;
        _lastRoutineMinutes = routineDuration;
        _lastTravelMinutes = travelTime;
        _lastMarginMinutes = marginMinutesSetting;
        _lastWorkStartTimeSnapshot = selectedTime;
        _lastHomeAddress = homeAddress;
        _lastWorkAddress = workAddress;
      });

      // Afficher la confirmation
      _showConfirmationDialog(
          wakeUpTime, routineDuration, travelTime, marginMinutesSetting);
    } catch (e) {
      Navigator.of(context).pop(); // Fermer le loader en cas d'erreur
      if (mounted) {
        setState(() {
          _isTravelLoading = false;
        });
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: Colors.red),
      );
    }
  }

  void _showConfirmationDialog(
      DateTime wakeUpTime, int routineTime, int travelTime, int marginMinutes) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.16),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Image.asset(
                'assets/icons/profile_logo.png',
                width: 32,
                height: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                'Réveil programmé',
                style: GoogleFonts.poppins(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 20),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pour arriver à ${_workStartTime!.format(context)}, réglez votre réveil sur :',
              style: GoogleFonts.poppins(color: AppColors.accentSoft),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                TimeOfDay.fromDateTime(wakeUpTime).format(context),
                style: GoogleFonts.poppins(
                    color: AppColors.accentSoft,
                    fontSize: 54,
                    fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),
            _buildDialogStatRow(
                Icons.self_improvement, 'Routine matinale', '$routineTime min'),
            const SizedBox(height: 12),
            _buildDialogStatRow(Icons.alt_route, 'Trajet estimé',
                _formatTravelTime(travelTime)),
            if (marginMinutes > 0) ...[
              const SizedBox(height: 12),
              _buildDialogStatRow(
                  Icons.more_time, 'Temps de marge', '+ $marginMinutes min'),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Future.microtask(() => _calculateAndSetAlarm());
            },
            child: Text('Retour',
                style: GoogleFonts.poppins(
                    color: AppColors.white.withOpacity(0.7))),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await _showAlarmChoiceSheet(
                wakeUpTime: wakeUpTime,
                routineMinutes: routineTime,
                travelMinutes: travelTime,
                marginMinutes: marginMinutes,
              );
            },
            child: Text("Régler l'alarme",
                style: GoogleFonts.poppins(color: AppColors.white)),
          ),
        ],
      ),
    );
  }

  void _setAlarmBanner(DateTime alarmTime, {required bool inApp}) {
    _alarmExpiryTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _nextAlarmTime = alarmTime;
      _isNextAlarmInApp = inApp;
    });
    unawaited(_updateEveningReminder());

    final remaining = alarmTime.difference(DateTime.now());
    if (remaining.isNegative) {
      _alarmExpiryTimer = null;
      if (mounted) {
        setState(() {
          _nextAlarmTime = null;
        });
        unawaited(_updateEveningReminder());
      }
    } else {
      _alarmExpiryTimer = Timer(remaining + const Duration(minutes: 1), () {
        if (!mounted) return;
        setState(() {
          _nextAlarmTime = null;
        });
        unawaited(_updateEveningReminder());
      });
    }
  }

  Future<void> _showAlarmChoiceSheet({
    required DateTime wakeUpTime,
    required int routineMinutes,
    required int travelMinutes,
    required int marginMinutes,
  }) async {
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          margin: const EdgeInsets.only(top: 32),
          padding: EdgeInsets.fromLTRB(
            24,
            20,
            24,
            20 + MediaQuery.of(sheetContext).padding.bottom,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 28,
                offset: const Offset(0, -6),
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
                'Comment veux-tu régler ton réveil ?'.toUpperCase(),
                style: GoogleFonts.poppins(
                  color: AppColors.accentSoft,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Choisis une option pour t\'assurer de te lever à temps.',
                style: GoogleFonts.poppins(
                  color: Colors.white.withOpacity(0.74),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              _buildAlarmOptionTile(
                icon: Icons.notifications_active_outlined,
                title: 'Alarme WazeUp',
                subtitle:
                    'WazeUp sonnera avec une notification à l\'heure programmée.',
                accentColor: AppColors.pink,
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  await _scheduleInAppAlarm(
                    wakeUpTime: wakeUpTime,
                    routineMinutes: routineMinutes,
                    travelMinutes: travelMinutes,
                    marginMinutes: marginMinutes,
                  );
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.check_circle_outline,
                      color: AppColors.accentSoft),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.accentSoft,
                    side: BorderSide(color: Colors.white.withOpacity(0.2)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _setAlarmBanner(wakeUpTime, inApp: false);
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Pense à ajouter ton réveil dans l\'app de ton choix.',
                          style: GoogleFonts.poppins(),
                        ),
                        backgroundColor: AppColors.accentSoft,
                      ),
                    );
                  },
                  label: const Text('Je l\'ajoute moi-même dans une autre app'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlarmOptionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color accentColor,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: accentColor, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        color: Colors.white.withOpacity(0.7),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.arrow_forward_ios,
                  color: Colors.white.withOpacity(0.45), size: 16),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _scheduleInAppAlarm({
    required DateTime wakeUpTime,
    required int routineMinutes,
    required int travelMinutes,
    required int marginMinutes,
  }) async {
    final formattedTime = TimeOfDay.fromDateTime(wakeUpTime).format(context);

    var scheduledTime = wakeUpTime;
    if (scheduledTime.isBefore(DateTime.now())) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    try {
      final scheduled = await NotificationService.instance.scheduleAlarm(
        scheduledTime,
        title: 'Réveil WazeUp',
        body: 'Il est $formattedTime : en route vers ta journée !',
        payload:
            'routine=$routineMinutes;travel=$travelMinutes;margin=$marginMinutes',
      );
      if (!scheduled) {
        _showNotificationPermissionWarning();
        return;
      }

      _setAlarmBanner(scheduledTime, inApp: true);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Alarme WazeUp programmée pour $formattedTime.',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: AppColors.pink,
        ),
      );
      unawaited(_updateEveningReminder());
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Impossible de programmer l\'alarme : ${error.toString()}',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _updateEveningReminder() async {
    _eveningReminderRefreshTimer?.cancel();

    final now = DateTime.now();
    final nextCheckBase = DateTime(now.year, now.month, now.day)
        .add(const Duration(days: 1, minutes: 5));
    final nextCheck = nextCheckBase.isAfter(now)
        ? nextCheckBase
        : now.add(const Duration(hours: 24));
    _eveningReminderRefreshTimer = Timer(nextCheck.difference(now), () {
      if (mounted) {
        unawaited(_updateEveningReminder());
      }
    });

    await NotificationService.instance.cancelReminder();

    final upcomingAlarm = _nextAlarmTime;
    if (upcomingAlarm != null && upcomingAlarm.isAfter(now)) {
      return;
    }

    DateTime scheduled = DateTime(now.year, now.month, now.day, 20);
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    final int dayAfterScheduled =
        scheduled.add(const Duration(days: 1)).weekday;
    if (_daysOff.contains(dayAfterScheduled)) {
      return;
    }

    await _scheduleEveningReminderNotification(scheduled);
  }

  Future<void> _scheduleEveningReminderNotification(DateTime scheduled) async {
    await NotificationService.instance.scheduleReminder(scheduled);
  }

  Future<void> _showEveningReminderNotificationNow() async {
    final success = await NotificationService.instance.showReminderNow();
    if (!success) {
      _showNotificationPermissionWarning();
    }
  }

  Future<void> _showAlarmNotificationNow() async {
    final success = await NotificationService.instance.showAlarmNow(
      payload: 'test_alarm_now',
    );
    if (!success) {
      _showNotificationPermissionWarning();
    }
  }

  Future<void> _openNativeClock() async {
    const candidates = <String>[
      'clock://',
      'clock-alarm://',
      'alarms://',
      'googleclock://',
    ];

    for (final scheme in candidates) {
      final uri = Uri.parse(scheme);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      }
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Impossible d\'ouvrir l\'app Horloge. Ajoute ton réveil manuellement.',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: Colors.orangeAccent,
      ),
    );
  }

  @override
  void dispose() {
    _alarmExpiryTimer?.cancel();
    _eveningReminderRefreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final homeAddress = _storageService.getHomeAddress().trim();
    final workAddress = _storageService.getWorkAddress().trim();
    final hasHomeAddress = homeAddress.isNotEmpty;
    final hasWorkAddress = workAddress.isNotEmpty;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.backgroundGradient.colors.last,
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 20,
        title: Text(
          'WazeUp',
          style: GoogleFonts.poppins(
            color: AppColors.white,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              onPressed: () => _openProfile(),
              icon: const Icon(Icons.person_outline, color: AppColors.white),
              tooltip: 'Profil',
              splashRadius: 22,
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 140),
            physics: const NeverScrollableScrollPhysics(),
            child: _buildDashboard(
              homeAddress: homeAddress,
              workAddress: workAddress,
              hasHomeAddress: hasHomeAddress,
              hasWorkAddress: hasWorkAddress,
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _buildFloatingButton(),
    );
  }

  Widget _buildFloatingButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        width: double.infinity,
        child: FloatingActionButton.extended(
          onPressed: _calculateAndSetAlarm,
          icon: Image.asset('assets/icons/profile_logo.png',
              width: 28, height: 28),
          label: Text(
              _hasCalculated ? 'Recalculer le réveil' : 'Calculer mon réveil'),
        ),
      ),
    );
  }

  Widget _buildDashboard({
    required String homeAddress,
    required String workAddress,
    required bool hasHomeAddress,
    required bool hasWorkAddress,
  }) {
    return Column(
      key: const ValueKey('dashboard'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tableau de bord',
          style: GoogleFonts.poppins(
            color: AppColors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            const double spacing = 14.0;
            final double screenWidth = constraints.maxWidth;

            // Calculer les largeurs pour une grille 2x2
            final double tileWidth = (screenWidth - spacing) / 2;

            return Column(
              children: [
                // Première ligne : 2 cards carrées
                Row(
                  children: [
                    Expanded(
                      child: _buildDashboardTile(
                        title: 'Temps de trajet',
                        subtitle: _buildTravelSubtitle(
                            hasHomeAddress, hasWorkAddress),
                        icon: Icons.alt_route,
                        onTap: () {
                          if (!hasHomeAddress || !hasWorkAddress) {
                            _openProfile();
                          } else if (!_isTravelLoading) {
                            _calculateTravelTime();
                          }
                        },
                        isLoading: _isTravelLoading,
                        isDurationValue: _travelTimeInMinutes != null,
                      ),
                    ),
                    const SizedBox(width: spacing),
                    Expanded(
                      child: _buildDashboardTile(
                        title: 'Routine matinale',
                        subtitle: _routineDurationDisplay,
                        icon: Icons.self_improvement,
                        onTap: () => _openProfile(),
                        isDurationValue: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: spacing),
                // Deuxième ligne : 2 cards rectangulaires
                _buildAddressTile(
                  title: 'Adresse domicile',
                  subtitle: hasHomeAddress
                      ? _shortAddress(homeAddress)
                      : 'Ajouter votre domicile',
                  icon: Icons.home_outlined,
                  onTap: () => _handleAddressTileTap(isHome: true),
                  usesDropdown: _multipleAddressesEnabled,
                ),
                const SizedBox(height: spacing),
                _buildAddressTile(
                  title: 'Adresse travail',
                  subtitle: hasWorkAddress
                      ? _shortAddress(workAddress)
                      : 'Ajouter votre travail',
                  icon: Icons.work_outline,
                  onTap: () => _handleAddressTileTap(isHome: false),
                  usesDropdown: _multipleAddressesEnabled,
                ),
              ],
            );
          },
        ),
        if (_nextAlarmTime != null) ...[
          const SizedBox(height: 18),
          _buildAlarmBanner(context),
        ],
      ],
    );
  }

  Widget _buildAlarmBanner(BuildContext context) {
    final alarmTime = _nextAlarmTime!;
    final formattedTime = TimeOfDay.fromDateTime(alarmTime).format(context);
    final isInApp = _isNextAlarmInApp;
    final accentColor = isInApp ? AppColors.pink : AppColors.accentSoft;
    final title = isInApp
        ? 'Alarme WazeUp programmée'
        : 'Réveil prévu dans ton application';
    final badgeLabel = isInApp ? 'WazeUp' : 'Manuel';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        splashColor: accentColor.withOpacity(0.2),
        onTap: _showAlarmDetailsSheet,
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            color: Colors.white.withOpacity(0.08),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 18,
                offset: const Offset(0, 10),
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
                      color: accentColor.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(
                      isInApp ? Icons.notifications_active : Icons.schedule,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.poppins(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      badgeLabel,
                      style: GoogleFonts.poppins(
                        color: accentColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                formattedTime,
                style: GoogleFonts.poppins(
                  color: AppColors.white,
                  fontSize: 46,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAlarmDetailsSheet() async {
    if (_nextAlarmTime == null) {
      return;
    }

    final alarmDateTime = _nextAlarmTime!;
    final routine = _lastRoutineMinutes;
    final travel = _lastTravelMinutes;
    final margin = _lastMarginMinutes;
    final workStart = _lastWorkStartTimeSnapshot ?? _workStartTime;
    final homeAddress =
        (_lastHomeAddress ?? _storageService.getHomeAddress().trim()).trim();
    final workAddress =
        (_lastWorkAddress ?? _storageService.getWorkAddress().trim()).trim();

    final hasDetails = routine != null && travel != null && margin != null;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      builder: (sheetContext) {
        final viewInsets = MediaQuery.of(sheetContext).viewInsets.bottom;
        final maxHeight = MediaQuery.of(sheetContext).size.height * 0.9;

        return GestureDetector(
          onTap: () => Navigator.of(sheetContext).pop(),
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: EdgeInsets.only(bottom: viewInsets),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: GestureDetector(
                onTap: () {},
                behavior: HitTestBehavior.translucent,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxHeight),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        border:
                            Border.all(color: Colors.white.withOpacity(0.06)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.35),
                            blurRadius: 28,
                            offset: const Offset(0, -6),
                          ),
                        ],
                      ),
                      child: SafeArea(
                        top: false,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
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
                                'Détails du réveil',
                                style: GoogleFonts.poppins(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                DateFormat.yMMMMEEEEd('fr_FR')
                                    .format(alarmDateTime),
                                style: GoogleFonts.poppins(
                                  color: Colors.white.withOpacity(0.7),
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 20),
                              _buildDetailRow(
                                leading: Image.asset(
                                  'assets/icons/profile_logo.png',
                                  width: 26,
                                  height: 26,
                                ),
                                label: 'Réveil programmé',
                                value: TimeOfDay.fromDateTime(alarmDateTime)
                                    .format(context),
                              ),
                              if (workStart != null) ...[
                                const SizedBox(height: 12),
                                _buildDetailRow(
                                  icon: Icons.work_outline,
                                  label: 'Arrivée prévue',
                                  value: workStart.format(context),
                                ),
                              ],
                              if (hasDetails) ...[
                                const SizedBox(height: 12),
                                _buildDetailRow(
                                  icon: Icons.self_improvement,
                                  label: 'Routine',
                                  value: '${routine!} min',
                                ),
                                const SizedBox(height: 12),
                                _buildDetailRow(
                                  icon: Icons.alt_route,
                                  label: 'Trajet',
                                  value: _formatTravelTime(travel!),
                                ),
                                const SizedBox(height: 12),
                                _buildDetailRow(
                                  icon: Icons.more_time,
                                  label: 'Marge',
                                  value: margin! > 0
                                      ? '+ $margin min'
                                      : 'Aucune marge ajoutée',
                                ),
                              ] else ...[
                                const SizedBox(height: 16),
                                Text(
                                  'Impossible de récupérer les détails de la routine.',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white.withOpacity(0.7),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),
                              if (homeAddress.isNotEmpty) ...[
                                Text(
                                  'Adresse domicile',
                                  style: GoogleFonts.poppins(
                                    color: AppColors.accentSoft,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  homeAddress,
                                  style: GoogleFonts.poppins(
                                    color: AppColors.white,
                                  ),
                                ),
                                const SizedBox(height: 14),
                              ],
                              if (workAddress.isNotEmpty) ...[
                                Text(
                                  'Adresse travail',
                                  style: GoogleFonts.poppins(
                                    color: AppColors.accentSoft,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  workAddress,
                                  style: GoogleFonts.poppins(
                                    color: AppColors.white,
                                  ),
                                ),
                                const SizedBox(height: 14),
                              ],
                              const SizedBox(height: 12),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDashboardTile({
    required String title,
    required String subtitle,
    required IconData icon,
    VoidCallback? onTap,
    bool isLoading = false,
    bool isDurationValue = false,
  }) {
    return SizedBox(
      height: 160,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: AppColors.white, size: 24),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          color: AppColors.white.withOpacity(0.7),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (child, animation) =>
                            FadeTransition(opacity: animation, child: child),
                        child: isLoading
                            ? Row(
                                key: const ValueKey('loading'),
                                children: [
                                  const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          AppColors.accentSoft),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Calcul...',
                                    style: GoogleFonts.poppins(
                                        color: AppColors.accentSoft,
                                        fontSize: 13),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              )
                            : Text(
                                subtitle,
                                key: ValueKey(subtitle),
                                style: GoogleFonts.poppins(
                                  color: AppColors.white,
                                  fontSize: isDurationValue ? 22 : 16,
                                  fontWeight: isDurationValue
                                      ? FontWeight.w800
                                      : FontWeight.w700,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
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
  }

  Widget _buildAddressTile({
    required String title,
    required String subtitle,
    required IconData icon,
    VoidCallback? onTap,
    bool usesDropdown = false,
  }) {
    return SizedBox(
      height: 80,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: AppColors.white, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          color: AppColors.white.withOpacity(0.7),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          color: AppColors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(
                  usesDropdown
                      ? Icons.keyboard_arrow_down_rounded
                      : Icons.arrow_forward_ios,
                  color: AppColors.white,
                  size: usesDropdown ? 24 : 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatTravelTime(int minutes) {
    if (minutes < 60) {
      return '$minutes min';
    }
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (mins == 0) {
      return '${hours}h';
    }
    return '${hours}h${mins.toString().padLeft(2, '0')}';
  }

  Future<void> _handleAddressTileTap({required bool isHome}) async {
    if (_multipleAddressesEnabled) {
      await _showAddressPicker(isHome: isHome);
    } else {
      await _openProfile();
    }
  }

  Future<void> _showAddressPicker({required bool isHome}) async {
    final rawAddresses = isHome
        ? _storageService.getHomeAddresses()
        : _storageService.getWorkAddresses();
    final addresses = <String>[];
    for (final entry in rawAddresses) {
      if (!addresses.contains(entry)) {
        addresses.add(entry);
      }
    }

    if (addresses.isEmpty) {
      await _openProfile();
      return;
    }

    final currentSelection = isHome
        ? _storageService.getHomeAddress()
        : _storageService.getWorkAddress();

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          margin: const EdgeInsets.only(top: 32),
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            20 + MediaQuery.of(sheetContext).padding.bottom,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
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
                isHome
                    ? 'Choisir une adresse domicile'
                    : 'Choisir une adresse travail',
                style: GoogleFonts.poppins(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemCount: addresses.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final address = addresses[index];
                    final selected = address == currentSelection;
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () {
                          Navigator.of(sheetContext).pop(address);
                        },
                        child: Ink(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: selected
                                ? Colors.white.withOpacity(0.12)
                                : Colors.white.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: selected
                                  ? AppColors.accentSoft.withOpacity(0.6)
                                  : Colors.white.withOpacity(0.04),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                selected
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_off,
                                color: selected
                                    ? AppColors.accentSoft
                                    : Colors.white.withOpacity(0.6),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  address,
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
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  Future.microtask(() {
                    if (mounted) {
                      _openProfile();
                    }
                  });
                },
                icon: const Icon(Icons.settings_outlined,
                    color: AppColors.accentSoft),
                label: Text(
                  'Gérer mes adresses',
                  style: GoogleFonts.poppins(color: AppColors.accentSoft),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.accentSoft,
                ),
              ),
            ],
          ),
        );
      },
    );

    if (result == null || result.isEmpty) {
      return;
    }

    if (isHome) {
      await _storageService.setSelectedHomeAddress(result);
    } else {
      await _storageService.setSelectedWorkAddress(result);
    }
    _refreshSettingsFromStorage(shouldNotify: true);
  }

  String _buildTravelSubtitle(bool hasHomeAddress, bool hasWorkAddress) {
    // Si une adresse manque, afficher "Ajouter vos adresses"
    if (!hasHomeAddress || !hasWorkAddress) {
      return 'Ajouter vos adresses';
    }
    // Si les deux adresses sont présentes mais que le temps n'a pas été calculé
    if (_travelTimeInMinutes == null) {
      return 'Cliquer pour calculer';
    }
    // Afficher le temps de trajet calculé avec format adapté
    return _formatTravelTime(_travelTimeInMinutes!);
  }

  String _shortAddress(String address) {
    if (address.isEmpty) return '';
    final commaIndex = address.indexOf(',');
    if (commaIndex == -1) {
      return address;
    }
    return address.substring(0, commaIndex);
  }

  void _showNotificationPermissionWarning() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Autorise les notifications WazeUp dans les réglages pour recevoir tes rappels et réveils.',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: Colors.orangeAccent,
      ),
    );
  }
}
