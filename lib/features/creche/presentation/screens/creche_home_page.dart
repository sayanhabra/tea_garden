import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:tea_garden_project/features/creche/presentation/controllers/creche_home_controller.dart';
import 'package:tea_garden_project/features/creche/presentation/controllers/creche_login_notifire.dart';
import 'package:tea_garden_project/features/creche/widgets/activity_tile.dart';
import 'package:tea_garden_project/features/creche/widgets/metric_card.dart';
import 'package:tea_garden_project/shared/utils/responsive_utils.dart';
import 'package:tea_garden_project/shared/widgets/app_text.dart';

class AppSpacing {
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 28;
}

class CrecheHomePage extends ConsumerStatefulWidget {
  const CrecheHomePage({
    super.key,
    this.initialModule,
    this.lockModule = false,
  });

  final String? initialModule;
  final bool lockModule;

  @override
  ConsumerState<CrecheHomePage> createState() => _CrecheHomePageState();
}

class _CrecheHomePageState extends ConsumerState<CrecheHomePage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final HomeController controller = ref.read(
        crecheHomeControllerProvider.notifier,
      );
      if (widget.initialModule == 'medical') {
        controller.selectModule(DashboardModule.medical);
      } else if (widget.initialModule == 'creche') {
        controller.selectModule(DashboardModule.creche);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loginDetails = ref.watch(crecheLoginProvider).userResponse;
    final HomeState state = ref.watch(crecheHomeControllerProvider);
    final HomeController controller =
        ref.read(crecheHomeControllerProvider.notifier);
    final bool showCrecheUnderDevelopment = widget.lockModule &&
        (widget.initialModule == 'creche' ||
            state.selectedModule == DashboardModule.creche);

    if (showCrecheUnderDevelopment) {
      return const _CrecheDashboardLocked();
    }

    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Custom SliverAppBar with collapsing effect
          _SliverGradientAppBar(
            state: state,
            onModuleChanged: controller.selectModule,
            selectedModule: state.selectedModule,
            lockModule: widget.lockModule,
            scrollController: _scrollController,
          ),

          // Main content
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 8),

                // Live Metrics Section
                _SectionHeader(
                  title: 'Live Metrics',
                  icon: Icons.show_chart_rounded,
                ),
                const SizedBox(height: 16),

                // Metrics Grid
                GridView.builder(
                  itemCount: state.metrics.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 1.1,
                  ),
                  itemBuilder: (BuildContext context, int index) {
                    return MetricCard(item: state.metrics[index]);
                  },
                ),
                const SizedBox(height: 24),

                // Data Sync Section
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF0F766E).withOpacity(0.06),
                        Colors.white,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFF0F766E).withOpacity(0.12),
                    ),
                  ),
                  child: _DataSyncCard(
                    selectedModule: state.selectedModule,
                    onAddDummy: controller.addDummyEntry,
                  ),
                ),
                const SizedBox(height: 24),

                // Recent Activities Section
                _SectionHeader(
                  title: 'Recent Activities',
                  icon: Icons.history_rounded,
                ),
                const SizedBox(height: 16),

                if (state.activities.isEmpty)
                  _EmptyActivitiesWidget()
                else
                  ...state.activities.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ActivityTile(item: item),
                    ),
                  ),
                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
      floatingActionButton:
          _FloatingAddButton(onPressed: controller.addDummyEntry),
    );
  }
}

// Custom SliverAppBar with gradient and collapsing effect
class _SliverGradientAppBar extends StatelessWidget {
  const _SliverGradientAppBar({
    required this.state,
    required this.onModuleChanged,
    required this.selectedModule,
    required this.lockModule,
    required this.scrollController,
  });

  final HomeState state;
  final void Function(DashboardModule module) onModuleChanged;
  final DashboardModule selectedModule;
  final bool lockModule;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final String moduleImage = selectedModule == DashboardModule.creche
        ? 'assets/images/creche.png'
        : 'assets/images/health.png';

    final String moduleName = selectedModule == DashboardModule.creche
        ? 'Creche Management'
        : 'Medical Board';

    final String welcomeMessage = _getWelcomeMessage();

    return SliverAppBar(
      expandedHeight: 280,
      collapsedHeight: 100,
      pinned: true,
      floating: false,
      snap: false,
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: false,
        titlePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        title: AnimatedBuilder(
          animation: scrollController,
          builder: (context, child) {
            final double scrollDelta = scrollController.hasClients
                ? scrollController.position.pixels
                : 0;
            final double maxExtent = 280;
            final double minExtent = 100;
            final double shrinkPercent =
                (scrollDelta / (maxExtent - minExtent)).clamp(0.0, 1.0);

            // Fade out title when collapsed
            final double titleOpacity =
                1.0 - (shrinkPercent * 1.2).clamp(0.0, 1.0);

            return Container(
              padding: EdgeInsets.only(
                bottom: 8,
                left: shrinkPercent > 0.8 ? 0 : 8,
              ),
              child: Row(
                children: [
                  if (shrinkPercent > 0.6)
                    Container(
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Image.asset(
                        moduleImage,
                        width: 28,
                        height: 28,
                      ),
                    ),
                  Expanded(
                    child: Opacity(
                      opacity: titleOpacity,
                      child: Text(
                        moduleName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.3,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0F766E), Color(0xFF1A5D51), Color(0xFF0A4A3E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(32),
              bottomRight: Radius.circular(32),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Image.asset(
                          moduleImage,
                          width: 32,
                          height: 32,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.flash_on_rounded,
                                color: Colors.white, size: 14),
                            SizedBox(width: 4),
                            Text(
                              'Live',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    welcomeMessage,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    state.subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (!lockModule)
                    _ModuleSwitcher(
                      selected: selectedModule,
                      onChanged: onModuleChanged,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
      leading: Container(
        margin: const EdgeInsets.only(left: 12, top: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          shape: BoxShape.circle,
        ),
        child: IconButton(
          onPressed: () => context.go('/'),
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 12, top: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded,
                color: Colors.white),
          ),
        ),
      ],
    );
  }

  String _getWelcomeMessage() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }
}

// Module Switcher with improved design
class _ModuleSwitcher extends StatelessWidget {
  const _ModuleSwitcher({
    required this.selected,
    required this.onChanged,
  });

  final DashboardModule selected;
  final void Function(DashboardModule module) onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SwitcherChip(
            text: 'Creche',
            imagePath: 'assets/images/creche.png',
            selected: selected == DashboardModule.creche,
            onTap: () => onChanged(DashboardModule.creche),
          ),
          const SizedBox(width: 8),
          _SwitcherChip(
            text: 'Medical',
            imagePath: 'assets/images/health.png',
            selected: selected == DashboardModule.medical,
            onTap: () => onChanged(DashboardModule.medical),
          ),
        ],
      ),
    );
  }
}

class _SwitcherChip extends StatelessWidget {
  const _SwitcherChip({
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
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Image.asset(
              imagePath,
              width: 18,
              height: 18,
              color: selected ? const Color(0xFF0F766E) : Colors.white,
            ),
            const SizedBox(width: 8),
            Text(
              text,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: selected ? const Color(0xFF0F766E) : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Section Header
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            color: const Color(0xFF0F766E),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 12),
        Icon(icon, color: const Color(0xFF0F766E), size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}

// Data Sync Card
class _DataSyncCard extends StatelessWidget {
  const _DataSyncCard({
    required this.selectedModule,
    required this.onAddDummy,
  });

  final DashboardModule selectedModule;
  final VoidCallback onAddDummy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0F766E), Color(0xFF1A5D51)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.sync_rounded,
                    color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Data Sync Status',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'Tap to simulate real-time updates',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              _SyncStatusBadge(),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _MiniInfoCard(
                  icon: Icons.photo_camera_front_rounded,
                  label: 'Photo Queue',
                  value: selectedModule == DashboardModule.creche ? '24' : '16',
                  unit: 'uploads',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniInfoCard(
                  icon: Icons.cloud_upload_rounded,
                  label: 'Pending Sync',
                  value: '3',
                  unit: 'items',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SyncStatusBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF22C55E).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, color: Color(0xFF22C55E), size: 8),
          SizedBox(width: 6),
          Text(
            'Online',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF16A34A),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniInfoCard extends StatelessWidget {
  const _MiniInfoCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
  });

  final IconData icon;
  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF0F766E).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF0F766E), size: 18),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Empty Activities Widget
class _EmptyActivitiesWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 48),
      alignment: Alignment.center,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.inbox_rounded,
              size: 48,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No recent activities',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Add a dummy entry to see activity',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}

// Floating Action Button
class _FloatingAddButton extends StatelessWidget {
  const _FloatingAddButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: onPressed,
      icon: const Icon(Icons.add_rounded),
      label: const Text('Add Dummy Entry'),
      elevation: 3,
      backgroundColor: const Color(0xFF0F766E),
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
    );
  }
}

// ==================== LOCKED DASHBOARD WITH SLIVER APP BAR ====================

class _CrecheDashboardLocked extends ConsumerWidget {
  const _CrecheDashboardLocked();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ResponsiveUtils.init(context);

    // const String caregiverName = 'Lopamudra Jana';
    const String estateTitle = 'Brookhill Tea Estate - Creche';

    final List<_CrecheTile> tiles = [
      _CrecheTile(
        assetPath: 'assets/images/child_Atendance.png',
        title: 'Child Attendance',
        subtitle: 'Mark Attendance',
        bg: const Color.fromARGB(255, 13, 20, 16),
        iconColor: const Color(0xFF2E7D6D),
      ),
      _CrecheTile(
        assetPath: 'assets/images/children_list.png',
        title: 'Children List',
        subtitle: 'View/Update Info',
        bg: const Color(0xFFE5F1FF),
        iconColor: const Color(0xFF2563EB),
      ),
      _CrecheTile(
        assetPath: 'assets/images/register_new_child.png',
        title: 'Register New Child',
        subtitle: 'Add Child Info',
        bg: const Color(0xFFFFEFE8),
        iconColor: const Color(0xFFEA580C),
      ),
      _CrecheTile(
        assetPath: 'assets/images/food_preparation.png',
        title: 'Food Preparation',
        subtitle: 'Capture Meal Photo',
        bg: const Color(0xFFF0FFE0),
        iconColor: const Color(0xFF65A30D),
      ),
      _CrecheTile(
        assetPath: 'assets/images/food_ditribution.png',
        title: 'Food Distribution',
        subtitle: 'Record Meal Served',
        bg: const Color(0xFFE7FDFF),
        iconColor: const Color(0xFF0891B2),
      ),
      _CrecheTile(
        assetPath: 'assets/images/growth_monitering.png',
        title: 'Growth Monitoring',
        subtitle: 'Track Height & Weight',
        bg: const Color(0xFFFFE6EC),
        iconColor: const Color(0xFFDB2777),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F9F7),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Locked Dashboard SliverAppBar
          SliverAppBar(
            expandedHeight: 320,
            collapsedHeight: 110,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF2E7D6D),
                      Color(0xFF1A5D51),
                      Color(0xFF0A4A3E)
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const SizedBox(height: 8),
                      _LockedDashboardHeader(
                        name: ref
                                .watch(crecheLoginProvider)
                                .userResponse
                                ?.username ??
                            'Guest',
                        estateTitle: estateTitle,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            leading: Container(
              margin: const EdgeInsets.only(left: 12, top: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: () => context.go('/'),
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              ),
            ),
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 12, top: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.notifications_none_rounded,
                      color: Colors.white),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(right: 12, top: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.logout_rounded, color: Colors.white),
                ),
              ),
            ],
          ),

          // Content
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // _LockedSearchBar(),
                // const SizedBox(height: 20),

                // Feature Grid
                GridView.builder(
                  itemCount: tiles.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 1.2,
                  ),
                  itemBuilder: (_, int i) => _LockedFeatureTile(tile: tiles[i]),
                ),
                const SizedBox(height: 16),

                // Attendant Attendance Tile
                InkWell(
                  onTap: () {
                    context.push('/studentAttendence');
                  },
                  borderRadius: BorderRadius.circular(24),
                  child: const _LockedFullWidthTile(
                    assetPath: 'assets/images/attendance.png',
                    title: 'Attendant Attendance',
                    subtitle: 'Mark Your Attendance',
                    bg: Color(0xFFE2F0FF),
                  ),
                ),
                const SizedBox(height: 30),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _LockedDashboardHeader extends StatelessWidget {
  const _LockedDashboardHeader({
    required this.name,
    required this.estateTitle,
  });

  final String name;
  final String estateTitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 52,
              backgroundColor: Colors.white,
              child: CircleAvatar(
                radius: 49,
                backgroundImage: const AssetImage('assets/images/user.png'),
                backgroundColor: Colors.transparent,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Good Afternoon',
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 14,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tuesday, April 23, 2026',
            style: TextStyle(
              color: Colors.white.withOpacity(0.75),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.white, Color(0xFFF0FDF4)],
              ),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              estateTitle,
              style: const TextStyle(
                color: Color(0xFF1A5D51),
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LockedSearchBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: Color(0xFF94A3B8), size: 22),
          const SizedBox(width: 12),
          const Expanded(
            child: TextField(
              decoration: InputDecoration(
                isDense: true,
                hintText: 'Search children, attendance...',
                border: InputBorder.none,
                hintStyle: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF0F766E).withOpacity(0.1),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Icon(Icons.tune_rounded,
                color: Color(0xFF0F766E), size: 20),
          ),
        ],
      ),
    );
  }
}

class _LockedFeatureTile extends StatelessWidget {
  const _LockedFeatureTile({required this.tile});

  final _CrecheTile tile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            blurRadius: 16,
            color: Colors.black.withOpacity(0.04),
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 54,
            width: 54,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: tile.bg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Image.asset(tile.assetPath, color: tile.iconColor),
          ),
          const Spacer(),
          Text(
            tile.title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            tile.subtitle,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _LockedFullWidthTile extends StatelessWidget {
  const _LockedFullWidthTile({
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            blurRadius: 12,
            color: Colors.black.withOpacity(0.03),
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Image.asset(
              assetPath,
              width: 48,
              height: 48,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: Color(0xFF94A3B8),
            size: 24,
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
    required this.iconColor,
  });

  final String assetPath;
  final String title;
  final String subtitle;
  final Color bg;
  final Color iconColor;
}
