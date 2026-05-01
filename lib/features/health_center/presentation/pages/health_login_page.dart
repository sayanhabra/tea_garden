import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tea_garden_project/shared/utils/responsive_utils.dart';
import 'package:tea_garden_project/shared/widgets/app_text.dart';

/// Health Center role selection — matches landing-style welcome + glass role rows.
class HealthLoginPage extends StatelessWidget {
  const HealthLoginPage({super.key});

  static double _spWelcome() => ResponsiveUtils.sp(22);
  static double _spMainTitle() => ResponsiveUtils.sp(38);
  static double _spTagline() => ResponsiveUtils.sp(15);
  static double _spFooter() => ResponsiveUtils.sp(14);
  static double _logoSize() => ResponsiveUtils.h(128);

  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => context.go('/'),
          icon: const IconTheme(
            data: IconThemeData(color: Colors.white),
            child: BackButtonIcon(),
          ),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Blurred background (same asset as landing)
          Positioned.fill(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Image.asset(
                'assets/images/landing_bg.png',
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                filterQuality: FilterQuality.high,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  const Color(0xFF0F172A).withValues(alpha: 0.42),
                  const Color(0xFF0F172A).withValues(alpha: 0.58),
                ],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                ResponsiveUtils.w(20),
                ResponsiveUtils.h(14),
                ResponsiveUtils.w(20),
                ResponsiveUtils.h(20),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: ResponsiveUtils.isTablet
                        ? ResponsiveUtils.w(520)
                        : double.infinity,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      SizedBox(height: ResponsiveUtils.h(24)),
                      Align(
                        alignment: Alignment.center,
                        child: Image.asset(
                          'assets/images/app_logo.png',
                          height: _logoSize(),
                          width: _logoSize(),
                          fit: BoxFit.contain,
                        ),
                      ),
                      SizedBox(height: ResponsiveUtils.h(14)),
                      AppText(
                        'Welcome to',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: Colors.white.withValues(alpha: 0.95),
                              fontWeight: FontWeight.w800,
                              fontSize: _spWelcome(),
                              height: 1.2,
                              shadows: const <Shadow>[
                                Shadow(
                                  color: Color(0x88000000),
                                  blurRadius: 12,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                      ),
                      SizedBox(height: ResponsiveUtils.h(4)),
                      AppText(
                        'Tea Garden',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: _spMainTitle(),
                              height: 1.12,
                              shadows: const <Shadow>[
                                Shadow(
                                  color: Color(0x88000000),
                                  blurRadius: 14,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                      ),
                      SizedBox(height: ResponsiveUtils.h(12)),
                      AppText(
                        'Digital Solution for Tea Garden\nCreches & Health Centers',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: _spTagline(),
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: ResponsiveUtils.h(36)),
                      _HealthRoleGlassCard(
                        label: 'Doctor',
                        imagePath: 'assets/images/doctor.png',
                        onTap: () => context.go('/health/doctor-face-setup'),
                      ),
                      SizedBox(height: ResponsiveUtils.h(14)),
                      _HealthRoleGlassCard(
                        label: 'Nurse',
                        imagePath: 'assets/images/nurse.png',
                        onTap: () => context.go('/health/nurse-face-setup'),
                      ),
                      SizedBox(height: ResponsiveUtils.h(14)),
                      _HealthRoleGlassCard(
                        label: 'Admin',
                        imagePath: 'assets/images/admin.png',
                        onTap: () => context.go('/health/admin-face-setup'),
                      ),
                      SizedBox(height: ResponsiveUtils.h(40)),
                      GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: AppText(
                                'Password recovery will be available soon.',
                              ),
                            ),
                          );
                        },
                        child: Text.rich(
                          TextSpan(
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.95),
                                  fontSize: _spFooter(),
                                  fontWeight: FontWeight.w700,
                                  height: 1.35,
                                ),
                            children: <InlineSpan>[
                              const TextSpan(text: 'Forgot Password ? '),
                              TextSpan(
                                text: 'Click Here',
                                style: const TextStyle(
                                  decoration: TextDecoration.underline,
                                  decorationColor: Colors.white,
                                ),
                              ),
                              const TextSpan(text: ' to continue'),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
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

class _HealthRoleGlassCard extends StatelessWidget {
  const _HealthRoleGlassCard({
    required this.label,
    required this.imagePath,
    required this.onTap,
  });

  final String label;
  final String imagePath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double titleSp = ResponsiveUtils.sp(19);
    final double outerR = ResponsiveUtils.w(30);
    final double ring = ResponsiveUtils.w(2);
    final double cardR = ResponsiveUtils.w(26);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(cardR),
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(cardR),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveUtils.w(10),
                vertical: ResponsiveUtils.h(10),
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.20),
                borderRadius: BorderRadius.circular(cardR),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.55),
                  width: 1.4,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.2),
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: outerR * 2,
                    height: outerR * 2,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFFBBF24),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: const Color(
                            0xFFFBBF24,
                          ).withValues(alpha: 0.35),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    padding: EdgeInsets.all(ring),
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: ClipOval(
                        child: Image.asset(imagePath, fit: BoxFit.cover),
                      ),
                    ),
                  ),
                  SizedBox(width: ResponsiveUtils.w(18)),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: AppText(
                        label,
                        textAlign: TextAlign.left,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: titleSp,
                        ),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.white,
                    size: ResponsiveUtils.sp(24),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
