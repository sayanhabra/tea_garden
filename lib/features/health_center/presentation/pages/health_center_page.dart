import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:tea_garden_project/shared/utils/responsive_utils.dart';
import 'package:tea_garden_project/shared/widgets/app_text.dart';

class HealthCenterPage extends StatefulWidget {
  const HealthCenterPage({super.key, this.userRole = 'Health Staff'});

  final String userRole;

  @override
  State<HealthCenterPage> createState() => _HealthCenterPageState();
}

class _HealthCenterPageState extends State<HealthCenterPage> {
  DateTime _checkInTime = DateTime.now().subtract(const Duration(minutes: 70));

  final List<_StockItem> _stockItems = <_StockItem>[
    const _StockItem(name: 'Amoxillin Syrup', remaining: 3),
    const _StockItem(name: 'Paracetamol Syrup', remaining: 2),
    const _StockItem(name: 'Zinc Tablets', remaining: 4),
    const _StockItem(name: 'Vitamin B Complex', remaining: 8),
  ];

  bool get _isExitEnabled =>
      DateTime.now().difference(_checkInTime) >= const Duration(hours: 2);

  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF2F7F8),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(ResponsiveUtils.w(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                IconButton(
                  onPressed: () => context.go('/health'),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                AppText(
                  'Tea Garden Health Center',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: const Color(0xFF0F172A),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: ResponsiveUtils.h(6)),
                AppText(
                  '${widget.userRole} Dashboard - Attendance, treatments and stock',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF475569),
                  ),
                ),
                SizedBox(height: ResponsiveUtils.h(14)),
                _glassCard(
                  child: Wrap(
                    spacing: ResponsiveUtils.w(10),
                    runSpacing: ResponsiveUtils.h(10),
                    children: const <Widget>[
                      _FeatureChip(label: 'Doctor Attendance'),
                      _FeatureChip(label: 'Nurse Attendance'),
                      _FeatureChip(label: 'Treatment Records'),
                      _FeatureChip(label: 'Medicine Stock'),
                    ],
                  ),
                ),
                SizedBox(height: ResponsiveUtils.h(14)),
                _glassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _sectionTitle('Doctor Attendance Monitoring'),
                      SizedBox(height: ResponsiveUtils.h(10)),
                      _kvRow('Photo verified', 'Yes'),
                      _kvRow(
                        'Check-in time',
                        TimeOfDay.fromDateTime(_checkInTime).format(context),
                      ),
                      _kvRow('Geo validated', 'Within Health Center radius'),
                      SizedBox(height: ResponsiveUtils.h(10)),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  _checkInTime = DateTime.now().subtract(
                                    const Duration(hours: 2, minutes: 5),
                                  );
                                });
                              },
                              child: const AppText('Demo +2h'),
                            ),
                          ),
                          SizedBox(width: ResponsiveUtils.w(10)),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _isExitEnabled
                                  ? _showExitVerificationSheet
                                  : null,
                              child: AppText(
                                _isExitEnabled
                                    ? 'Exit Verification'
                                    : 'Exit locked (<2h)',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: ResponsiveUtils.h(14)),
                _glassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _sectionTitle('Nurse Attendance Monitoring'),
                      SizedBox(height: ResponsiveUtils.h(8)),
                      _kvRow('Photo captured', 'Yes'),
                      _kvRow('Date/Time stamped', 'Auto'),
                      _kvRow('GPS validation', 'Inside authorized radius'),
                    ],
                  ),
                ),
                SizedBox(height: ResponsiveUtils.h(14)),
                _glassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _sectionTitle('Patient Treatment Records'),
                      SizedBox(height: ResponsiveUtils.h(10)),
                      const _InputHint(label: 'Patient Name'),
                      const _InputHint(label: 'Age'),
                      const _InputHint(label: 'Contact Number'),
                      const _InputHint(label: 'Prescription Photo Upload'),
                      const _InputHint(label: 'Medicine + Quantity'),
                      SizedBox(height: ResponsiveUtils.h(8)),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Dummy treatment record submitted',
                                ),
                              ),
                            );
                          },
                          child: const AppText('Submit & Send on WhatsApp'),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: ResponsiveUtils.h(14)),
                _glassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _sectionTitle('Medicine Stock Management'),
                      SizedBox(height: ResponsiveUtils.h(10)),
                      for (final _StockItem item in _stockItems)
                        _stockRow(item.name, item.remaining),
                      SizedBox(height: ResponsiveUtils.h(10)),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Dummy weekly requisition submitted',
                                ),
                              ),
                            );
                          },
                          child: const AppText('Submit Weekly Requisition'),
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

  Widget _glassCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(ResponsiveUtils.w(14)),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(18),
      ),
      child: child,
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

  Widget _kvRow(String key, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: ResponsiveUtils.h(6)),
      child: Row(
        children: <Widget>[
          Expanded(
            child: AppText(
              key,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF334155)),
            ),
          ),
          AppText(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: const Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stockRow(String name, int remaining) {
    final bool low = remaining < 5;
    return Container(
      margin: EdgeInsets.only(bottom: ResponsiveUtils.h(8)),
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.w(10),
        vertical: ResponsiveUtils.h(10),
      ),
      decoration: BoxDecoration(
        color: low ? const Color(0xFFFEE2E2) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: AppText(
              name,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          AppText(
            '$remaining left',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: low ? const Color(0xFFB91C1C) : const Color(0xFF0F172A),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showExitVerificationSheet() async {
    bool nursePresent = true;
    bool hygieneMaintained = true;
    final TextEditingController patientsController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AppText(
                    'Exit Confirmation',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    value: nursePresent,
                    onChanged: (bool value) =>
                        setModalState(() => nursePresent = value),
                    title: const AppText('Nurse Present'),
                  ),
                  SwitchListTile(
                    value: hygieneMaintained,
                    onChanged: (bool value) =>
                        setModalState(() => hygieneMaintained = value),
                    title: const AppText('Hygiene Maintained'),
                  ),
                  TextField(
                    controller: patientsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Patients Visited Today',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          const SnackBar(
                            content: Text('Dummy exit verification submitted'),
                          ),
                        );
                      },
                      child: const AppText('OK'),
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
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(999),
      ),
      child: AppText(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: const Color(0xFF0F172A),
        ),
      ),
    );
  }
}

class _InputHint extends StatelessWidget {
  const _InputHint({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: AppText(
        label,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF64748B)),
      ),
    );
  }
}

class _StockItem {
  const _StockItem({required this.name, required this.remaining});

  final String name;
  final int remaining;
}
