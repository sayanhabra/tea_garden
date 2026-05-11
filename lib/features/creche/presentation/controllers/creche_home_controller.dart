import 'package:flutter_riverpod/flutter_riverpod.dart';

enum DashboardModule { creche, medical }

enum ActivityStatus { completed, pending, critical }

class MetricItem {
  const MetricItem({
    required this.label,
    required this.value,
    required this.trend,
  });

  final String label;
  final String value;
  final String trend;
}

class ActivityItem {
  const ActivityItem({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.status,
  });

  final String title;
  final String subtitle;
  final String time;
  final ActivityStatus status;
}

class HomeState {
  const HomeState({
    this.title = 'Tea Garden Command Center',
    this.subtitle = 'Realtime childcare and health operations',
    this.selectedModule = DashboardModule.creche,
    this.metrics = const <MetricItem>[],
    this.activities = const <ActivityItem>[],
  });

  final String title;
  final String subtitle;
  final DashboardModule selectedModule;
  final List<MetricItem> metrics;
  final List<ActivityItem> activities;

  HomeState copyWith({
    String? title,
    String? subtitle,
    DashboardModule? selectedModule,
    List<MetricItem>? metrics,
    List<ActivityItem>? activities,
  }) {
    return HomeState(
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      selectedModule: selectedModule ?? this.selectedModule,
      metrics: metrics ?? this.metrics,
      activities: activities ?? this.activities,
    );
  }
}

class HomeController extends StateNotifier<HomeState> {
  HomeController()
      : super(
          HomeState(
            metrics: _crecheMetrics,
            activities: _crecheActivities,
          ),
        );

  void selectModule(DashboardModule module) {
    if (module == state.selectedModule) {
      return;
    }

    state = state.copyWith(
      selectedModule: module,
      metrics:
          module == DashboardModule.creche ? _crecheMetrics : _medicalMetrics,
      activities: module == DashboardModule.creche
          ? _crecheActivities
          : _medicalActivities,
    );
  }

  void addDummyEntry() {
    final String moduleText =
        state.selectedModule == DashboardModule.creche ? 'Creche' : 'Medical';

    final ActivityItem newEntry = ActivityItem(
      title: '$moduleText record synced',
      subtitle: 'Manual demo entry added from dashboard',
      time: 'Just now',
      status: ActivityStatus.completed,
    );

    final List<ActivityItem> updated = <ActivityItem>[
      newEntry,
      ...state.activities
    ];
    state = state.copyWith(activities: updated);
  }

  static const List<MetricItem> _crecheMetrics = <MetricItem>[
    MetricItem(label: 'Children Present', value: '126', trend: '+8% today'),
    MetricItem(label: 'Food Compliance', value: '94%', trend: '+2% weekly'),
    MetricItem(label: 'Health Checks', value: '89', trend: '12 pending'),
    MetricItem(label: 'Photo Verifications', value: '312', trend: 'All synced'),
  ];

  static const List<MetricItem> _medicalMetrics = <MetricItem>[
    MetricItem(label: 'Doctors Present', value: '14', trend: '2 on field'),
    MetricItem(label: 'Patients Registered', value: '207', trend: '+17 today'),
    MetricItem(label: 'E-Prescriptions', value: '176', trend: '97% digital'),
    MetricItem(label: 'Critical Alerts', value: '6', trend: 'Needs review'),
  ];

  static const List<ActivityItem> _crecheActivities = <ActivityItem>[
    ActivityItem(
      title: 'Morning attendance completed',
      subtitle: 'Kasturi Tea Estate Creche - Block A',
      time: '08:20 AM',
      status: ActivityStatus.completed,
    ),
    ActivityItem(
      title: 'Food quantity mismatch flagged',
      subtitle: 'Rangamati Unit - Lunch batch',
      time: '11:45 AM',
      status: ActivityStatus.critical,
    ),
    ActivityItem(
      title: 'Height and weight records pending',
      subtitle: '21 children need measurement update',
      time: '01:30 PM',
      status: ActivityStatus.pending,
    ),
  ];

  static const List<ActivityItem> _medicalActivities = <ActivityItem>[
    ActivityItem(
      title: 'Doctor attendance verified',
      subtitle: 'Dispensary 3 - Live photo submitted',
      time: '09:10 AM',
      status: ActivityStatus.completed,
    ),
    ActivityItem(
      title: 'New patient registered',
      subtitle: 'Patient ID: TG-MB-4021',
      time: '10:55 AM',
      status: ActivityStatus.completed,
    ),
    ActivityItem(
      title: 'Prescription queue pending',
      subtitle: '11 consultations awaiting closure',
      time: '12:40 PM',
      status: ActivityStatus.pending,
    ),
  ];
}

final crecheHomeControllerProvider =
    StateNotifierProvider<HomeController, HomeState>(
  (ref) => HomeController(),
);
