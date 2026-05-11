import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tea_garden_project/core/shared/widgets/common_error_page.dart';
import 'package:tea_garden_project/features/auth/presentation/pages/registration_screen.dart';
import 'package:tea_garden_project/features/creche/presentation/screens/creche_login_screen.dart';
import 'package:tea_garden_project/features/creche/presentation/screens/student_attendance_screen.dart';
import 'package:tea_garden_project/features/health_center/presentation/pages/doctor_login_page.dart';
import 'package:tea_garden_project/features/health_center/presentation/pages/face_setup_page.dart';
import 'package:tea_garden_project/features/health_center/presentation/pages/health_center_page.dart';
import 'package:tea_garden_project/features/health_center/presentation/pages/health_login_page.dart';
import 'package:tea_garden_project/features/health_center/presentation/pages/nurse_login_page.dart';
import 'package:tea_garden_project/features/health_center/presentation/pages/role_dashboard_page.dart';
import 'package:tea_garden_project/features/health_center/presentation/services/health_session_service.dart';
import 'package:tea_garden_project/features/creche/presentation/screens/creche_home_page.dart';
import 'package:tea_garden_project/features/landing/presentation/pages/landing_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return AppRouter.createRouter();
});

class AppRouter {
  static GoRouter createRouter() {
    return GoRouter(
      errorBuilder: (context, state) => CommonErrorPage(
        error: '404, Not Found',
        stackTrace: StackTrace.fromString(
          'You are looking for something which doesn\'t exists',
        ),
        buttonText: 'Go to Home Page',
        onPressed: () {
          context.goNamed('landing');
        },
      ),
      initialLocation: '/',
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          name: 'landing',
          builder: (_, __) => const LandingPage(),
        ),
        GoRoute(
          path: '/creche',
          name: 'creche',
          builder: (_, __) =>
              const CrecheHomePage(initialModule: 'creche', lockModule: true),
        ),
        GoRoute(
          path: '/health',
          name: 'healthLogin',
          builder: (_, __) => const HealthLoginPage(),
        ),
        GoRoute(
          path: '/health-center',
          name: 'healthCenter',
          builder: (_, GoRouterState state) {
            final String role =
                state.uri.queryParameters['role'] ?? 'Health Staff';
            return HealthCenterPage(userRole: role);
          },
        ),
        GoRoute(
          path: '/health/doctor-face-setup',
          name: 'doctorFaceSetup',
          builder: (_, __) =>
              const FaceSetupPage(role: HealthSessionService.doctorRole),
        ),
        GoRoute(
          path: '/health/nurse-face-setup',
          name: 'nurseFaceSetup',
          builder: (_, __) =>
              const FaceSetupPage(role: HealthSessionService.nurseRole),
        ),
        GoRoute(
          path: '/health/admin-face-setup',
          name: 'adminFaceSetup',
          builder: (_, __) =>
              const FaceSetupPage(role: HealthSessionService.adminRole),
        ),
        GoRoute(
          path: '/health/doctor-login',
          name: 'doctorLogin',
          builder: (_, __) => const DoctorLoginPage(),
        ),
        GoRoute(
          path: '/health/nurse-login',
          name: 'nurseLogin',
          builder: (_, __) => const NurseLoginPage(),
        ),
        GoRoute(
          path: '/health/doctor-dashboard',
          name: 'doctorDashboard',
          builder: (_, __) =>
              const RoleDashboardPage(role: HealthSessionService.doctorRole),
        ),
        GoRoute(
          path: '/health/nurse-dashboard',
          name: 'nurseDashboard',
          builder: (_, __) =>
              const RoleDashboardPage(role: HealthSessionService.nurseRole),
        ),
        GoRoute(
          path: '/registration',
          name: 'registration',
          builder: (_, __) => const RegistrationScreen(),
        ),
        GoRoute(
          path: '/crecheLogin',
          name: 'crecheLogin',
          builder: (context, state) => const CrecheLoginScreen(),
        ),
        GoRoute(
          path: '/studentAttendence',
          name: 'studentAttendence',
          builder: (_, __) => const StudentAttendanceScreen(),
        ),
      ],
    );
  }
}
