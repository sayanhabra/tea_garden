import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tea_garden_project/features/health_center/presentation/pages/attendance_page.dart';
import 'package:tea_garden_project/features/health_center/presentation/pages/profile_page.dart';
import 'package:tea_garden_project/features/health_center/presentation/services/health_session_service.dart';
import 'package:tea_garden_project/shared/utils/responsive_utils.dart';
import 'package:tea_garden_project/shared/widgets/app_text.dart';

class RoleDashboardPage extends StatefulWidget {
  const RoleDashboardPage({super.key, required this.role});

  final String role;

  @override
  State<RoleDashboardPage> createState() => _RoleDashboardPageState();
}

class _RoleDashboardPageState extends State<RoleDashboardPage> {
  static const Duration _autoLogoutDuration = Duration(
    minutes: 5,
  ); // Temporary demo value

  int _currentIndex = 0;
  DateTime? _loginTime;
  bool _canLogout = false;
  bool _autoLogoutTriggered = false;
  Timer? _ticker;
  final ImagePicker _imagePicker = ImagePicker();
  final TextEditingController _stockQtyController = TextEditingController();
  final TextEditingController _stockBatchController = TextEditingController();
  final TextEditingController _doctorPatientsVisitedController =
      TextEditingController();
  String _doctorAttendanceFilter = 'Week';
  String _doctorNursePresent = 'Yes';
  String _doctorHygiene = 'Yes';
  final List<_DoctorEntryExitRecord> _doctorExitRecords =
      <_DoctorEntryExitRecord>[];
  final Map<int, String> _selectedMedicines = <int, String>{};
  final Map<int, TextEditingController> _medicineQtyControllers =
      <int, TextEditingController>{};
  final Map<int, List<String>> _addedMedicines = <int, List<String>>{};
  final Map<int, String?> _prescriptionImages = <int, String?>{};
  final Map<int, String?> _virtualPrescriptions = <int, String?>{};
  String _selectedStockMedicine = 'Paracetamol';
  DateTime? _stockMedicineDate;
  DateTime? _stockExpiryDate;
  final List<_StockRequisition> _requisitionList = <_StockRequisition>[
    const _StockRequisition(name: 'ORS', requestedQty: 20, status: 'Pending'),
    const _StockRequisition(
      name: 'Cough Syrup',
      requestedQty: 10,
      status: 'Approved',
    ),
    const _StockRequisition(
      name: 'Amoxicillin',
      requestedQty: 15,
      status: 'Pending',
    ),
  ];
  final List<_LowStockMedicine> _lowStockMedicines = <_LowStockMedicine>[
    const _LowStockMedicine(name: 'Paracetamol', availableQty: 3),
    const _LowStockMedicine(name: 'Vitamin C', availableQty: 2),
    const _LowStockMedicine(name: 'ORS', availableQty: 4),
  ];
  final List<_FreshStockEntry> _freshStockEntries = <_FreshStockEntry>[];
  final List<_DoctorQueuePatient> _doctorQueuePatients =
      const <_DoctorQueuePatient>[
        _DoctorQueuePatient(name: 'Haren Tanti', token: 'Q-01', issue: 'Fever'),
        _DoctorQueuePatient(name: 'Mina Das', token: 'Q-02', issue: 'Cough'),
        _DoctorQueuePatient(
          name: 'Raju Oraon',
          token: 'Q-03',
          issue: 'Headache',
        ),
        _DoctorQueuePatient(
          name: 'Purnima Boro',
          token: 'Q-04',
          issue: 'Skin rash',
        ),
      ];
  final List<_DoctorAttendanceRecord> _doctorWeekAttendance =
      const <_DoctorAttendanceRecord>[
        _DoctorAttendanceRecord(
          date: '12/03/2026',
          inTime: '08:43 AM',
          outTime: '--',
          status: 'Present',
        ),
        _DoctorAttendanceRecord(
          date: '11/03/2026',
          inTime: '08:45 AM',
          outTime: '05:06 PM',
          status: 'Present',
        ),
        _DoctorAttendanceRecord(
          date: '10/03/2026',
          inTime: '08:42 AM',
          outTime: '05:11 PM',
          status: 'Present',
        ),
        _DoctorAttendanceRecord(
          date: '09/03/2026',
          inTime: '--',
          outTime: '--',
          status: 'Leave',
        ),
      ];
  final List<_DoctorAttendanceRecord> _doctorMonthAttendance =
      const <_DoctorAttendanceRecord>[
        _DoctorAttendanceRecord(
          date: '12/03/2026',
          inTime: '08:43 AM',
          outTime: '--',
          status: 'Present',
        ),
        _DoctorAttendanceRecord(
          date: '11/03/2026',
          inTime: '08:45 AM',
          outTime: '05:06 PM',
          status: 'Present',
        ),
        _DoctorAttendanceRecord(
          date: '10/03/2026',
          inTime: '08:42 AM',
          outTime: '05:11 PM',
          status: 'Present',
        ),
        _DoctorAttendanceRecord(
          date: '09/03/2026',
          inTime: '--',
          outTime: '--',
          status: 'Leave',
        ),
        _DoctorAttendanceRecord(
          date: '08/03/2026',
          inTime: '08:41 AM',
          outTime: '05:02 PM',
          status: 'Present',
        ),
      ];

  final List<_NursePatient> _nursePatients = const <_NursePatient>[
    _NursePatient(
      name: 'Rina Das',
      address: 'Ward 3, Tea Estate Quarters',
      imagePath: 'assets/images/user.png',
    ),
    _NursePatient(
      name: 'Manoj Tanti',
      address: 'Line 5, North Tea Garden',
      imagePath: 'assets/images/user.png',
    ),
    _NursePatient(
      name: 'Pallabi Oraon',
      address: 'Near Health Center Block B',
      imagePath: 'assets/images/user.png',
    ),
  ];
  final List<_NurseHomeTask> _nurseHomeTasks = const <_NurseHomeTask>[
    _NurseHomeTask(title: 'Dressing for Ward 3 patients', status: 'Pending'),
    _NurseHomeTask(
      title: 'BP check for elderly workers',
      status: 'In Progress',
    ),
    _NurseHomeTask(title: 'Follow-up call for fever cases', status: 'Done'),
  ];
  final List<_NurseAlertItem> _nurseAlertItems = const <_NurseAlertItem>[
    _NurseAlertItem(
      text: '2 high-priority patients need review',
      icon: Icons.priority_high_rounded,
      color: Color(0xFFDC2626),
    ),
    _NurseAlertItem(
      text: '3 medicines are below stock threshold',
      icon: Icons.medication_liquid_rounded,
      color: Color(0xFFD97706),
    ),
    _NurseAlertItem(
      text: '1 prescription is pending image upload',
      icon: Icons.upload_file_rounded,
      color: Color(0xFF2563EB),
    ),
  ];

  bool get _isDoctor => widget.role == HealthSessionService.doctorRole;

  @override
  void initState() {
    super.initState();
    if (_isDoctor) {
      _loadDoctorExitRecords().then((_) => _loadSession());
    } else {
      _loadSession();
    }
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _refreshLogoutAvailability();
      _checkAutoLogout();
    });
    for (int i = 0; i < _nursePatients.length; i++) {
      _selectedMedicines[i] = 'Paracetamol';
      _medicineQtyControllers[i] = TextEditingController(text: '1');
      _addedMedicines[i] = <String>[];
      _prescriptionImages[i] = null;
      _virtualPrescriptions[i] = null;
    }
  }

  Widget _buildDoctorExitConfirmationCard() {
    final String entryTimeText = _loginTime == null
        ? '--'
        : TimeOfDay.fromDateTime(_loginTime!).format(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _sectionHeader('Exit Confirmation', Icons.assignment_turned_in_rounded),
        SizedBox(height: ResponsiveUtils.h(10)),
        _doctorFormRow(
          label: 'Entry Time',
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              color: const Color(0xFFF8FAFC),
            ),
            child: AppText(entryTimeText),
          ),
        ),
        SizedBox(height: ResponsiveUtils.h(8)),
        _doctorFormRow(
          label: 'Nurse Present',
          child: _yesNoDropdown(
            value: _doctorNursePresent,
            onChanged: (String value) =>
                setState(() => _doctorNursePresent = value),
          ),
        ),
        SizedBox(height: ResponsiveUtils.h(8)),
        _doctorFormRow(
          label: 'Hygiene',
          child: _yesNoDropdown(
            value: _doctorHygiene,
            onChanged: (String value) => setState(() => _doctorHygiene = value),
          ),
        ),
        SizedBox(height: ResponsiveUtils.h(8)),
        _doctorFormRow(
          label: 'Patients Visited Today',
          child: TextField(
            controller: _doctorPatientsVisitedController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: '0',
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
          ),
        ),
        SizedBox(height: ResponsiveUtils.h(10)),
        AppText(
          'Exit unlock: after 2 minutes from login (temporary)',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: const Color(0xFF64748B)),
        ),
        SizedBox(height: ResponsiveUtils.h(10)),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _submitDoctorExitConfirmation,
            icon: const Icon(Icons.check_circle_outline_rounded),
            label: AppText(
              _canLogout ? 'Submit Exit Confirmation' : 'Exit Locked',
            ),
          ),
        ),
        SizedBox(height: ResponsiveUtils.h(12)),
        _buildDoctorSubmittedDataView(),
      ],
    );
  }

  Widget _doctorFormRow({required String label, required Widget child}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          flex: 4,
          child: AppText(
            '$label:',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: const Color(0xFF0F172A),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(flex: 5, child: child),
      ],
    );
  }

  Widget _yesNoDropdown({
    required String value,
    required ValueChanged<String> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
      ),
      items: const <String>['Yes', 'No']
          .map(
            (String e) => DropdownMenuItem<String>(value: e, child: AppText(e)),
          )
          .toList(),
      onChanged: (String? v) {
        if (v == null) return;
        onChanged(v);
      },
    );
  }

  Future<void> _submitDoctorExitConfirmation() async {
    if (_doctorPatientsVisitedController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: AppText('Enter patients visited count.')),
      );
      return;
    }

    final int? patientCount = int.tryParse(
      _doctorPatientsVisitedController.text.trim(),
    );
    if (patientCount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: AppText('Enter valid number of patients visited.'),
        ),
      );
      return;
    }

    Timer? countdownTimer;
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            final DateTime now = DateTime.now();
            final DateTime? login = _loginTime;
            final Duration unlockAfter =
                HealthSessionService.logoutUnlockDuration(widget.role);
            final Duration elapsed = login == null
                ? Duration.zero
                : now.difference(login);
            final Duration remaining = elapsed >= unlockAfter
                ? Duration.zero
                : unlockAfter - elapsed;
            final bool canSubmitNow = remaining == Duration.zero;

            countdownTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
              if (!mounted || !Navigator.of(dialogContext).canPop()) return;
              setModalState(() {});
            });

            String twoDigits(int value) => value.toString().padLeft(2, '0');
            final String mm = twoDigits(remaining.inMinutes.remainder(60));
            final String ss = twoDigits(remaining.inSeconds.remainder(60));

            return AlertDialog(
              title: const AppText('Exit Confirmation'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const AppText(
                    'Submit doctor entry/exit confirmation details?',
                  ),
                  SizedBox(height: ResponsiveUtils.h(10)),
                  AppText(
                    canSubmitNow
                        ? 'Exit unlocked, you can submit now.'
                        : 'Exit unlock timer: $mm:$ss',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: canSubmitNow
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFD97706),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const AppText('No'),
                ),
                ElevatedButton(
                  onPressed: canSubmitNow
                      ? () => Navigator.of(context).pop(true)
                      : null,
                  child: AppText(canSubmitNow ? 'Yes' : 'Locked'),
                ),
              ],
            );
          },
        );
      },
    );
    countdownTimer?.cancel();

    if (confirm != true) return;
    if (!mounted) return;

    final DateTime now = DateTime.now();
    final String dateLabel = _formatDateLabel(now);
    final String entryTime = _loginTime == null
        ? '--'
        : TimeOfDay.fromDateTime(_loginTime!).format(context);
    final String exitTime = TimeOfDay.now().format(context);

    setState(() {
      final int idx = _doctorExitRecords.indexWhere(
        (_DoctorEntryExitRecord record) => record.dateLabel == dateLabel,
      );

      final _DoctorEntryExitRecord newRecord = _DoctorEntryExitRecord(
        dateLabel: dateLabel,
        entryTime: idx >= 0 ? _doctorExitRecords[idx].entryTime : entryTime,
        exitTime: exitTime,
        nursePresent: _doctorNursePresent,
        hygiene: _doctorHygiene,
        patientsVisited: patientCount,
      );

      if (idx >= 0) {
        _doctorExitRecords[idx] = newRecord;
      } else {
        _doctorExitRecords.insert(0, newRecord);
      }
      _doctorPatientsVisitedController.clear();
    });
    await _persistDoctorExitRecords();
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: AppText('Exit confirmation submitted successfully.'),
      ),
    );
  }

  Future<void> _loadDoctorExitRecords() async {
    final List<Map<String, dynamic>> raw =
        await HealthSessionService.getDoctorEntryExitRecords();
    if (!mounted) return;
    setState(() {
      _doctorExitRecords
        ..clear()
        ..addAll(raw.map(_DoctorEntryExitRecord.fromMap));
    });
  }

  Future<void> _persistDoctorExitRecords() {
    return HealthSessionService.saveDoctorEntryExitRecords(
      _doctorExitRecords.map((e) => e.toMap()).toList(),
    );
  }

  Widget _buildDoctorSubmittedDataView() {
    if (_doctorExitRecords.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(ResponsiveUtils.w(10)),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          color: const Color(0xFFF8FAFC),
        ),
        child: const AppText('No confirmation submitted yet.'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppText(
          'Submitted Data View',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
        SizedBox(height: ResponsiveUtils.h(8)),
        ..._doctorExitRecords.take(3).map((_DoctorEntryExitRecord record) {
          return Container(
            width: double.infinity,
            margin: EdgeInsets.only(bottom: ResponsiveUtils.h(8)),
            padding: EdgeInsets.all(ResponsiveUtils.w(10)),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              color: Colors.white,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppText(
                  'Date: ${record.dateLabel}  |  Entry: ${record.entryTime}  |  Exit: ${record.exitTime}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF64748B),
                  ),
                ),
                SizedBox(height: ResponsiveUtils.h(4)),
                AppText(
                  'Nurse: ${record.nursePresent}  |  Hygiene: ${record.hygiene}  |  Patients: ${record.patientsVisited}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  List<Widget> _buildDoctorQueueList() {
    return List<Widget>.generate(_doctorQueuePatients.length, (int i) {
      final _DoctorQueuePatient item = _doctorQueuePatients[i];
      return Padding(
        padding: EdgeInsets.only(bottom: ResponsiveUtils.h(8)),
        child: _glassCard(
          child: Row(
            children: <Widget>[
              CircleAvatar(
                radius: ResponsiveUtils.w(18),
                backgroundImage: const AssetImage('assets/images/user.png'),
              ),
              SizedBox(width: ResponsiveUtils.w(10)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    AppText(
                      item.name,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    AppText(
                      'Issue: ${item.issue}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              AppText(
                item.token,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: const Color(0xFF0F766E),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _attendanceFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: AppText(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: const Color(0xFF0F766E).withValues(alpha: 0.16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }

  List<Widget> _buildDoctorAttendanceRows() {
    final List<_DoctorAttendanceRecord> records =
        _doctorAttendanceFilter == 'Week'
        ? _doctorWeekAttendance
        : _doctorMonthAttendance;

    return List<Widget>.generate(records.length, (int index) {
      final _DoctorAttendanceRecord row = records[index];
      final Color statusColor = row.status == 'Present'
          ? const Color(0xFF16A34A)
          : const Color(0xFFD97706);
      return Padding(
        padding: EdgeInsets.only(bottom: ResponsiveUtils.h(8)),
        child: _glassCard(
          child: Row(
            children: <Widget>[
              const Icon(Icons.badge_rounded, color: Color(0xFF0F766E)),
              SizedBox(width: ResponsiveUtils.w(10)),
              Expanded(child: AppText(row.date)),
              Expanded(child: AppText('In ${row.inTime}')),
              Expanded(child: AppText('Out ${row.outTime}')),
              AppText(
                row.status,
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _stockQtyController.dispose();
    _stockBatchController.dispose();
    _doctorPatientsVisitedController.dispose();
    for (final TextEditingController controller
        in _medicineQtyControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadSession() async {
    final DateTime? login = await HealthSessionService.getLoginTime(
      widget.role,
    );
    final Duration unlockAfter = HealthSessionService.logoutUnlockDuration(
      widget.role,
    );
    final bool canLogout =
        login != null && DateTime.now().difference(login) >= unlockAfter;
    final bool addedEntry = _isDoctor && login != null
        ? _ensureDoctorEntrySaved(login)
        : false;
    if (!mounted) return;
    setState(() {
      _loginTime = login;
      _canLogout = canLogout;
    });
    if (addedEntry) {
      await _persistDoctorExitRecords();
    }
    await _checkAutoLogout();
  }

  bool _ensureDoctorEntrySaved(DateTime login) {
    final String dateLabel = _formatDateLabel(login);
    final String entryTime = TimeOfDay.fromDateTime(login).format(context);
    final int idx = _doctorExitRecords.indexWhere(
      (_DoctorEntryExitRecord record) => record.dateLabel == dateLabel,
    );
    if (idx >= 0) return false;
    _doctorExitRecords.insert(
      0,
      _DoctorEntryExitRecord(
        dateLabel: dateLabel,
        entryTime: entryTime,
        exitTime: '--',
        nursePresent: '--',
        hygiene: '--',
        patientsVisited: 0,
      ),
    );
    return true;
  }

  String _formatDateLabel(DateTime value) {
    final String dd = value.day.toString().padLeft(2, '0');
    final String mm = value.month.toString().padLeft(2, '0');
    final String yyyy = value.year.toString();
    return '$dd/$mm/$yyyy';
  }

  void _refreshLogoutAvailability() {
    final DateTime? login = _loginTime;
    if (login == null) return;

    final Duration unlockAfter = HealthSessionService.logoutUnlockDuration(
      widget.role,
    );
    final bool shouldUnlock = DateTime.now().difference(login) >= unlockAfter;

    if (shouldUnlock != _canLogout && mounted) {
      setState(() {
        _canLogout = shouldUnlock;
      });
    }
  }

  Future<void> _checkAutoLogout() async {
    if (_autoLogoutTriggered) return;
    final DateTime? login = _loginTime;
    if (login == null) return;

    final bool shouldAutoLogout =
        DateTime.now().difference(login) >= _autoLogoutDuration;
    if (!shouldAutoLogout) return;

    _autoLogoutTriggered = true;
    await HealthSessionService.markLogout(widget.role);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: AppText('Session expired. Auto logout triggered.'),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) return;
        final bool shouldClose = await _showExitDialog();
        if (!mounted) return;
        if (shouldClose) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        drawer: _buildDrawer(context),
        backgroundColor: const Color(0xFFF2F7F8),
        floatingActionButton: (!_isDoctor && _currentIndex == 2)
            ? FloatingActionButton.extended(
                onPressed: _showAddStockBottomSheet,
                icon: const Icon(Icons.add_rounded),
                label: const AppText('Add Medicine'),
              )
            : null,
        body: SafeArea(child: _buildBody(context)),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.fromLTRB(
            ResponsiveUtils.w(16),
            0,
            ResponsiveUtils.w(16),
            ResponsiveUtils.h(14),
          ),
          child: _FloatingNavBar(
            items: _isDoctor
                ? const <_NavItem>[
                    _NavItem(label: 'Home', icon: Icons.home_rounded),
                    _NavItem(label: 'Attendance', icon: Icons.badge_rounded),
                    _NavItem(label: 'Queue', icon: Icons.people_alt_rounded),
                  ]
                : const <_NavItem>[
                    _NavItem(label: 'Dashboard', icon: Icons.dashboard_rounded),
                    _NavItem(label: 'Patient', icon: Icons.people_alt_rounded),
                    _NavItem(label: 'Stock', icon: Icons.medication_rounded),
                  ],
            currentIndex: _currentIndex,
            onTap: (int i) => setState(() => _currentIndex = i),
          ),
        ),
      ),
    );
  }

  Future<bool> _showExitDialog() async {
    final bool? answer = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const AppText('Exit Dashboard'),
          content: const AppText('Are you want to back?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const AppText('No'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const AppText('Yes'),
            ),
          ],
        );
      },
    );
    return answer ?? false;
  }

  Widget _buildBody(BuildContext context) {
    final String name = _isDoctor ? 'Dr. Amit Roy' : 'Nurse Ananya Paul';
    final String postedAt = _loginTime == null
        ? '--'
        : TimeOfDay.fromDateTime(_loginTime!).format(context);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        ResponsiveUtils.w(16),
        ResponsiveUtils.w(16),
        ResponsiveUtils.w(16),
        (!_isDoctor && _currentIndex == 2)
            ? ResponsiveUtils.h(120)
            : ResponsiveUtils.h(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Builder(
            builder: (BuildContext context) => Row(
              children: <Widget>[
                IconButton(
                  onPressed: () => Scaffold.of(context).openDrawer(),
                  icon: const Icon(
                    Icons.menu_rounded,
                    color: Color(0xFF0F172A),
                  ),
                ),
                AppText(
                  _isDoctor ? 'Doctor Dashboard' : 'Nurse Dashboard',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: const Color(0xFF0F172A),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: ResponsiveUtils.h(10)),
          _glassCard(
            child: Row(
              children: <Widget>[
                CircleAvatar(
                  radius: ResponsiveUtils.w(30),
                  backgroundImage: AssetImage(
                    _isDoctor
                        ? 'assets/images/doctor.png'
                        : 'assets/images/nurse.png',
                  ),
                ),
                SizedBox(width: ResponsiveUtils.w(12)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      AppText(
                        name,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      AppText(
                        'Posted at: $postedAt',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: ResponsiveUtils.h(12)),
          ..._tabSections(),
        ],
      ),
    );
  }

  List<Widget> _tabSections() {
    if (_isDoctor) {
      final String loginTimeText = _loginTime == null
          ? '--'
          : TimeOfDay.fromDateTime(_loginTime!).format(context);
      final String logoutStatus = _canLogout ? 'Enabled' : 'Locked < 2m';

      switch (_currentIndex) {
        case 0:
          return <Widget>[
            _glassCard(
              child: _sectionHeader(
                'Doctor Daily Status',
                Icons.dashboard_rounded,
              ),
            ),
            SizedBox(height: ResponsiveUtils.h(10)),
            _buildStatsGrid(<_StatItem>[
              _StatItem(
                label: 'Login Time',
                value: loginTimeText,
                icon: Icons.login_rounded,
              ),
              const _StatItem(
                label: 'Logout Window',
                value: 'After 2 min',
                icon: Icons.timer_outlined,
              ),
            ]),
            SizedBox(height: ResponsiveUtils.h(10)),
            _glassCard(child: _buildDoctorExitConfirmationCard()),
          ];
        case 1:
          return <Widget>[
            _glassCard(
              child: _sectionHeader('Attendance', Icons.badge_rounded),
            ),
            SizedBox(height: ResponsiveUtils.h(10)),
            _buildStatsGrid(<_StatItem>[
              const _StatItem(
                label: 'Today',
                value: 'Present',
                icon: Icons.today_rounded,
              ),
              _StatItem(
                label: 'In Time',
                value: loginTimeText,
                icon: Icons.login_rounded,
              ),
              const _StatItem(
                label: 'Out Time',
                value: '05:14 PM',
                icon: Icons.logout_rounded,
              ),
              const _StatItem(
                label: 'Leave',
                value: '1',
                icon: Icons.event_busy_rounded,
              ),
            ]),
            SizedBox(height: ResponsiveUtils.h(10)),
            Row(
              children: <Widget>[
                _attendanceFilterChip(
                  label: 'Week',
                  selected: _doctorAttendanceFilter == 'Week',
                  onTap: () => setState(() => _doctorAttendanceFilter = 'Week'),
                ),
                SizedBox(width: ResponsiveUtils.w(8)),
                _attendanceFilterChip(
                  label: 'Month',
                  selected: _doctorAttendanceFilter == 'Month',
                  onTap: () =>
                      setState(() => _doctorAttendanceFilter = 'Month'),
                ),
              ],
            ),
            SizedBox(height: ResponsiveUtils.h(10)),
            ..._buildDoctorAttendanceRows(),
            SizedBox(height: ResponsiveUtils.h(8)),
            _glassCard(child: _bullet('Logout status: $logoutStatus')),
          ];
        default:
          return <Widget>[
            _glassCard(
              child: _sectionHeader('Patient Queue', Icons.people_alt_rounded),
            ),
            SizedBox(height: ResponsiveUtils.h(10)),
            ..._buildDoctorQueueList(),
          ];
      }
    }

    switch (_currentIndex) {
      case 0:
        return <Widget>[
          _buildStatsGrid(const <_StatItem>[
            _StatItem(
              label: 'Total Patient',
              value: '31',
              assetPath: 'assets/images/patient.png',
            ),
            _StatItem(
              label: 'Pending Case',
              value: '4',
              assetPath: 'assets/images/prescription.png',
            ),
            _StatItem(
              label: 'Medicine Low',
              value: '5',
              assetPath: 'assets/images/medicine.png',
            ),
          ]),
          SizedBox(height: ResponsiveUtils.h(10)),
          _glassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _sectionHeader('Quick Access', Icons.bolt_rounded),
                SizedBox(height: ResponsiveUtils.h(10)),
                _buildNurseQuickActionGrid(),
              ],
            ),
          ),
          SizedBox(height: ResponsiveUtils.h(10)),
          _glassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _sectionHeader('Today Snapshot', Icons.query_stats_rounded),
                SizedBox(height: ResponsiveUtils.h(8)),
                _buildNurseSnapshotGrid(),
              ],
            ),
          ),
          SizedBox(height: ResponsiveUtils.h(10)),
          _glassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _sectionHeader(
                  'Alerts Overview',
                  Icons.notification_important_rounded,
                ),
                SizedBox(height: ResponsiveUtils.h(8)),
                _buildNurseAlertStrip(),
              ],
            ),
          ),
        ];
      case 1:
        return <Widget>[
          _glassCard(
            child: _sectionHeader(
              'Patient Records',
              Icons.assignment_ind_rounded,
            ),
          ),
          SizedBox(height: ResponsiveUtils.h(10)),
          ..._buildNursePatientTreatmentCards(),
        ];
      default:
        return <Widget>[
          _glassCard(
            child: _imageSectionHeader(
              title: 'Medicine Stock',
              imagePath: 'assets/images/medical-storage.png',
            ),
          ),
          SizedBox(height: ResponsiveUtils.h(10)),
          _buildStatsGrid(<_StatItem>[
            _StatItem(
              label: 'Low Stock Items',
              value: '${_lowStockMedicines.length}',
              assetPath: 'assets/images/pills.png',
            ),
            _StatItem(
              label: 'Requisition List',
              value: '${_requisitionList.length}',
              assetPath: 'assets/images/medical-storage.png',
            ),
            _StatItem(
              label: 'Fresh Added',
              value: '${_freshStockEntries.length}',
              icon: Icons.add_box_rounded,
            ),
            const _StatItem(
              label: 'Expiry Alerts',
              value: '2',
              assetPath: 'assets/images/medicine.png',
            ),
          ]),
          SizedBox(height: ResponsiveUtils.h(10)),
          _glassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _sectionHeader('Requisition List', Icons.list_alt_rounded),
                SizedBox(height: ResponsiveUtils.h(10)),
                ..._buildRequisitionList(),
              ],
            ),
          ),
          SizedBox(height: ResponsiveUtils.h(10)),
          _glassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _sectionHeader(
                  'Low Stock Medicines',
                  Icons.warning_amber_rounded,
                ),
                SizedBox(height: ResponsiveUtils.h(10)),
                ..._buildLowStockList(),
              ],
            ),
          ),
          SizedBox(height: ResponsiveUtils.h(10)),
          _glassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _sectionHeader(
                  'Fresh Medicine Added',
                  Icons.add_circle_rounded,
                ),
                SizedBox(height: ResponsiveUtils.h(8)),
                AppText(
                  'Use floating button to add medicine with date, expiry, batch and quantity.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF64748B),
                  ),
                ),
                if (_freshStockEntries.isNotEmpty) ...<Widget>[
                  SizedBox(height: ResponsiveUtils.h(10)),
                  ..._buildFreshStockList(),
                ] else ...<Widget>[
                  SizedBox(height: ResponsiveUtils.h(8)),
                  const AppText('No fresh medicine added yet.'),
                ],
              ],
            ),
          ),
        ];
    }
  }

  Widget _buildNurseQuickActionGrid() {
    final List<_NurseQuickActionItem> actions = <_NurseQuickActionItem>[
      const _NurseQuickActionItem(
        label: 'New Record',
        icon: Icons.note_add_rounded,
        gradient: <Color>[Color(0xFFECFEFF), Color(0xFFCFFAFE)],
      ),
      const _NurseQuickActionItem(
        label: 'Add Rx',
        icon: Icons.receipt_long_rounded,
        gradient: <Color>[Color(0xFFF0FDF4), Color(0xFFDCFCE7)],
      ),
      const _NurseQuickActionItem(
        label: 'Request Stock',
        icon: Icons.inventory_2_rounded,
        gradient: <Color>[Color(0xFFFFF7ED), Color(0xFFFEE2E2)],
      ),
      const _NurseQuickActionItem(
        label: 'Emergency',
        icon: Icons.emergency_rounded,
        gradient: <Color>[Color(0xFFFEF2F2), Color(0xFFFECACA)],
      ),
    ];

    return GridView.builder(
      itemCount: actions.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 2.2,
      ),
      itemBuilder: (BuildContext context, int index) {
        final _NurseQuickActionItem action = actions[index];
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: AppText('${action.label} action tapped')),
            );
          },
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.w(10),
              vertical: ResponsiveUtils.h(8),
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: action.gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFDDE7F3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(action.icon, size: 18, color: const Color(0xFF0F766E)),
                SizedBox(width: ResponsiveUtils.w(6)),
                Flexible(
                  child: AppText(
                    action.label,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNurseSnapshotGrid() {
    final int doneCount = _nurseHomeTasks
        .where((e) => e.status == 'Done')
        .length;
    final int pendingCount = _nurseHomeTasks
        .where((e) => e.status == 'Pending')
        .length;
    final int inProgressCount = _nurseHomeTasks
        .where((e) => e.status == 'In Progress')
        .length;
    final int alertCount = _nurseAlertItems.length;

    final List<_StatItem> snapshotItems = <_StatItem>[
      _StatItem(
        label: 'Done Tasks',
        value: '$doneCount',
        icon: Icons.check_circle_rounded,
      ),
      _StatItem(
        label: 'Pending',
        value: '$pendingCount',
        icon: Icons.pending_actions_rounded,
      ),
      _StatItem(
        label: 'In Progress',
        value: '$inProgressCount',
        icon: Icons.timelapse_rounded,
      ),
      _StatItem(
        label: 'Alerts',
        value: '$alertCount',
        icon: Icons.warning_amber_rounded,
      ),
    ];

    return GridView.builder(
      itemCount: snapshotItems.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        mainAxisExtent: 108,
      ),
      itemBuilder: (BuildContext context, int index) =>
          _StatTile(item: snapshotItems[index]),
    );
  }

  Widget _buildNurseAlertStrip() {
    return Column(
      children: _nurseAlertItems.map((_NurseAlertItem alert) {
        return Container(
          width: double.infinity,
          margin: EdgeInsets.only(bottom: ResponsiveUtils.h(8)),
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveUtils.w(10),
            vertical: ResponsiveUtils.h(9),
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: <Widget>[
              Icon(alert.icon, color: alert.color, size: 18),
              SizedBox(width: ResponsiveUtils.w(8)),
              Expanded(
                child: AppText(
                  alert.text,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  List<Widget> _buildNursePatientTreatmentCards() {
    return List<Widget>.generate(_nursePatients.length, (int i) {
      final _NursePatient patient = _nursePatients[i];
      final List<String> medicines = _addedMedicines[i] ?? <String>[];

      return Padding(
        padding: EdgeInsets.only(bottom: ResponsiveUtils.h(12)),
        child: _glassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  CircleAvatar(
                    radius: ResponsiveUtils.w(22),
                    backgroundImage: AssetImage(patient.imagePath),
                  ),
                  SizedBox(width: ResponsiveUtils.w(10)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        AppText(
                          patient.name,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF0F172A),
                              ),
                        ),
                        AppText(
                          patient.address,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: const Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: ResponsiveUtils.h(12)),
              OutlinedButton.icon(
                onPressed: () => _capturePrescriptionImage(i),
                icon: const Icon(Icons.camera_alt_rounded),
                label: AppText(
                  _prescriptionImages[i] == null
                      ? 'Add Prescription Image'
                      : 'Retake Prescription Image',
                ),
              ),
              if (_prescriptionImages[i] != null) ...<Widget>[
                SizedBox(height: ResponsiveUtils.h(10)),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(_prescriptionImages[i]!),
                    width: double.infinity,
                    height: ResponsiveUtils.h(150),
                    fit: BoxFit.cover,
                  ),
                ),
              ],
              SizedBox(height: ResponsiveUtils.h(12)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    flex: 5,
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedMedicines[i],
                      items:
                          const <String>[
                            'Paracetamol',
                            'Amoxicillin',
                            'ORS',
                            'Vitamin C',
                            'Cough Syrup',
                          ].map((String medicine) {
                            return DropdownMenuItem<String>(
                              value: medicine,
                              child: AppText(medicine),
                            );
                          }).toList(),
                      onChanged: (String? value) {
                        if (value == null) return;
                        setState(() => _selectedMedicines[i] = value);
                      },
                      decoration: InputDecoration(
                        labelText: 'Select Medicine',
                        prefixIcon: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Image.asset(
                            'assets/images/medicine.png',
                            width: 16,
                            height: 16,
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                      ),
                    ),
                  ),
                  SizedBox(width: ResponsiveUtils.w(8)),
                  SizedBox(
                    width: ResponsiveUtils.w(90),
                    child: TextField(
                      controller: _medicineQtyControllers[i],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        labelText: 'Qty',
                        hintText: '0',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: ResponsiveUtils.h(8)),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () => _addMedicine(i),
                  child: const AppText('Add'),
                ),
              ),
              SizedBox(height: ResponsiveUtils.h(8)),
              if (medicines.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: medicines.map((String medicine) {
                    return Chip(
                      label: AppText(medicine),
                      avatar: const Icon(
                        Icons.medication_rounded,
                        size: 16,
                        color: Color(0xFF0F766E),
                      ),
                      onDeleted: () {
                        setState(() => _addedMedicines[i]!.remove(medicine));
                      },
                    );
                  }).toList(),
                )
              else
                AppText(
                  'No medicines added yet.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF64748B),
                  ),
                ),
              SizedBox(height: ResponsiveUtils.h(12)),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _submitVirtualPrescription(i),
                  icon: const Icon(Icons.send_rounded),
                  label: const AppText('Submit & Send WhatsApp'),
                ),
              ),
              if (_virtualPrescriptions[i] != null) ...<Widget>[
                SizedBox(height: ResponsiveUtils.h(10)),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(ResponsiveUtils.w(10)),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6FFFA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF99F6E4)),
                  ),
                  child: AppText(
                    _virtualPrescriptions[i]!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF134E4A),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    });
  }

  Future<void> _capturePrescriptionImage(int patientIndex) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
        preferredCameraDevice: CameraDevice.rear,
      );
      if (image == null || !mounted) return;
      setState(() {
        _prescriptionImages[patientIndex] = image.path;
      });
    } on PlatformException catch (e) {
      if (!mounted) return;
      final String message = switch (e.code) {
        'camera_access_denied' =>
          'Camera permission denied. Please allow camera access.',
        'camera_access_restricted' =>
          'Camera access is restricted on this device.',
        'camera_access_denied_without_prompt' =>
          'Camera permission permanently denied. Enable it from settings.',
        _ => 'Unable to open camera. Please try again.',
      };
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText(message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: AppText('Something went wrong while opening camera.'),
        ),
      );
    }
  }

  void _addMedicine(int patientIndex) {
    final String selected = _selectedMedicines[patientIndex] ?? 'Paracetamol';
    final TextEditingController qtyController =
        _medicineQtyControllers[patientIndex] ??
        TextEditingController(text: '0');
    final String qtyRaw = qtyController.text.trim();
    final int? qty = int.tryParse(qtyRaw);
    if (qty == null || qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: AppText('Enter valid medicine quantity.')),
      );
      return;
    }
    final String selectedWithQty = '$selected x$qty';
    final List<String> current = _addedMedicines[patientIndex] ?? <String>[];
    current.removeWhere((String item) => item.startsWith('$selected x'));
    setState(() {
      current.add(selectedWithQty);
      qtyController.text = '0';
    });
    _addedMedicines[patientIndex] = current;
  }

  Future<void> _submitVirtualPrescription(int patientIndex) async {
    final _NursePatient patient = _nursePatients[patientIndex];
    final List<String> medicines = _addedMedicines[patientIndex] ?? <String>[];
    final String? imagePath = _prescriptionImages[patientIndex];

    if (imagePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: AppText('Please capture prescription image first.'),
        ),
      );
      return;
    }
    if (medicines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: AppText('Please add at least one medicine.')),
      );
      return;
    }

    final String virtualText =
        'Virtual Prescription for ${patient.name}\n'
        'Address: ${patient.address}\n'
        'Medicines: ${medicines.join(', ')}\n'
        'Status: Ready to share';

    setState(() {
      _virtualPrescriptions[patientIndex] = virtualText;
    });

    final bool send = await _showWhatsAppPopup(patient.name);
    if (!mounted || !send) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: AppText('Prescription sent to WhatsApp for ${patient.name}.'),
      ),
    );
  }

  Future<bool> _showWhatsAppPopup(String patientName) async {
    final bool? result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const AppText('Send to WhatsApp'),
          content: AppText(
            'Virtual prescription is ready for $patientName. Send now?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const AppText('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const AppText('Send'),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  List<Widget> _buildRequisitionList() {
    if (_requisitionList.isEmpty) {
      return <Widget>[const AppText('No requisitions available.')];
    }

    return _requisitionList.map((_StockRequisition item) {
      final Color statusColor = item.status == 'Approved'
          ? const Color(0xFF16A34A)
          : const Color(0xFFD97706);
      return Padding(
        padding: EdgeInsets.only(bottom: ResponsiveUtils.h(8)),
        child: Row(
          children: <Widget>[
            Image.asset(
              'assets/images/medical-storage.png',
              width: 22,
              height: 22,
            ),
            SizedBox(width: ResponsiveUtils.w(8)),
            Expanded(child: AppText('${item.name} - Qty ${item.requestedQty}')),
            AppText(
              item.status,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: statusColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _buildLowStockList() {
    if (_lowStockMedicines.isEmpty) {
      return <Widget>[const AppText('No low stock medicines currently.')];
    }

    return _lowStockMedicines.map((_LowStockMedicine item) {
      return Padding(
        padding: EdgeInsets.only(bottom: ResponsiveUtils.h(8)),
        child: Row(
          children: <Widget>[
            Image.asset('assets/images/pills.png', width: 22, height: 22),
            SizedBox(width: ResponsiveUtils.w(8)),
            Expanded(child: AppText(item.name)),
            AppText(
              'Qty ${item.availableQty}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: const Color(0xFFB91C1C),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _buildFreshStockList() {
    final TextStyle headerStyle = Theme.of(context).textTheme.bodySmall!
        .copyWith(color: const Color(0xFF64748B), fontWeight: FontWeight.w700);
    final List<Widget> rows = <Widget>[
      Row(
        children: <Widget>[
          SizedBox(width: ResponsiveUtils.w(26)),
          Expanded(flex: 3, child: AppText('Medicine', style: headerStyle)),
          Expanded(flex: 2, child: AppText('Date', style: headerStyle)),
          Expanded(flex: 2, child: AppText('Expiry', style: headerStyle)),
          Expanded(flex: 2, child: AppText('Batch', style: headerStyle)),
          Expanded(
            flex: 1,
            child: AppText(
              'Qty',
              textAlign: TextAlign.right,
              style: headerStyle,
            ),
          ),
        ],
      ),
      SizedBox(height: ResponsiveUtils.h(6)),
    ];

    rows.addAll(
      _freshStockEntries.reversed.map((_FreshStockEntry entry) {
        return Padding(
          padding: EdgeInsets.only(bottom: ResponsiveUtils.h(8)),
          child: Row(
            children: <Widget>[
              Image.asset('assets/images/medicine.png', width: 20, height: 20),
              SizedBox(width: ResponsiveUtils.w(6)),
              Expanded(
                flex: 3,
                child: AppText(entry.name, overflow: TextOverflow.ellipsis),
              ),
              Expanded(flex: 2, child: AppText(entry.medicineDate)),
              Expanded(flex: 2, child: AppText(entry.expiryDate)),
              Expanded(
                flex: 2,
                child: AppText(entry.batchNo, overflow: TextOverflow.ellipsis),
              ),
              Expanded(
                flex: 1,
                child: AppText(
                  '${entry.qty}',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF0F172A),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
    return rows;
  }

  Future<void> _showAddStockBottomSheet() async {
    _stockMedicineDate ??= DateTime.now();
    _stockExpiryDate ??= DateTime.now().add(const Duration(days: 180));

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                ResponsiveUtils.w(16),
                ResponsiveUtils.h(8),
                ResponsiveUtils.w(16),
                MediaQuery.of(context).viewInsets.bottom +
                    ResponsiveUtils.h(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AppText(
                    'Add Fresh Medicine Stock',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  SizedBox(height: ResponsiveUtils.h(12)),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedStockMedicine,
                    items:
                        const <String>[
                          'Paracetamol',
                          'Amoxicillin',
                          'ORS',
                          'Vitamin C',
                          'Cough Syrup',
                        ].map((String medicine) {
                          return DropdownMenuItem<String>(
                            value: medicine,
                            child: AppText(medicine),
                          );
                        }).toList(),
                    onChanged: (String? value) {
                      if (value == null) return;
                      setModalState(() => _selectedStockMedicine = value);
                    },
                    decoration: InputDecoration(
                      labelText: 'Medicine',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                    ),
                  ),
                  SizedBox(height: ResponsiveUtils.h(10)),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final DateTime now = DateTime.now();
                            final DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate: _stockMedicineDate ?? now,
                              firstDate: DateTime(now.year - 1),
                              lastDate: DateTime(now.year + 2),
                            );
                            if (picked == null) return;
                            setModalState(() => _stockMedicineDate = picked);
                          },
                          child: AppText(
                            'Date: ${_formatDate(_stockMedicineDate!)}',
                          ),
                        ),
                      ),
                      SizedBox(width: ResponsiveUtils.w(8)),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final DateTime now = DateTime.now();
                            final DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate: _stockExpiryDate ?? now,
                              firstDate: now,
                              lastDate: DateTime(now.year + 5),
                            );
                            if (picked == null) return;
                            setModalState(() => _stockExpiryDate = picked);
                          },
                          child: AppText(
                            'Expiry: ${_formatDate(_stockExpiryDate!)}',
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: ResponsiveUtils.h(10)),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          controller: _stockBatchController,
                          decoration: InputDecoration(
                            labelText: 'Batch',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                          ),
                        ),
                      ),
                      SizedBox(width: ResponsiveUtils.w(8)),
                      Expanded(
                        child: TextField(
                          controller: _stockQtyController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Quantity',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: ResponsiveUtils.h(12)),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _addFreshStock(closeSheet: true),
                      icon: const Icon(Icons.inventory_2_rounded),
                      label: const AppText('Add Stock'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _formatDate(DateTime value) {
    final String dd = value.day.toString().padLeft(2, '0');
    final String mm = value.month.toString().padLeft(2, '0');
    final String yyyy = value.year.toString();
    return '$dd/$mm/$yyyy';
  }

  void _addFreshStock({bool closeSheet = false}) {
    final int? qty = int.tryParse(_stockQtyController.text.trim());
    final String batchNo = _stockBatchController.text.trim();
    final DateTime? medicineDate = _stockMedicineDate;
    final DateTime? expiryDate = _stockExpiryDate;
    if (qty == null || qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: AppText('Enter a valid stock quantity.')),
      );
      return;
    }
    if (batchNo.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: AppText('Enter batch number.')));
      return;
    }
    if (medicineDate == null ||
        expiryDate == null ||
        !expiryDate.isAfter(medicineDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: AppText('Choose valid medicine and expiry dates.'),
        ),
      );
      return;
    }

    setState(() {
      _freshStockEntries.add(
        _FreshStockEntry(
          name: _selectedStockMedicine,
          qty: qty,
          medicineDate: _formatDate(medicineDate),
          expiryDate: _formatDate(expiryDate),
          batchNo: batchNo,
          timeLabel: TimeOfDay.now().format(context),
        ),
      );

      final int idx = _lowStockMedicines.indexWhere(
        (_LowStockMedicine item) => item.name == _selectedStockMedicine,
      );
      if (idx >= 0) {
        final int updated = _lowStockMedicines[idx].availableQty + qty;
        if (updated >= 5) {
          _lowStockMedicines.removeAt(idx);
        } else {
          _lowStockMedicines[idx] = _LowStockMedicine(
            name: _selectedStockMedicine,
            availableQty: updated,
          );
        }
      }
    });

    _stockQtyController.clear();
    _stockBatchController.clear();
    if (closeSheet) {
      Navigator.of(context).pop();
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: AppText('Fresh stock added for $_selectedStockMedicine.'),
      ),
    );
  }

  Widget _bullet(String text) {
    return Row(
      children: <Widget>[
        const Icon(Icons.check_circle_rounded, color: Color(0xFF0F766E)),
        SizedBox(width: ResponsiveUtils.w(8)),
        Expanded(child: AppText(text)),
      ],
    );
  }

  Widget _sectionTitle(String text) {
    return AppText(
      text,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w800,
        color: const Color(0xFF0F172A),
      ),
    );
  }

  Widget _sectionHeader(String text, IconData icon) {
    return Row(
      children: <Widget>[
        Icon(icon, color: const Color(0xFF0F766E)),
        SizedBox(width: ResponsiveUtils.w(8)),
        _sectionTitle(text),
      ],
    );
  }

  Widget _imageSectionHeader({
    required String title,
    required String imagePath,
  }) {
    return Row(
      children: <Widget>[
        Image.asset(imagePath, width: 24, height: 24),
        SizedBox(width: ResponsiveUtils.w(8)),
        _sectionTitle(title),
      ],
    );
  }

  Widget _glassCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(ResponsiveUtils.w(14)),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }

  Widget _buildStatsGrid(List<_StatItem> items) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final bool isSmallPhone = width < 370;
        final bool isTablet = width >= 720;

        final int doctorCrossAxisCount = isTablet ? 3 : 2;
        final int nurseCrossAxisCount = isTablet ? 3 : 2;
        final double doctorTileHeight = isSmallPhone ? 118 : 112;
        final double nurseTileHeight = isSmallPhone ? 128 : 118;
        final double spacing = 8;

        return GridView.builder(
          itemCount: items.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: _isDoctor
                ? doctorCrossAxisCount
                : nurseCrossAxisCount,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            mainAxisExtent: _isDoctor ? doctorTileHeight : nurseTileHeight,
          ),
          itemBuilder: (_, int i) => _StatTile(item: items[i]),
        );
      },
    );
  }

  Drawer _buildDrawer(BuildContext context) {
    final String name = _isDoctor ? 'Dr. Amit Roy' : 'Nurse Ananya Paul';
    final String roleLabel = _isDoctor ? 'Doctor' : 'Nurse';

    return Drawer(
      child: Column(
        children: <Widget>[
          UserAccountsDrawerHeader(
            accountName: AppText(name),
            accountEmail: AppText(roleLabel),
            currentAccountPicture: CircleAvatar(
              backgroundImage: AssetImage(
                _isDoctor
                    ? 'assets/images/doctor.png'
                    : 'assets/images/nurse.png',
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline_rounded),
            title: const AppText('Profile'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProfilePage(role: roleLabel, name: name),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.badge_rounded),
            title: const AppText('Attendance'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => AttendancePage(role: roleLabel, name: name),
                ),
              );
            },
          ),
          const Spacer(),
          if (_isDoctor)
            ListTile(
              leading: Icon(
                Icons.logout_rounded,
                color: _canLogout ? Colors.red : Colors.grey,
              ),
              title: AppText(
                _canLogout ? 'Logout' : 'Logout available after 2 minutes',
              ),
              onTap: _canLogout
                  ? () async {
                      Navigator.of(context).pop();
                      final bool shouldClose = await _showDoctorLogoutDialog();
                      if (!mounted || !shouldClose) return;
                      await HealthSessionService.markLogout(widget.role);
                      if (!mounted) return;
                      SystemNavigator.pop();
                    }
                  : null,
            )
          else
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: Colors.red),
              title: const AppText('Logout'),
              onTap: () async {
                Navigator.of(context).pop();
                final bool shouldClose = await _showNurseLogoutDialog();
                if (!mounted) return;
                if (shouldClose) {
                  SystemNavigator.pop();
                }
              },
            ),
          SizedBox(height: ResponsiveUtils.h(16)),
        ],
      ),
    );
  }

  Future<bool> _showNurseLogoutDialog() async {
    String stockUpdated = 'Yes';
    String handoverDone = 'Yes';
    final TextEditingController servedPatientsController =
        TextEditingController();

    final bool? answer = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return AlertDialog(
              title: const AppText('Nurse Exit Confirmation'),
              content: SizedBox(
                width: ResponsiveUtils.w(300),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      AppText(
                        'Medicine stock updated',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: ResponsiveUtils.h(6)),
                      _yesNoDropdown(
                        value: stockUpdated,
                        onChanged: (String value) {
                          setModalState(() => stockUpdated = value);
                        },
                      ),
                      SizedBox(height: ResponsiveUtils.h(10)),
                      AppText(
                        'Patient handover completed',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: ResponsiveUtils.h(6)),
                      _yesNoDropdown(
                        value: handoverDone,
                        onChanged: (String value) {
                          setModalState(() => handoverDone = value);
                        },
                      ),
                      SizedBox(height: ResponsiveUtils.h(10)),
                      TextField(
                        controller: servedPatientsController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Patients served today',
                          hintText: 'Enter count',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const AppText('No'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final int? served = int.tryParse(
                      servedPatientsController.text.trim(),
                    );
                    if (served == null || served < 0) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: AppText(
                            'Enter valid patients served count.',
                          ),
                        ),
                      );
                      return;
                    }
                    Navigator.of(dialogContext).pop(true);
                  },
                  child: const AppText('Submit & Exit'),
                ),
              ],
            );
          },
        );
      },
    );
    servedPatientsController.dispose();
    return answer ?? false;
  }

  Future<bool> _showDoctorLogoutDialog() async {
    final bool? answer = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const AppText('Doctor Logout'),
          content: const AppText('Do you want to logout and close app?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const AppText('No'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const AppText('Yes'),
            ),
          ],
        );
      },
    );
    return answer ?? false;
  }
}

class _FloatingNavBar extends StatelessWidget {
  const _FloatingNavBar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<_NavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.1),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.18),
            blurRadius: 24,
            spreadRadius: -4,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: List<Widget>.generate(items.length, (int i) {
          final bool selected = i == currentIndex;
          final _NavItem item = items[i];
          return Expanded(
            child: InkWell(
              onTap: () => onTap(i),
              borderRadius: BorderRadius.circular(22),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                padding: EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: selected ? 14 : 10,
                ),
                decoration: BoxDecoration(
                  gradient: selected
                      ? const LinearGradient(
                          colors: <Color>[Color(0xFF0EA5A4), Color(0xFF0F766E)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: selected ? null : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: selected
                      ? <BoxShadow>[
                          BoxShadow(
                            color: const Color(
                              0xFF0F766E,
                            ).withValues(alpha: 0.35),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      item.icon,
                      size: 21,
                      color: selected ? Colors.white : const Color(0xFF475569),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: AppText(
                        item.label,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected
                              ? Colors.white
                              : const Color(0xFF64748B),
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

class _StatItem {
  const _StatItem({
    required this.label,
    required this.value,
    this.icon,
    this.assetPath,
  });

  final String label;
  final String value;
  final IconData? icon;
  final String? assetPath;
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.item});

  final _StatItem item;

  LinearGradient _lightGradientForLabel() {
    final List<List<Color>> palettes = <List<Color>>[
      <Color>[const Color(0xFFF0F9FF), const Color(0xFFE0F2FE)],
      <Color>[const Color(0xFFF5F3FF), const Color(0xFFEDE9FE)],
      <Color>[const Color(0xFFECFDF5), const Color(0xFFD1FAE5)],
      <Color>[const Color(0xFFFFF7ED), const Color(0xFFFEE2E2)],
      <Color>[const Color(0xFFFEFCE8), const Color(0xFFFEF3C7)],
    ];
    final int index =
        item.label.codeUnits.fold<int>(0, (int sum, int c) => sum + c) %
        palettes.length;
    return LinearGradient(
      colors: palettes[index],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool veryCompact = constraints.maxHeight < 116;
        final bool compact = constraints.maxHeight < 130;
        final double iconSize = veryCompact ? 34 : (compact ? 38 : 45);
        final double labelSize = veryCompact ? 12.5 : (compact ? 13.5 : 15);
        final double valueSize = veryCompact ? 15.5 : (compact ? 16.5 : 18);
        final double verticalGap = veryCompact ? 4 : (compact ? 6 : 8);
        final double tilePadding = veryCompact ? 8 : (compact ? 10 : 12);

        return Container(
          padding: EdgeInsets.all(tilePadding),
          decoration: BoxDecoration(
            gradient: _lightGradientForLabel(),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFDCE5F2)),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x140F172A),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (item.icon != null || item.assetPath != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: item.assetPath != null
                      ? Image.asset(
                          item.assetPath!,
                          width: iconSize,
                          height: iconSize,
                        )
                      : Icon(
                          item.icon,
                          size: iconSize,
                          color: const Color(0xFF0F766E),
                        ),
                ),
              if (item.icon != null || item.assetPath != null)
                SizedBox(height: verticalGap),
              AppText(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                  fontSize: labelSize,
                ),
              ),
              SizedBox(height: veryCompact ? 1 : (compact ? 2 : 4)),
              AppText(
                item.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF0F172A),
                  fontWeight: FontWeight.w800,
                  fontSize: valueSize,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NursePatient {
  const _NursePatient({
    required this.name,
    required this.address,
    required this.imagePath,
  });

  final String name;
  final String address;
  final String imagePath;
}

class _NurseHomeTask {
  const _NurseHomeTask({required this.title, required this.status});

  final String title;
  final String status;
}

class _NurseAlertItem {
  const _NurseAlertItem({
    required this.text,
    required this.icon,
    required this.color,
  });

  final String text;
  final IconData icon;
  final Color color;
}

class _NurseQuickActionItem {
  const _NurseQuickActionItem({
    required this.label,
    required this.icon,
    required this.gradient,
  });

  final String label;
  final IconData icon;
  final List<Color> gradient;
}

class _DoctorQueuePatient {
  const _DoctorQueuePatient({
    required this.name,
    required this.token,
    required this.issue,
  });

  final String name;
  final String token;
  final String issue;
}

class _DoctorEntryExitRecord {
  const _DoctorEntryExitRecord({
    required this.dateLabel,
    required this.entryTime,
    required this.exitTime,
    required this.nursePresent,
    required this.hygiene,
    required this.patientsVisited,
  });

  final String dateLabel;
  final String entryTime;
  final String exitTime;
  final String nursePresent;
  final String hygiene;
  final int patientsVisited;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'dateLabel': dateLabel,
      'entryTime': entryTime,
      'exitTime': exitTime,
      'nursePresent': nursePresent,
      'hygiene': hygiene,
      'patientsVisited': patientsVisited,
    };
  }

  factory _DoctorEntryExitRecord.fromMap(Map<String, dynamic> map) {
    return _DoctorEntryExitRecord(
      dateLabel: map['dateLabel']?.toString() ?? '--',
      entryTime: map['entryTime']?.toString() ?? '--',
      exitTime: map['exitTime']?.toString() ?? '--',
      nursePresent: map['nursePresent']?.toString() ?? '--',
      hygiene: map['hygiene']?.toString() ?? '--',
      patientsVisited:
          int.tryParse(map['patientsVisited']?.toString() ?? '0') ?? 0,
    );
  }
}

class _DoctorAttendanceRecord {
  const _DoctorAttendanceRecord({
    required this.date,
    required this.inTime,
    required this.outTime,
    required this.status,
  });

  final String date;
  final String inTime;
  final String outTime;
  final String status;
}

class _StockRequisition {
  const _StockRequisition({
    required this.name,
    required this.requestedQty,
    required this.status,
  });

  final String name;
  final int requestedQty;
  final String status;
}

class _LowStockMedicine {
  const _LowStockMedicine({required this.name, required this.availableQty});

  final String name;
  final int availableQty;
}

class _FreshStockEntry {
  const _FreshStockEntry({
    required this.name,
    required this.qty,
    required this.medicineDate,
    required this.expiryDate,
    required this.batchNo,
    required this.timeLabel,
  });

  final String name;
  final int qty;
  final String medicineDate;
  final String expiryDate;
  final String batchNo;
  final String timeLabel;
}
