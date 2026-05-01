import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tea_garden_project/features/health_center/presentation/services/health_session_service.dart';
import 'package:tea_garden_project/shared/utils/responsive_utils.dart';
import 'package:tea_garden_project/shared/widgets/app_text.dart';

class DoctorLoginPage extends StatefulWidget {
  const DoctorLoginPage({super.key});

  @override
  State<DoctorLoginPage> createState() => _DoctorLoginPageState();
}

class _DoctorLoginPageState extends State<DoctorLoginPage> {
  bool? _faceSetupDone;

  @override
  void initState() {
    super.initState();
    _loadFaceSetup();
  }

  Future<void> _loadFaceSetup() async {
    final bool done = await HealthSessionService.isFaceSetupDone(
      HealthSessionService.doctorRole,
    );
    if (!mounted) return;
    setState(() => _faceSetupDone = done);
  }

  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context);

    if (_faceSetupDone == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => context.go('/health'),
          icon: const IconTheme(
            data: IconThemeData(color: Colors.white),
            child: BackButtonIcon(),
          ),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Image.asset('assets/images/landing_bg.png', fit: BoxFit.cover),
          Container(color: const Color(0xFF0F172A).withOpacity(0.45)),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(ResponsiveUtils.w(20)),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: ResponsiveUtils.w(420)),
                  child: Container(
                    padding: EdgeInsets.all(ResponsiveUtils.w(18)),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.93),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        AppText(
                          'Doctor Login',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        SizedBox(height: ResponsiveUtils.h(12)),
                        if (!_faceSetupDone!) ...<Widget>[
                          const _LoginField(label: 'Doctor ID'),
                          SizedBox(height: ResponsiveUtils.h(10)),
                          const _LoginField(
                            label: 'Password',
                            isPassword: true,
                          ),
                          SizedBox(height: ResponsiveUtils.h(14)),
                          ElevatedButton(
                            onPressed: () =>
                                context.go('/health/doctor-face-setup'),
                            child: const AppText('First-Time Login'),
                          ),
                        ] else ...<Widget>[
                          AppText(
                            'Face setup already completed. Continue with face login.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: const Color(0xFF475569)),
                          ),
                          SizedBox(height: ResponsiveUtils.h(14)),
                          ElevatedButton(
                            onPressed: () async {
                              await HealthSessionService.markLogin(
                                HealthSessionService.doctorRole,
                              );
                              if (!context.mounted) return;
                              context.go('/health/doctor-dashboard');
                            },
                            child: const AppText('Login with Face'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginField extends StatelessWidget {
  const _LoginField({required this.label, this.isPassword = false});

  final String label;
  final bool isPassword;

  @override
  Widget build(BuildContext context) {
    return TextField(
      obscureText: isPassword,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
