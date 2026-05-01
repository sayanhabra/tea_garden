import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:tea_garden_project/features/home/presentation/controllers/home_controller.dart';
import 'package:tea_garden_project/features/home/presentation/widgets/activity_tile.dart';
import 'package:tea_garden_project/features/home/presentation/widgets/metric_card.dart';
import 'package:tea_garden_project/shared/utils/responsive_utils.dart';
import 'package:tea_garden_project/shared/widgets/app_text.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key, this.initialModule, this.lockModule = false});

  final String? initialModule;
  final bool lockModule;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final HomeController controller = ref.read(
        homeControllerProvider.notifier,
      );
      if (widget.initialModule == 'medical') {
        controller.selectModule(DashboardModule.medical);
      } else if (widget.initialModule == 'creche') {
        controller.selectModule(DashboardModule.creche);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final HomeState state = ref.watch(homeControllerProvider);
    final HomeController controller = ref.read(homeControllerProvider.notifier);
    final bool showCrecheUnderDevelopment =
        widget.lockModule &&
        (widget.initialModule == 'creche' ||
            state.selectedModule == DashboardModule.creche);

    final Widget page = showCrecheUnderDevelopment
        ? const _CrecheDashboardLocked()
        : Scaffold(
            floatingActionButton: FloatingActionButton.extended(
              onPressed: controller.addDummyEntry,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Dummy Entry'),
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    IconButton(
                      onPressed: () => context.go('/'),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    _HeroHeader(state: state),
                    const SizedBox(height: 18),
                    if (!widget.lockModule) ...<Widget>[
                      _ModuleSwitcher(
                        selected: state.selectedModule,
                        onChanged: controller.selectModule,
                      ),
                      const SizedBox(height: 18),
                    ],
                    Text(
                      'Live Metrics',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GridView.builder(
                      itemCount: state.metrics.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1.15,
                          ),
                      itemBuilder: (BuildContext context, int index) {
                        return MetricCard(item: state.metrics[index]);
                      },
                    ),
                    const SizedBox(height: 18),
                    _SectionCard(
                      title: 'Dummy Data Flow',
                      subtitle:
                          'Tap "Add Dummy Entry" to simulate realtime update in activity feed.',
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: _MiniInfo(
                              icon: Icons.photo_camera_front_rounded,
                              label: 'Photo Queue',
                              value:
                                  state.selectedModule == DashboardModule.creche
                                  ? '24 uploads'
                                  : '16 uploads',
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: _MiniInfo(
                              icon: Icons.cloud_done_rounded,
                              label: 'Sync Status',
                              value: 'Online',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Recent Activities',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (final ActivityItem item in state.activities)
                      ActivityTile(item: item),
                  ],
                ),
              ),
            ),
          );

    if (!widget.lockModule) {
      return page;
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          SystemNavigator.pop();
        }
      },
      child: page,
    );
  }
}

class _CrecheDashboardLocked extends StatelessWidget {
  const _CrecheDashboardLocked();

  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context);

    const String caregiverName = 'Lopamudra Jana';
    const String estateTitle = 'Brookhill Tea Estate- Creche';

    final List<_CrecheTile> tiles = <_CrecheTile>[
      _CrecheTile(
        assetPath: 'assets/images/child_Atendance.png',
        title: 'Child Attendance',
        subtitle: 'Mark Attendance',
        bg: const Color(0xFFE7FFF2),
      ),
      _CrecheTile(
        assetPath: 'assets/images/children_list.png',
        title: 'Children List',
        subtitle: 'View/Update Info',
        bg: const Color(0xFFE5F1FF),
      ),
      _CrecheTile(
        assetPath: 'assets/images/register_new_child.png',
        title: 'Register New Child',
        subtitle: 'Add Child Info',
        bg: const Color(0xFFFFEFE8),
      ),
      _CrecheTile(
        assetPath: 'assets/images/food_preparation.png',
        title: 'Food Preparation',
        subtitle: 'Capture Meal Photo',
        bg: const Color(0xFFF0FFE0),
      ),
      _CrecheTile(
        assetPath: 'assets/images/food_ditribution.png',
        title: 'Food Distribution',
        subtitle: 'Record Meal Served',
        bg: const Color(0xFFE7FDFF),
      ),
      _CrecheTile(
        assetPath: 'assets/images/growth_monitering.png',
        title: 'Growth Monitoring',
        subtitle: 'Track Height & Weight',
        bg: const Color(0xFFFFE6EC),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFEAF7F1),
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[Color(0xFF2E7D6D), Color(0xFF2D8C74)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
            Column(
              children: <Widget>[
                SizedBox(height: ResponsiveUtils.h(8)),
                _CrecheTopBar(
                  onBack: () => context.go('/'),
                  onNotification: () {},
                  onLogout: () {},
                ),
                SizedBox(height: ResponsiveUtils.h(10)),
                _CrecheHeader(name: caregiverName, estateTitle: estateTitle),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                    child: Container(
                      color: Colors.white.withValues(alpha: 0.93),
                      child: Column(
                        children: <Widget>[
                          SizedBox(height: ResponsiveUtils.h(10)),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: ResponsiveUtils.w(18),
                            ),
                            child: _CrecheSearchBar(hint: 'Search...'),
                          ),
                          SizedBox(height: ResponsiveUtils.h(14)),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: ResponsiveUtils.w(18),
                              ),
                              child: Column(
                                children: <Widget>[
                                  Expanded(
                                    child: GridView.builder(
                                      itemCount: tiles.length,
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 2,
                                            mainAxisSpacing: 12,
                                            crossAxisSpacing: 12,
                                            childAspectRatio: 1.25,
                                          ),
                                      itemBuilder: (_, int i) =>
                                          _CrecheFeatureTile(tile: tiles[i]),
                                    ),
                                  ),
                                  SizedBox(height: ResponsiveUtils.h(10)),
                                  _CrecheFullWidthTile(
                                    assetPath: 'assets/images/attendance.png',
                                    title: 'Attendant Attendance',
                                    subtitle: 'Mark Your Attendance',
                                    bg: const Color(0xFFE2F0FF),
                                  ),
                                  SizedBox(height: ResponsiveUtils.h(8)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: _CrecheBottomNav(),
    );
  }
}

class _CrecheTopBar extends StatelessWidget {
  const _CrecheTopBar({
    required this.onBack,
    required this.onNotification,
    required this.onLogout,
  });

  final VoidCallback onBack;
  final VoidCallback onNotification;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: ResponsiveUtils.w(12)),
      child: Row(
        children: <Widget>[
          IconButton(onPressed: onBack, icon: const Icon(Icons.menu_rounded)),
          const Spacer(),
          IconButton(
            onPressed: onNotification,
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          IconButton(
            onPressed: onLogout,
            icon: const Icon(Icons.login_outlined),
          ),
        ],
      ),
    );
  }
}

class _CrecheHeader extends StatelessWidget {
  const _CrecheHeader({required this.name, required this.estateTitle});

  final String name;
  final String estateTitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: ResponsiveUtils.w(18)),
      child: Column(
        children: <Widget>[
          CircleAvatar(
            radius: ResponsiveUtils.w(36),
            backgroundColor: Colors.white,
            child: CircleAvatar(
              radius: ResponsiveUtils.w(34),
              backgroundImage: const AssetImage('assets/images/user.png'),
              backgroundColor: Colors.transparent,
            ),
          ),
          SizedBox(height: ResponsiveUtils.h(10)),
          AppText(
            'Good Afternoon',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: ResponsiveUtils.sp(22),
            ),
          ),
          SizedBox(height: ResponsiveUtils.h(4)),
          AppText(
            name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.95),
              fontWeight: FontWeight.w700,
              fontSize: ResponsiveUtils.sp(16),
            ),
          ),
          SizedBox(height: ResponsiveUtils.h(6)),
          AppText(
            'Tuesday, April 23, 2026',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w600,
              fontSize: ResponsiveUtils.sp(13),
            ),
          ),
          SizedBox(height: ResponsiveUtils.h(10)),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.w(16),
              vertical: ResponsiveUtils.h(9),
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFF1EAD7E), Color(0xFF0E8A6C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(999),
            ),
            child: AppText(
              estateTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: ResponsiveUtils.sp(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CrecheSearchBar extends StatelessWidget {
  const _CrecheSearchBar({required this.hint});

  final String hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: ResponsiveUtils.w(14)),
      height: ResponsiveUtils.h(52),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(999),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.search_rounded, color: Color(0xFF94A3B8)),
          SizedBox(width: ResponsiveUtils.w(10)),
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                isDense: true,
                hintText: hint,
                border: InputBorder.none,
                hintStyle: TextStyle(
                  color: const Color(0xFF94A3B8),
                  fontSize: ResponsiveUtils.sp(14),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CrecheFeatureTile extends StatelessWidget {
  const _CrecheFeatureTile({required this.tile});

  final _CrecheTile tile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(ResponsiveUtils.w(12)),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Container(
            width: ResponsiveUtils.w(54),
            height: ResponsiveUtils.h(54),
            padding: EdgeInsets.all(ResponsiveUtils.w(10)),
            decoration: BoxDecoration(
              color: tile.bg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Image.asset(
              tile.assetPath,
              width: ResponsiveUtils.w(32),
              height: ResponsiveUtils.h(32),
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(width: ResponsiveUtils.w(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                AppText(
                  tile.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: const Color(0xFF0F172A),
                    fontWeight: FontWeight.w800,
                    fontSize: ResponsiveUtils.sp(14),
                    height: 1.15,
                  ),
                ),
                SizedBox(height: ResponsiveUtils.h(3)),
                AppText(
                  tile.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w700,
                    fontSize: ResponsiveUtils.sp(12),
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CrecheFullWidthTile extends StatelessWidget {
  const _CrecheFullWidthTile({
    required this.assetPath,
    required this.title,
    required this.subtitle,
    required this.bg,
  });

  final String assetPath;
  final String title;
  final String subtitle;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(ResponsiveUtils.w(14)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            padding: EdgeInsets.all(ResponsiveUtils.w(10)),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Image.asset(
              assetPath,
              width: ResponsiveUtils.w(44),
              height: ResponsiveUtils.h(44),
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(width: ResponsiveUtils.w(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                AppText(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: const Color(0xFF0F172A),
                    fontWeight: FontWeight.w800,
                    fontSize: ResponsiveUtils.sp(14),
                    height: 1.15,
                  ),
                ),
                SizedBox(height: ResponsiveUtils.h(3)),
                AppText(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w700,
                    fontSize: ResponsiveUtils.sp(12),
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CrecheTile {
  const _CrecheTile({
    required this.assetPath,
    required this.title,
    required this.subtitle,
    required this.bg,
  });

  final String assetPath;
  final String title;
  final String subtitle;
  final Color bg;
}

class _CrecheBottomNav extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context);

    return SafeArea(
      top: false,
      child: Container(
        height: ResponsiveUtils.h(76),
        padding: EdgeInsets.symmetric(horizontal: ResponsiveUtils.w(14)),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.96),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: _CrecheNavItem(
                selected: true,
                label: 'Dashboard',
                icon: Icons.dashboard_rounded,
              ),
            ),
            Expanded(
              child: _CrecheNavItem(
                selected: false,
                label: 'Children',
                icon: Icons.child_care_rounded,
              ),
            ),
            Expanded(
              child: _CrecheNavItem(
                selected: false,
                label: 'Attendance',
                icon: Icons.event_available_rounded,
              ),
            ),
            Expanded(
              child: _CrecheNavItem(
                selected: false,
                label: 'Food',
                icon: Icons.restaurant_rounded,
              ),
            ),
            Expanded(
              child: _CrecheNavItem(
                selected: false,
                label: 'Growth',
                icon: Icons.trending_up_rounded,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CrecheNavItem extends StatelessWidget {
  const _CrecheNavItem({
    required this.selected,
    required this.label,
    required this.icon,
  });

  final bool selected;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Container(
          width: ResponsiveUtils.w(44),
          height: ResponsiveUtils.w(44),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF0E8A6C) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            icon,
            color: selected ? Colors.white : const Color(0xFF94A3B8),
            size: ResponsiveUtils.sp(20),
          ),
        ),
        SizedBox(height: ResponsiveUtils.h(4)),
        AppText(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: selected ? const Color(0xFF0E8A6C) : const Color(0xFF94A3B8),
            fontWeight: FontWeight.w700,
            fontSize: ResponsiveUtils.sp(11),
          ),
        ),
      ],
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final String moduleImage = state.selectedModule == DashboardModule.creche
        ? 'assets/images/creche.png'
        : 'assets/images/health.png';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[Color(0xFF0F766E), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.16),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    moduleImage,
                    width: 28,
                    height: 28,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'Demo Mode',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            state.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            state.subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModuleSwitcher extends StatelessWidget {
  const _ModuleSwitcher({required this.selected, required this.onChanged});

  final DashboardModule selected;
  final void Function(DashboardModule module) onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _SwitcherTab(
              text: 'Creche',
              imagePath: 'assets/images/creche.png',
              selected: selected == DashboardModule.creche,
              onTap: () => onChanged(DashboardModule.creche),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _SwitcherTab(
              text: 'Medical Board',
              imagePath: 'assets/images/health.png',
              selected: selected == DashboardModule.medical,
              onTap: () => onChanged(DashboardModule.medical),
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitcherTab extends StatelessWidget {
  const _SwitcherTab({
    required this.text,
    required this.imagePath,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final String imagePath;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? Colors.white : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  imagePath,
                  width: 18,
                  height: 18,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? const Color(0xFF0F172A)
                        : const Color(0xFF475569),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: const Color(0xFF64748B)),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _MiniInfo extends StatelessWidget {
  const _MiniInfo({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: const Color(0xFF0F766E)),
          const SizedBox(height: 10),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: const Color(0xFF64748B),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
