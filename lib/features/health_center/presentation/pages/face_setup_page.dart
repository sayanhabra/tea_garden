import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tea_garden_project/features/health_center/presentation/services/health_session_service.dart';
import 'package:tea_garden_project/shared/utils/responsive_utils.dart';
import 'package:tea_garden_project/shared/widgets/app_text.dart';

class FaceSetupPage extends StatefulWidget {
  const FaceSetupPage({super.key, required this.role});

  final String role;

  @override
  State<FaceSetupPage> createState() => _FaceSetupPageState();
}

class _FaceSetupPageState extends State<FaceSetupPage>
    with SingleTickerProviderStateMixin {
  CameraController? _cameraController;
  bool _cameraReady = false;
  bool _isScanning = false;
  String? _cameraError;
  double _scanProgress = 0;
  Timer? _scanTimer;
  late final AnimationController _scanLineController;
  bool _autoScanTriggered = false;

  String get _roleDisplayLabel {
    if (widget.role == HealthSessionService.doctorRole) return 'Doctor';
    if (widget.role == HealthSessionService.nurseRole) return 'Nurse';
    if (widget.role == HealthSessionService.adminRole) return 'Admin';
    return 'Staff';
  }

  String get _postScanRoute {
    if (widget.role == HealthSessionService.doctorRole)
      return '/health/doctor-dashboard';
    if (widget.role == HealthSessionService.nurseRole)
      return '/health/nurse-dashboard';
    if (widget.role == HealthSessionService.adminRole)
      return '/health-center?role=Admin';
    return '/health';
  }

  @override
  void initState() {
    super.initState();
    _scanLineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _initCamera();
  }

  @override
  void dispose() {
    _scanTimer?.cancel();
    _scanLineController.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _initCamera() async {
    try {
      final List<CameraDescription> cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _cameraError = 'No camera found on this device.');
        return;
      }

      final CameraDescription selectedCamera = cameras.firstWhere(
        (CameraDescription camera) =>
            camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final CameraController controller = CameraController(
        selectedCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await controller.initialize();
      if (!mounted) return;
      setState(() {
        _cameraController = controller;
        _cameraReady = true;
        _cameraError = null;
      });

      if (!_autoScanTriggered) {
        _autoScanTriggered = true;
        Future<void>.delayed(const Duration(milliseconds: 450), () {
          if (!mounted) return;
          _startScan();
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cameraReady = false;
        _cameraError = 'Camera permission needed for face scan.';
      });
    }
  }

  Future<void> _startScan() async {
    if (_isScanning) return;

    setState(() {
      _isScanning = true;
      _scanProgress = 0;
    });

    _scanTimer?.cancel();
    _scanTimer = Timer.periodic(const Duration(milliseconds: 120), (
      Timer timer,
    ) async {
      if (!mounted) {
        timer.cancel();
        return;
      }

      final double next = _scanProgress + 0.04;
      if (next >= 1) {
        timer.cancel();
        setState(() => _scanProgress = 1);
        await Future<void>.delayed(const Duration(milliseconds: 400));
        if (!mounted) return;
        await HealthSessionService.markFaceSetupDone(widget.role);
        await HealthSessionService.markLogin(widget.role);
        if (!mounted) return;
        context.go(_postScanRoute);
        return;
      }

      setState(() => _scanProgress = next);
    });
  }

  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context);

    final String roleLabel = _roleDisplayLabel;
    final double scanWidth = ResponsiveUtils.w(290);
    final double scanHeight = ResponsiveUtils.h(390);

    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (_cameraReady && _cameraController != null)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _cameraController!.value.previewSize!.height,
                height: _cameraController!.value.previewSize!.width,
                child: CameraPreview(_cameraController!),
              ),
            )
          else
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[Color(0xFF0F172A), Color(0xFF1E293B)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: const Icon(
                Icons.videocam_off_rounded,
                color: Colors.white70,
                size: 56,
              ),
            ),
          Container(color: Colors.black.withValues(alpha: 0.34)),
          Center(
            child: SizedBox(
              width: scanWidth,
              height: scanHeight,
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.9),
                    width: 2.2,
                  ),
                ),
                child: Stack(
                  children: <Widget>[
                    Container(
                      color: const Color(0xFF020617).withValues(alpha: 0.04),
                    ),
                    if (_isScanning)
                      AnimatedBuilder(
                        animation: _scanLineController,
                        builder: (BuildContext context, Widget? child) {
                          return Positioned(
                            top: (_scanLineController.value * (scanHeight - 10))
                                .clamp(0, scanHeight - 10),
                            left: 18,
                            right: 18,
                            child: Container(
                              height: 3.5,
                              decoration: BoxDecoration(
                                color: const Color(0xFF22D3EE),
                                borderRadius: BorderRadius.circular(100),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: const Color(
                                      0xFF22D3EE,
                                    ).withValues(alpha: 0.85),
                                    blurRadius: 12,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: ResponsiveUtils.w(10),
            right: ResponsiveUtils.w(10),
            top: ResponsiveUtils.h(6),
            child: SafeArea(
              bottom: false,
              child: Row(
                children: <Widget>[
                  IconButton(
                    onPressed: _isScanning ? null : () => context.go('/health'),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                    ),
                  ),
                  Expanded(
                    child: AppText(
                      '$roleLabel Face Scan',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(width: ResponsiveUtils.w(44)),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                ResponsiveUtils.w(16),
                ResponsiveUtils.h(14),
                ResponsiveUtils.w(16),
                ResponsiveUtils.h(18),
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Colors.black.withValues(alpha: 0),
                    Colors.black.withValues(alpha: 0.55),
                    Colors.black.withValues(alpha: 0.72),
                  ],
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    AppText(
                      _cameraError ??
                          (_isScanning
                              ? 'Scanning face map... keep your face inside frame'
                              : 'Hold device steady and align face inside frame'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.95),
                      ),
                    ),
                    SizedBox(height: ResponsiveUtils.h(10)),
                    LinearProgressIndicator(
                      value: _isScanning ? _scanProgress : 0,
                      minHeight: 7,
                      borderRadius: BorderRadius.circular(99),
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF22D3EE),
                      ),
                    ),
                    SizedBox(height: ResponsiveUtils.h(14)),
                    AppText(
                      _cameraError == null
                          ? (_isScanning
                                ? 'Scan in progress...'
                                : 'Initializing scan...')
                          : 'Please enable camera permission to continue.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
