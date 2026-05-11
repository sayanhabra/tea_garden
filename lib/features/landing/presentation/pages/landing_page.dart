import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tea_garden_project/shared/utils/responsive_utils.dart';
import 'package:tea_garden_project/shared/widgets/app_text.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  /// Responsive font sizes: slightly larger on tablet, scaled via [ResponsiveUtils.sp].
  static double _spWelcome() =>
      ResponsiveUtils.sp(ResponsiveUtils.isTablet ? 22 : 22);

  static double _spMainTitle() =>
      ResponsiveUtils.sp(ResponsiveUtils.isTablet ? 38 : 38);

  static double _spTagline() =>
      ResponsiveUtils.sp(ResponsiveUtils.isTablet ? 15 : 15);

  static double _spFooter() =>
      ResponsiveUtils.sp(ResponsiveUtils.isTablet ? 13 : 13);

  static double _logoSize() => ResponsiveUtils.h(128);

  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Image.asset(
            'assets/images/landing_bg.png',
            fit: BoxFit.cover,
            alignment: Alignment.center,
            filterQuality: FilterQuality.high,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  const Color(0xFF0F172A).withOpacity(0.18),
                  const Color(0xFF0F172A).withOpacity(0.30),
                ],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                ResponsiveUtils.w(20),
                ResponsiveUtils.h(24),
                ResponsiveUtils.w(20),
                ResponsiveUtils.h(14),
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
                      SizedBox(height: ResponsiveUtils.h(32)),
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
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white.withOpacity(0.95),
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
                        style:
                            Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: _spMainTitle(),
                          height: 1.15,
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
                              color: Colors.white.withOpacity(0.9),
                              fontSize: _spTagline(),
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                      ),
                      SizedBox(height: ResponsiveUtils.h(46)),
                      _ModuleWelcomeCard(
                        iconPath: 'assets/images/creche.png',
                        title: 'Creche',
                        subtitle: 'Childcare & Nursery',
                        onTap: () => context.push('/crecheLogin'),
                      ),
                      SizedBox(height: ResponsiveUtils.h(16)),
                      _ModuleWelcomeCard(
                        iconPath: 'assets/images/health_center.png',
                        title: 'Health',
                        subtitle: 'Medical Services',
                        onTap: () => context.push('/health'),
                      ),
                      SizedBox(height: ResponsiveUtils.h(8)),
                      InkWell(
                        onTap: () => context.push('/registration'),
                        child: RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'Are not registered? ',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Colors.white.withOpacity(0.95),
                                      fontSize: _spTagline(),
                                      fontWeight: FontWeight.w600,
                                      height: 1.4,
                                    ),
                              ),
                              TextSpan(
                                text: 'Register Now',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Colors.red,
                                      fontSize: _spTagline(),
                                      fontWeight: FontWeight.w600,
                                      height: 1.4,
                                      decoration: TextDecoration.underline,
                                      decorationColor: Colors.white,
                                      decorationThickness: 2,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: ResponsiveUtils.h(56)),
                      AppText(
                        'For any Technical help  (033)24148150 |',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.white.withOpacity(0.95),
                              fontSize: _spFooter(),
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                      ),
                      SizedBox(height: ResponsiveUtils.h(6)),
                      AppText(
                        'Monday to Friday: 10:00 AM to 6:00 PM',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.white.withOpacity(0.95),
                              fontSize: _spFooter(),
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                      ),
                      SizedBox(height: ResponsiveUtils.h(16)),
                      AppText(
                        'By Continuing, you agree to Terms & Conditions',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.white.withOpacity(0.92),
                              fontSize: _spFooter(),
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                      ),
                      SizedBox(height: ResponsiveUtils.h(8)),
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

class _ModuleWelcomeCard extends StatelessWidget {
  const _ModuleWelcomeCard({
    required this.iconPath,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String iconPath;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double titleSp = ResponsiveUtils.sp(
      ResponsiveUtils.isTablet ? 19 : 19,
    );
    final double subtitleSp = ResponsiveUtils.sp(
      ResponsiveUtils.isTablet ? 13 : 13,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveUtils.w(18),
            vertical: ResponsiveUtils.h(14),
          ),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.22),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withOpacity(0.55),
              width: 1.2,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF0F172A).withOpacity(0.18),
                blurRadius: 16,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                radius: ResponsiveUtils.w(30),
                backgroundColor: Colors.white.withOpacity(0.9),
                child: CircleAvatar(
                  radius: ResponsiveUtils.w(28),
                  backgroundImage: AssetImage(iconPath),
                  backgroundColor: Colors.transparent,
                ),
              ),
              SizedBox(width: ResponsiveUtils.w(14)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    AppText(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: titleSp,
                            height: 1.2,
                          ),
                    ),
                    AppText(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white.withOpacity(0.95),
                            fontWeight: FontWeight.w600,
                            fontSize: subtitleSp,
                            height: 1.25,
                          ),
                    ),
                  ],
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
    );
  }
}
