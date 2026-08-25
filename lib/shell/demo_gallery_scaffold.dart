import 'package:flutter/material.dart';

import 'package:animations_mockup/demos/financial_dashboard/pages/financial_dashboard_page.dart';
import 'package:animations_mockup/demos/hospital_guide/data/mock_hospital_data.dart';
import 'package:animations_mockup/demos/hospital_guide/models/hospital_article.dart';
import 'package:animations_mockup/demos/hospital_guide/pages/article_detail_page.dart';
import 'package:animations_mockup/demos/hospital_guide/pages/hospital_home_page.dart';
import 'package:animations_mockup/demos/temperature_controller/pages/temperature_controller_page.dart';
import 'package:animations_mockup/shared/theme/app_animations.dart';
import 'package:animations_mockup/shared/theme/app_motion.dart';
import 'package:animations_mockup/shell/animated_bottom_nav.dart';
import 'package:animations_mockup/shell/demo_destination.dart';
import 'package:animations_mockup/shell/settings_page.dart';

class DemoGalleryScaffold extends StatefulWidget {
  const DemoGalleryScaffold({
    required this.themeMode,
    required this.shareUsageData,
    required this.richMotion,
    required this.onThemeModeChanged,
    required this.onShareUsageDataChanged,
    required this.onRichMotionChanged,
    super.key,
  });

  final ThemeMode themeMode;
  final bool shareUsageData;
  final bool richMotion;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<bool> onShareUsageDataChanged;
  final ValueChanged<bool> onRichMotionChanged;

  @override
  State<DemoGalleryScaffold> createState() => _DemoGalleryScaffoldState();
}

class _DemoGalleryScaffoldState extends State<DemoGalleryScaffold> {
  int _selectedIndex = 0;
  int _previousIndex = 0;

  void _openArticle(HospitalArticle article) {
    Navigator.of(context).push(_articleRoute(article));
  }

  Route<void> _articleRoute(HospitalArticle article) {
    final richMotion = AppMotion.enabled(context);
    return PageRouteBuilder<void>(
      transitionDuration:
          richMotion ? AppAnimations.pageForward : Duration.zero,
      reverseTransitionDuration:
          richMotion ? AppAnimations.pageReverse : Duration.zero,
      pageBuilder: (context, animation, secondaryAnimation) =>
          ArticleDetailPage(article: article),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (!richMotion) return child;
        final curvedAnimation = CurvedAnimation(
          parent: animation,
          curve: AppAnimations.standard,
          reverseCurve: AppAnimations.reverse,
        );

        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(curvedAnimation),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <DemoDestination>[
      DemoDestination(
        label: 'Hospital',
        icon: Icons.local_hospital_rounded,
        page: HospitalHomePage(
          categories: hospitalCategories,
          articles: hospitalArticles,
          onArticleSelected: _openArticle,
        ),
      ),
      const DemoDestination(
        label: 'Climate',
        icon: Icons.thermostat_rounded,
        page: TemperatureControllerPage(),
      ),
      const DemoDestination(
        label: 'Finance',
        icon: Icons.query_stats_rounded,
        page: FinancialDashboardPage(),
      ),
      DemoDestination(
        label: 'Settings',
        icon: Icons.tune_rounded,
        page: SettingsPage(
          themeMode: widget.themeMode,
          shareUsageData: widget.shareUsageData,
          richMotion: widget.richMotion,
          onThemeModeChanged: widget.onThemeModeChanged,
          onShareUsageDataChanged: widget.onShareUsageDataChanged,
          onRichMotionChanged: widget.onRichMotionChanged,
        ),
      ),
    ];

    return AppMotion(
      richMotion: widget.richMotion,
      child: Scaffold(
        extendBody: true,
        body: AnimatedSwitcher(
          duration: AppMotion.resolve(context, AppAnimations.tabSwitch),
          switchInCurve: AppAnimations.standard,
          switchOutCurve: AppAnimations.reverse,
          transitionBuilder: (child, animation) {
            final isIncoming =
                (child.key as ValueKey<int>).value == _selectedIndex;
            final direction = _selectedIndex > _previousIndex ? 1.0 : -1.0;
            final curved = CurvedAnimation(
              parent: animation,
              curve: AppAnimations.symmetric,
            );
            return SlideTransition(
              position: Tween<Offset>(
                begin: isIncoming
                    ? Offset(direction * 0.22, 0)
                    : Offset(-direction * 0.22, 0),
                end: Offset.zero,
              ).animate(curved),
              child: FadeTransition(opacity: animation, child: child),
            );
          },
          child: KeyedSubtree(
            key: ValueKey<int>(_selectedIndex),
            child: destinations[_selectedIndex].page,
          ),
        ),
        bottomNavigationBar: AnimatedBottomNav(
          destinations: destinations,
          selectedIndex: _selectedIndex,
          onSelected: (index) => setState(() {
            _previousIndex = _selectedIndex;
            _selectedIndex = index;
          }),
        ),
      ),
    );
  }
}
