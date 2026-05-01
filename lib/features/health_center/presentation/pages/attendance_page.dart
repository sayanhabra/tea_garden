import 'package:flutter/material.dart';
import 'package:tea_garden_project/shared/utils/responsive_utils.dart';
import 'package:tea_garden_project/shared/widgets/app_text.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key, required this.role, required this.name});

  final String role;
  final String name;

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  String _selectedFilter = 'Week';

  static const List<_AttendanceRecord> _weekRecords = <_AttendanceRecord>[
    _AttendanceRecord(
      date: '12/03/2026',
      inTime: '08:43 AM',
      outTime: '--',
      status: 'Present',
    ),
    _AttendanceRecord(
      date: '11/03/2026',
      inTime: '08:45 AM',
      outTime: '05:06 PM',
      status: 'Present',
    ),
    _AttendanceRecord(
      date: '10/03/2026',
      inTime: '08:42 AM',
      outTime: '05:11 PM',
      status: 'Present',
    ),
    _AttendanceRecord(
      date: '09/03/2026',
      inTime: '--',
      outTime: '--',
      status: 'Leave',
    ),
  ];

  static const List<_AttendanceRecord> _monthRecords = <_AttendanceRecord>[
    _AttendanceRecord(
      date: '12/03/2026',
      inTime: '08:43 AM',
      outTime: '--',
      status: 'Present',
    ),
    _AttendanceRecord(
      date: '11/03/2026',
      inTime: '08:45 AM',
      outTime: '05:06 PM',
      status: 'Present',
    ),
    _AttendanceRecord(
      date: '10/03/2026',
      inTime: '08:42 AM',
      outTime: '05:11 PM',
      status: 'Present',
    ),
    _AttendanceRecord(
      date: '09/03/2026',
      inTime: '--',
      outTime: '--',
      status: 'Leave',
    ),
    _AttendanceRecord(
      date: '08/03/2026',
      inTime: '08:41 AM',
      outTime: '05:03 PM',
      status: 'Present',
    ),
    _AttendanceRecord(
      date: '07/03/2026',
      inTime: '08:44 AM',
      outTime: '05:15 PM',
      status: 'Present',
    ),
  ];

  List<_AttendanceRecord> get _records =>
      _selectedFilter == 'Week' ? _weekRecords : _monthRecords;

  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context);

    return Scaffold(
      appBar: AppBar(title: const AppText('Attendance')),
      body: Padding(
        padding: EdgeInsets.all(ResponsiveUtils.w(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AppText(
              '${widget.name} (${widget.role})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            SizedBox(height: ResponsiveUtils.h(10)),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.8,
              children: const <Widget>[
                _MetricTile(
                  label: 'Today',
                  value: 'Present',
                  icon: Icons.today_rounded,
                ),
                _MetricTile(
                  label: 'In Time',
                  value: '08:43 AM',
                  icon: Icons.login_rounded,
                ),
                _MetricTile(
                  label: 'Out Time',
                  value: '05:06 PM',
                  icon: Icons.logout_rounded,
                ),
                _MetricTile(
                  label: 'Leave',
                  value: '1',
                  icon: Icons.event_busy_rounded,
                ),
              ],
            ),
            SizedBox(height: ResponsiveUtils.h(14)),
            Row(
              children: <Widget>[
                _FilterChip(
                  label: 'Week',
                  selected: _selectedFilter == 'Week',
                  onTap: () => setState(() => _selectedFilter = 'Week'),
                ),
                SizedBox(width: ResponsiveUtils.w(8)),
                _FilterChip(
                  label: 'Month',
                  selected: _selectedFilter == 'Month',
                  onTap: () => setState(() => _selectedFilter = 'Month'),
                ),
              ],
            ),
            SizedBox(height: ResponsiveUtils.h(10)),
            Expanded(
              child: ListView.separated(
                itemCount: _records.length,
                separatorBuilder: (BuildContext context, int index) =>
                    SizedBox(height: ResponsiveUtils.h(8)),
                itemBuilder: (BuildContext context, int index) {
                  final _AttendanceRecord row = _records[index];
                  final Color statusColor = row.status == 'Present'
                      ? const Color(0xFF16A34A)
                      : const Color(0xFFD97706);
                  return Container(
                    padding: EdgeInsets.all(ResponsiveUtils.w(12)),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.badge_rounded,
                          color: Color(0xFF0F766E),
                        ),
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
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFF0F766E).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 17, color: const Color(0xFF0F766E)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AppText(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: const Color(0xFF64748B)),
          ),
          const SizedBox(height: 4),
          AppText(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: const Color(0xFF0F172A),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: AppText(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: const Color(0xFF0F766E).withValues(alpha: 0.16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}

class _AttendanceRecord {
  const _AttendanceRecord({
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
