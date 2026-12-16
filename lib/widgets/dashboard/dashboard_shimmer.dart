import 'package:flutter/material.dart';
import 'package:learnflow/constants/dashboard_theme.dart';
import 'package:shimmer/shimmer.dart';

/// Skeleton loading placeholder mirroring the layout of [StudentDashboardScreen].
class DashboardShimmer extends StatelessWidget {
  final double width;
  final bool isDesktop;

  const DashboardShimmer({
    super.key,
    required this.width,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    final t = DashTheme.of(context);
    final trajectory = _trajectoryCard(t);
    final plan = _dailyPlanCard(t);
    final readiness = _readinessCard(t);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header(t),
        const SizedBox(height: 16),
        _statusPills(t),
        const SizedBox(height: 20),

        // Row 1: trajectory, daily plan, readiness
        if (width >= 1000)
          _cardRow([trajectory, plan, readiness], const [4, 4, 3])
        else if (width >= 700) ...[
          _cardRow([trajectory, plan], const [1, 1]),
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
        if (width >= 900)
          _cardRow(
            [_recentAssessmentsCard(t), _aiFixesCard(t)],
            const [3, 2],
          )
        else ...[
          _recentAssessmentsCard(t),
          const SizedBox(height: 16),
          _aiFixesCard(t),
        ],
        const SizedBox(height: 24),

        // Row 3: mock exam banner
        _sectionTitle(t, width: 240),
        _mockExamCard(t),
        const SizedBox(height: 24),

        // Bottom row: skill cards
        _sectionTitle(t, width: 180),
        _skillCards(t),
      ],
    );
  }

  Widget _cardRow(List<Widget> children, List<int> flex) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: 16),
          Expanded(flex: flex[i], child: children[i]),
        ],
      ],
    );
  }

  Widget _header(DashTheme t) {
    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ShimmerBox(color: t.shimmerBase, width: 260, height: 24),
        const SizedBox(height: 8),
        _ShimmerBox(color: t.shimmerBase, width: 170, height: 14),
      ],
    );

    return Shimmer.fromColors(
      baseColor: t.shimmerBase,
      highlightColor: t.shimmerHighlight,
      child: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: left),
                const SizedBox(width: 16),
                _ShimmerBox(
                  color: t.shimmerBase,
                  width: 300,
                  height: 42,
                  radius: 10,
                ),
                const SizedBox(width: 12),
                _ShimmerBox(
                  color: t.shimmerBase,
                  width: 36,
                  height: 36,
                  radius: 18,
                ),
                const SizedBox(width: 8),
                _ShimmerBox(
                  color: t.shimmerBase,
                  width: 36,
                  height: 36,
                  radius: 18,
                ),
                const SizedBox(width: 8),
                _ShimmerBox(
                  color: t.shimmerBase,
                  width: 36,
                  height: 36,
                  radius: 18,
                ),
              ],
            )
          : left,
    );
  }

  Widget _statusPills(DashTheme t) {
    const widths = [135.0, 120.0, 125.0, 115.0];
    return Shimmer.fromColors(
      baseColor: t.shimmerBase,
      highlightColor: t.shimmerHighlight,
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final w in widths)
            _ShimmerBox(
              color: t.shimmerBase,
              width: w,
              height: 30,
              radius: 20,
            ),
        ],
      ),
    );
  }

  Widget _sectionTitle(DashTheme t, {required double width}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Shimmer.fromColors(
        baseColor: t.shimmerBase,
        highlightColor: t.shimmerHighlight,
        child: _ShimmerBox(color: t.shimmerBase, width: width, height: 18),
      ),
    );
  }

  Widget _trajectoryCard(DashTheme t) {
    return _ShimmerCard(
      theme: t,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final gauge = _ShimmerBox(
            color: t.shimmerBase,
            width: 120,
            height: 80,
            radius: 16,
          );
          final details = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ShimmerBox(color: t.shimmerBase, width: 150, height: 14),
              const SizedBox(height: 8),
              _ShimmerBox(color: t.shimmerBase, height: 12),
              const SizedBox(height: 6),
              _ShimmerBox(color: t.shimmerBase, width: 140, height: 12),
              const SizedBox(height: 14),
              _ShimmerBox(
                color: t.shimmerBase,
                width: 160,
                height: 36,
                radius: 10,
              ),
            ],
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ShimmerBox(color: t.shimmerBase, width: 210, height: 16),
              const SizedBox(height: 16),
              if (constraints.maxWidth < 320) ...[
                Center(child: gauge),
                const SizedBox(height: 14),
                details,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    gauge,
                    const SizedBox(width: 16),
                    Expanded(child: details),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _dailyPlanCard(DashTheme t) {
    return _ShimmerCard(
      theme: t,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ShimmerBox(color: t.shimmerBase, width: 170, height: 16),
          const SizedBox(height: 16),
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            Row(
              children: [
                _ShimmerBox(
                  color: t.shimmerBase,
                  width: 36,
                  height: 36,
                  radius: 10,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ShimmerBox(color: t.shimmerBase, height: 13),
                      const SizedBox(height: 6),
                      _ShimmerBox(color: t.shimmerBase, width: 110, height: 11),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _readinessCard(DashTheme t) {
    return _ShimmerCard(
      theme: t,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ShimmerBox(color: t.shimmerBase, width: 140, height: 16),
          const SizedBox(height: 16),
          _ShimmerBox(
            color: t.shimmerBase,
            width: 110,
            height: 38,
            radius: 10,
          ),
          const SizedBox(height: 14),
          _ShimmerBox(color: t.shimmerBase, height: 10, radius: 6),
          const SizedBox(height: 12),
          _ShimmerBox(color: t.shimmerBase, height: 12),
          const SizedBox(height: 6),
          _ShimmerBox(color: t.shimmerBase, width: 140, height: 12),
        ],
      ),
    );
  }

  Widget _recentAssessmentsCard(DashTheme t) {
    return _ShimmerCard(
      theme: t,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ShimmerBox(color: t.shimmerBase, width: 170, height: 16),
          const SizedBox(height: 16),
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _ShimmerBox(color: t.shimmerBase, height: 34, radius: 10),
          ],
        ],
      ),
    );
  }

  Widget _aiFixesCard(DashTheme t) {
    return _ShimmerCard(
      theme: t,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ShimmerBox(color: t.shimmerBase, width: 150, height: 16),
          const SizedBox(height: 16),
          _ShimmerBox(color: t.shimmerBase, height: 48, radius: 10),
          const SizedBox(height: 12),
          _ShimmerBox(color: t.shimmerBase, height: 48, radius: 10),
        ],
      ),
    );
  }

  Widget _mockExamCard(DashTheme t) {
    return _ShimmerCard(
      theme: t,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final info = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ShimmerBox(color: t.shimmerBase, width: 220, height: 15),
              const SizedBox(height: 8),
              _ShimmerBox(color: t.shimmerBase, height: 12),
            ],
          );
          final button = _ShimmerBox(
            color: t.shimmerBase,
            width: 150,
            height: 40,
            radius: 10,
          );

          if (constraints.maxWidth < 560) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                info,
                const SizedBox(height: 14),
                button,
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: info),
              const SizedBox(width: 16),
              button,
            ],
          );
        },
      ),
    );
  }

  Widget _skillCards(DashTheme t) {
    const gap = 16.0;
    final columns = width >= 1000 ? 4 : 2;
    final cardWidth = ((width - gap * (columns - 1)) / columns).clamp(
      120.0,
      double.infinity,
    );

    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (var i = 0; i < 4; i++)
          SizedBox(
            width: cardWidth,
            child: _ShimmerCard(
              theme: t,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ShimmerBox(
                    color: t.shimmerBase,
                    width: 38,
                    height: 38,
                    radius: 10,
                  ),
                  const SizedBox(height: 14),
                  _ShimmerBox(color: t.shimmerBase, width: 110, height: 14),
                  const SizedBox(height: 8),
                  _ShimmerBox(color: t.shimmerBase, width: 80, height: 12),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  final DashTheme theme;
  final Widget child;

  const _ShimmerCard({required this.theme, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.border),
      ),
      child: Shimmer.fromColors(
        baseColor: theme.shimmerBase,
        highlightColor: theme.shimmerHighlight,
        child: child,
      ),
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  final Color color;
  final double? width;
  final double height;
  final double radius;

  const _ShimmerBox({
    required this.color,
    this.width,
    required this.height,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
