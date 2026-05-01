import 'package:flutter/material.dart';
import 'package:tea_garden_project/shared/utils/responsive_utils.dart';
import 'package:tea_garden_project/shared/widgets/app_text.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.role, required this.name});

  final String role;
  final String name;

  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context);
    final String profileImage = role == 'Doctor'
        ? 'assets/images/doctor.png'
        : 'assets/images/nurse.png';
    final List<_ProfileDetail> details = <_ProfileDetail>[
      const _ProfileDetail(label: 'Territory', value: 'Tea Garden Block A'),
      const _ProfileDetail(label: 'Location', value: 'Dibrugarh, Assam'),
      const _ProfileDetail(label: 'Transactions', value: '236'),
      const _ProfileDetail(label: 'Performance Score', value: '93  🏅'),
      _ProfileDetail(
        label: role == 'Doctor' ? 'Doctor ID' : 'Nurse ID',
        value: 'TG-0223329',
      ),
      const _ProfileDetail(label: 'Licensed', value: '2019'),
    ];

    return Scaffold(
      appBar: AppBar(title: const AppText('Profile')),
      backgroundColor: const Color(0xFFF5F7FB),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(ResponsiveUtils.w(12)),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(ResponsiveUtils.w(12)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE5E7EB)),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.05),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: <Widget>[
              SizedBox(height: ResponsiveUtils.h(8)),
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Container(
                    width: ResponsiveUtils.w(132),
                    height: ResponsiveUtils.w(132),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFEDE9FE),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(ResponsiveUtils.w(10)),
                      child: ClipOval(
                        child: Image.asset(profileImage, fit: BoxFit.cover),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -4,
                    bottom: 10,
                    child: Container(
                      width: ResponsiveUtils.w(52),
                      height: ResponsiveUtils.w(52),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Container(
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF65D6B5),
                            width: 4,
                          ),
                        ),
                        child: const Center(
                          child: AppText(
                            '93',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF111827),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: ResponsiveUtils.h(18)),
              AppText(
                name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF111827),
                ),
              ),
              SizedBox(height: ResponsiveUtils.h(4)),
              AppText(
                '$role  •  Tea Garden Health Center',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: const Color(0xFF6B7280),
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: ResponsiveUtils.h(16)),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const <Widget>[
                  _CircleActionIcon(icon: Icons.call_outlined),
                  _CircleActionIcon(icon: Icons.mail_outline_rounded),
                  _CircleActionIcon(icon: Icons.chat_bubble_outline_rounded),
                ],
              ),
              SizedBox(height: ResponsiveUtils.h(18)),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFFCFCFD),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Column(
                  children: List<Widget>.generate(details.length, (int index) {
                    final _ProfileDetail item = details[index];
                    final bool hasDivider = index != details.length - 1;
                    return _ProfileDetailRow(
                      item: item,
                      hasDivider: hasDivider,
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleActionIcon extends StatelessWidget {
  const _CircleActionIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFF9FAFB),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Icon(icon, size: 22, color: const Color(0xFF6B7280)),
      ),
    );
  }
}

class _ProfileDetailRow extends StatelessWidget {
  const _ProfileDetailRow({required this.item, required this.hasDivider});

  final _ProfileDetail item;
  final bool hasDivider;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: hasDivider
            ? const Border(bottom: BorderSide(color: Color(0xFFE5E7EB)))
            : null,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            flex: 4,
            child: AppText(
              item.label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: const Color(0xFF6B7280),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: AppText(
              item.value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: const Color(0xFF111827),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileDetail {
  const _ProfileDetail({required this.label, required this.value});

  final String label;
  final String value;
}
