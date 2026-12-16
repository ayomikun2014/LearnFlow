import 'dart:async';

import 'package:flutter/material.dart';
import 'package:learnflow/constants/dashboard_theme.dart';
import 'package:learnflow/widgets/dashboard/assessment_flow.dart';
import 'package:learnflow/widgets/dashboard/dashboard_cards.dart';
import 'package:learnflow/widgets/dashboard/dashboard_shimmer.dart';
import 'package:learnflow/widgets/dashboard/dashboard_sidebar.dart';

// Main student dashboard. Works on desktop web (sidebar) and phones/tablets (drawer).
class StudentDashboardScreen extends StatefulWidget {
  final Duration initialLoadDuration;

  const StudentDashboardScreen({
    super.key,
    this.initialLoadDuration = const Duration(seconds: 2),
  });

  @override
  State<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen> {
  // The core rule: until this is true, practice features stay locked.
  // (Swap this for your user profile provider later.)
  bool hasCompletedAssessment = false;

  // Brief initial skeleton shimmer while dashboard data loads
  bool _isLoading = true;
  Timer? _loadTimer;

  // The answers the student gave in the assessment
  AssessmentResult? profile;

  @override
  void initState() {
    super.initState();
    _loadTimer = Timer(widget.initialLoadDuration, () {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    });
  }

  @override
  void dispose() {
    _loadTimer?.cancel();
    super.dispose();
  }

  // Opens the 3-step assessment and unlocks the dashboard when it's finished
  Future<void> _openAssessment() async {
    final result = await showAssessmentFlow(context);
    if (result == null || !mounted) return;
    setState(() {
      profile = result;
      hasCompletedAssessment = true;
    });
  }

  // Any practice item: locked -> assessment, unlocked -> go to the feature
  void _onFeatureTap(String name) {
    if (!hasCompletedAssessment) {
      _openAssessment();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$name is coming soon')),
    );
  }

  void _onSidebarTap(SidebarItem item, int index) {
    if (index == 0) return; // already on the dashboard
    if (item.needsAssessment) {
      _onFeatureTap(item.label);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${item.label} is coming soon')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = DashTheme.of(context);
    final isDesktop = MediaQuery.sizeOf(context).width >= 960;

    if (isDesktop) {
      return Scaffold(
        backgroundColor: t.background,
        body: Row(
          children: [
            SizedBox(width: 250, child: _sidebar(closeDrawer: false)),
            Expanded(child: _mainArea(t, isDesktop: true)),
          ],
        ),
      );
    }

    // Mobile / tablet: app bar + drawer + bottom navigation
    return Scaffold(
      backgroundColor: t.background,
      appBar: AppBar(
        backgroundColor: t.card,
        foregroundColor: t.text,
        elevation: 0,
        title: Text(
          'IDEALABX',
          style: TextStyle(color: t.text, fontWeight: FontWeight.w800, letterSpacing: 0.8),
        ),
        actions: _topActions(t),
      ),
      drawer: Drawer(child: _sidebar(closeDrawer: true)),
      body: _mainArea(t, isDesktop: false),
      bottomNavigationBar: NavigationBar(
        backgroundColor: t.card,
        selectedIndex: 0,
        onDestinationSelected: (i) {
          const map = {1: 1, 2: 4, 3: 8}; // bottom tab -> sidebar item
          final item = sidebarItems[map[i] ?? 0];
          if (i != 0) _onSidebarTap(item, map[i]!);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.library_books_outlined), label: 'Practice'),
          NavigationDestination(icon: Icon(Icons.assignment_outlined), label: 'Mock Exams'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), label: 'Progress'),
        ],
      ),
    );
  }

  Widget _sidebar({required bool closeDrawer}) {
    return DashboardSidebar(
      hasCompletedAssessment: hasCompletedAssessment,
      selectedIndex: 0,
      onItemTap: (item, index) {
        // Close the drawer first so the dialog doesn't open behind it
        if (closeDrawer) Navigator.pop(context);
        _onSidebarTap(item, index);
      },
    );
  }

  // Bell + dark mode + help icons shared by the desktop header and the mobile app bar
  List<Widget> _topActions(DashTheme t) {
    return [
      Stack(
        alignment: Alignment.center,
        children: [
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.notifications_none, color: t.textMuted),
          ),
          if (!hasCompletedAssessment)
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
              ),
            ),
        ],
      ),
      IconButton(
        // Flips the whole app between light and dark mode
        onPressed: () => appThemeMode.value = t.isDark ? ThemeMode.light : ThemeMode.dark,
        icon: Icon(
          t.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          color: t.textMuted,
        ),
      ),
      IconButton(
        onPressed: () {},
        icon: Icon(Icons.help_outline, color: t.textMuted),
      ),
    ];
  }

  // Banner (fixed at top) + scrollable dashboard content
  Widget _mainArea(DashTheme t, {required bool isDesktop}) {
    return Column(
      children: [
        if (!_isLoading && !hasCompletedAssessment) _banner(t),
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth;
              final pad = w >= 700 ? 24.0 : 16.0;
              final contentWidth = (w - pad * 2).clamp(0.0, 1400.0);
              return SingleChildScrollView(
                padding: EdgeInsets.all(pad),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1400),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _isLoading
                          ? DashboardShimmer(
                              key: const ValueKey('dashboard_shimmer'),
                              width: contentWidth,
                              isDesktop: isDesktop,
                            )
                          : KeyedSubtree(
                              key: const ValueKey('dashboard_content'),
                              child: _content(t, contentWidth, isDesktop),
                            ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // The persistent amber "Action Required" banner
  Widget _banner(DashTheme t) {
    final message = Text.rich(
      TextSpan(
        style: TextStyle(color: t.bannerText, fontSize: 13, height: 1.4),
        children: const [
          TextSpan(text: '⚠️ Action Required: ', style: TextStyle(fontWeight: FontWeight.w800)),
          TextSpan(
            text:
                'Complete your exam profile and initial assessment to unlock AI practice and mock tests.',
          ),
        ],
      ),
    );

    final button = FilledButton(
      onPressed: _openAssessment,
      style: FilledButton.styleFrom(
        backgroundColor: t.bannerText,
        foregroundColor: t.isDark ? Colors.black : Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
      ),
      child: const Text('Complete Assessment Now (2 Mins) →'),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: t.bannerFill,
        border: Border(bottom: BorderSide(color: t.bannerBorder)),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          if (c.maxWidth < 760) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                message,
                const SizedBox(height: 10),
                SizedBox(width: double.infinity, child: button),
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: message),
              const SizedBox(width: 16),
              button,
            ],
          );
        },
      ),
    );
  }

  Widget _content(DashTheme t, double w, bool isDesktop) {
    final locked = !hasCompletedAssessment;
    final targetLabel = profile?.targetLabel ?? 'Unset';
    final examName = profile?.exam ?? 'IELTS Academic';
    final days = profile?.daysUntilExam ?? 0;

    final trajectory = ScoreTrajectoryCard(
      locked: locked,
      targetLabel: targetLabel,
      onStart: _openAssessment,
    );
    final plan = DailyPlanCard(
      locked: locked,
      onLockedTap: _openAssessment,
      onTaskAction: _onFeatureTap,
    );
    final readiness = ReadinessCard(
      locked: locked,
      daysRemaining: days,
      targetLabel: targetLabel,
      examName: examName,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header(t, w, isDesktop),
        const SizedBox(height: 16),
        _statusPills(locked),
        const SizedBox(height: 20),

        // Row 1: trajectory, daily plan, readiness
        if (w >= 1000)
          _equalRow([trajectory, plan, readiness], const [4, 4, 3])
        else if (w >= 700) ...[
          _equalRow([trajectory, plan], const [1, 1]),
          const SizedBox(height: 16),
          readiness,
        ] else ...[
          trajectory,
          const SizedBox(height: 16),
          plan,
          const SizedBox(height: 16),
          readiness,
        ],
        const SizedBox(height: 16),

        // Row 2: recent assessments and AI fixes
        if (w >= 900)
          _equalRow(
            [
              RecentAssessmentsCard(locked: locked, onViewReport: _onFeatureTap),
              AiFixesCard(locked: locked),
            ],
            const [3, 2],
          )
        else ...[
          RecentAssessmentsCard(locked: locked, onViewReport: _onFeatureTap),
          const SizedBox(height: 16),
          AiFixesCard(locked: locked),
        ],
        const SizedBox(height: 24),

        // Row 3: practice bank quick jump
        _sectionTitle(t, 'Practice Bank Quick Jump & Upcoming Events'),
        MockExamBanner(
          locked: locked,
          onPressed: () => _onFeatureTap('Full Mock Exam'),
        ),
        const SizedBox(height: 24),

        // Bottom row: skill cards
        _sectionTitle(t, 'Quick Skills Practice'),
        _skillCards(w, locked),
      ],
    );
  }

  Widget _sectionTitle(DashTheme t, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: TextStyle(color: t.text, fontSize: 15, fontWeight: FontWeight.w800),
      ),
    );
  }

  // Title, breadcrumb and (on bigger screens) search + icons
  Widget _header(DashTheme t, double w, bool isDesktop) {
    final welcome = hasCompletedAssessment
        ? 'Welcome back, David! Your plan is ready. 👋'
        : 'Welcome to IDEALABX, David! Let’s get you test-ready. 👋';
    final crumb = hasCompletedAssessment ? 'Overview' : 'Setup Required';

    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          welcome,
          style: TextStyle(
            color: t.text,
            fontSize: w >= 700 ? 22 : 19,
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 4),
        Text.rich(
          TextSpan(
            style: TextStyle(color: t.textMuted, fontSize: 12.5),
            children: [
              const TextSpan(text: 'Dashboard  ›  '),
              TextSpan(
                text: crumb,
                style: TextStyle(
                  color: hasCompletedAssessment ? t.textMuted : t.bannerText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    // On phones the icons live in the AppBar, so only show the title here
    if (!isDesktop) return title;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: title),
        const SizedBox(width: 16),
        SizedBox(
          width: 300,
          child: TextField(
            style: TextStyle(color: t.text, fontSize: 13),
            decoration: InputDecoration(
              isDense: true,
              hintText: 'Search practice topics, tests, vocabulary...',
              hintStyle: TextStyle(color: t.textMuted, fontSize: 12.5),
              prefixIcon: Icon(Icons.search, size: 18, color: t.textMuted),
              filled: true,
              fillColor: t.card,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: t.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: t.border),
              ),
            ),
          ),
        ),
        ..._topActions(t),
      ],
    );
  }

  // The 4 status pills: exam, target score, exam date, streak
  Widget _statusPills(bool locked) {
    final p = profile;
    final flag = (p?.isCelpip ?? false) ? '🇨🇦' : '🇬🇧';
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: locked
          ? const [
              StatusPill(text: 'Target Exam: Unset ⚠️', warning: true),
              StatusPill(text: 'Target Band: Pending'),
              StatusPill(text: 'Exam Date: Not Set'),
              StatusPill(text: '🔥 0-Day Streak', warning: true),
            ]
          : [
              StatusPill(text: '$flag Target: ${p!.exam}'),
              StatusPill(text: '🎯 Target: ${p.targetLabel}'),
              StatusPill(text: '📅 Exam in ${p.daysUntilExam} Days'),
              const StatusPill(text: '🔥 5-Day Streak'),
            ],
    );
  }

  // Puts cards side by side with the same height
  Widget _equalRow(List<Widget> children, List<int> flex) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 16),
            Expanded(flex: flex[i], child: children[i]),
          ],
        ],
      ),
    );
  }

  // 4 cards across on desktop, 2 across on phones and tablets
  Widget _skillCards(double w, bool locked) {
    const gap = 16.0;
    final columns = w >= 1000 ? 4 : 2;
    final cardWidth = (w - gap * (columns - 1)) / columns;

    final skills = [
      (Icons.headphones_outlined, 'Listening Bank', 120),
      (Icons.menu_book_outlined, 'Reading Bank', 150),
      (Icons.edit_outlined, 'Writing Bank', 80),
      (Icons.mic_none_outlined, 'Speaking Bank', 95),
    ];

    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final s in skills)
          SizedBox(
            width: cardWidth,
            child: SkillCard(
              icon: s.$1,
              title: s.$2,
              exerciseCount: s.$3,
              locked: locked,
              onTap: () => _onFeatureTap(s.$2),
            ),
          ),
      ],
    );
  }
}
