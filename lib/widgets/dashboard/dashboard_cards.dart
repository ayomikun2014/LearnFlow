import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:learnflow/constants/dashboard_theme.dart';

// Base white/dark card with a title, used by almost every dashboard section
class DashCard extends StatelessWidget {
  final String? title;
  final Widget child;
  final EdgeInsetsGeometry padding;

  const DashCard({
    super.key,
    this.title,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    final t = DashTheme.of(context);
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: TextStyle(color: t.text, fontSize: 14.5, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
          ],
          child,
        ],
      ),
    );
  }
}

// Small rounded badge (Target Exam, Target Band, Exam Date, Streak)
class StatusPill extends StatelessWidget {
  final String text;
  // warning = amber "not set yet" look, otherwise a calm neutral look
  final bool warning;
  const StatusPill({super.key, required this.text, this.warning = false});

  @override
  Widget build(BuildContext context) {
    final t = DashTheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: warning ? t.bannerFill : t.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: warning ? t.bannerBorder : t.border),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: warning ? t.bannerText : t.text,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// Square icon holder used for lock icons and task icons
class _IconBox extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final Color? fill;
  final double size;
  const _IconBox(this.icon, {this.color, this.fill, this.size = 38});

  @override
  Widget build(BuildContext context) {
    final t = DashTheme.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fill ?? t.subtleFill,
        borderRadius: BorderRadius.circular(10),
        border: fill == null ? Border.all(color: t.border) : null,
      ),
      child: Icon(icon, size: size * 0.5, color: color ?? t.textMuted),
    );
  }
}

ButtonStyle _outlineButton(DashTheme t) => OutlinedButton.styleFrom(
      foregroundColor: t.text,
      side: BorderSide(color: t.border),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
    );

ButtonStyle _solidButton(DashTheme t) => FilledButton.styleFrom(
      backgroundColor: t.teal,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
    );

// ---------------------------------------------------------------------------
// Score trajectory (radial gauge + skill breakdown)
// ---------------------------------------------------------------------------
class ScoreTrajectoryCard extends StatelessWidget {
  final bool locked;
  final String targetLabel;
  final VoidCallback onStart;

  const ScoreTrajectoryCard({
    super.key,
    required this.locked,
    required this.targetLabel,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    final t = DashTheme.of(context);
    return DashCard(
      title: 'Your Score Trajectory & AI Prediction',
      child: LayoutBuilder(
        builder: (context, c) {
          final gauge = _gauge(t);
          final info = locked ? _lockedInfo(t) : _predictionInfo(t);
          // On very narrow cards, stack the gauge above the text
          final stacked = c.maxWidth < 340;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (stacked) ...[
                Center(child: gauge),
                const SizedBox(height: 12),
                info,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    gauge,
                    const SizedBox(width: 18),
                    Expanded(child: info),
                  ],
                ),
              if (!locked) ...[
                const SizedBox(height: 20),
                _skillBar(t, 'Listening', 7.5, t.emerald),
                _skillBar(t, 'Reading', 7.5, t.emerald),
                _skillBar(t, 'Writing', 6.5, t.coral, note: 'Needs Work'),
                _skillBar(t, 'Speaking', 7.0, t.amber),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _gauge(DashTheme t) {
    return SizedBox(
      width: 160,
      height: 96,
      child: CustomPaint(
        painter: _GaugePainter(
          fraction: locked ? 0 : 7.2 / 9,
          trackColor: t.isDark ? const Color(0xFF1E293B) : const Color(0xFFEDE8DF),
          progressColor: t.tealBright,
        ),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: locked
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Icon(Icons.lock_outline, size: 30, color: t.textMuted),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '7.2',
                      style: TextStyle(color: t.text, fontSize: 30, fontWeight: FontWeight.w800),
                    ),
                    Text('/ 9.0', style: TextStyle(color: t.textMuted, fontSize: 11)),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _lockedInfo(DashTheme t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.lock_outline, size: 16, color: t.text),
            const SizedBox(width: 6),
            Text('Predicted Band:', style: _boldStyle(t)),
          ],
        ),
        Text('Pending Assessment', style: _boldStyle(t)),
        const SizedBox(height: 8),
        Text(
          'Set your target exam and score to start tracking your predicted band.',
          style: TextStyle(color: t.textMuted, fontSize: 12.5, height: 1.4),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onStart,
          icon: const Icon(Icons.lock_outline, size: 14),
          label: const Text('Start Initial Assessment'),
          style: _outlineButton(t),
        ),
      ],
    );
  }

  Widget _predictionInfo(DashTheme t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('7.2 Predicted Band', style: _boldStyle(t)),
        const SizedBox(height: 6),
        Text(
          'Target: $targetLabel',
          style: TextStyle(color: t.textMuted, fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          "You're closing in on your goal. Writing is holding your score back.",
          style: TextStyle(color: t.textMuted, fontSize: 12.5, height: 1.4),
        ),
      ],
    );
  }

  TextStyle _boldStyle(DashTheme t) =>
      TextStyle(color: t.text, fontSize: 15, fontWeight: FontWeight.w800);

  // One row: label, progress bar, score (and an optional "Needs Work" tag)
  Widget _skillBar(DashTheme t, String label, double score, Color color, {String? note}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(label, style: TextStyle(color: t.text, fontSize: 12.5)),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: score / 9,
                minHeight: 7,
                color: color,
                backgroundColor: t.isDark ? const Color(0xFF1E293B) : const Color(0xFFEDE8DF),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            score.toStringAsFixed(1),
            style: TextStyle(color: t.text, fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
          if (note != null) ...[
            const SizedBox(width: 8),
            Text(
              note,
              style: TextStyle(color: color, fontSize: 10.5, fontWeight: FontWeight.w700),
            ),
          ],
        ],
      ),
    );
  }
}

// Draws the half-circle gauge: a grey track with a colored arc on top
class _GaugePainter extends CustomPainter {
  final double fraction;
  final Color trackColor;
  final Color progressColor;

  _GaugePainter({
    required this.fraction,
    required this.trackColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 16.0;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke, size.width - stroke);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = trackColor;
    canvas.drawArc(rect, math.pi, math.pi, false, track);

    if (fraction > 0) {
      final progress = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = progressColor;
      canvas.drawArc(rect, math.pi, math.pi * fraction, false, progress);
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) =>
      old.fraction != fraction ||
      old.trackColor != trackColor ||
      old.progressColor != progressColor;
}

// ---------------------------------------------------------------------------
// Today's AI study plan
// ---------------------------------------------------------------------------
class DailyPlanCard extends StatelessWidget {
  final bool locked;
  final VoidCallback onLockedTap;
  final void Function(String task) onTaskAction;

  const DailyPlanCard({
    super.key,
    required this.locked,
    required this.onLockedTap,
    required this.onTaskAction,
  });

  @override
  Widget build(BuildContext context) {
    final t = DashTheme.of(context);
    return DashCard(
      title: "Today's Personalized AI Study Plan",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: locked ? _lockedTasks(t) : _unlockedTasks(t),
      ),
    );
  }

  List<Widget> _lockedTasks(DashTheme t) {
    const tasks = [
      'Speaking Challenge — Locked',
      'Writing Task 2 — Locked',
      'Grammar Practice — Locked',
    ];
    return [
      for (final task in tasks)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          // Tapping a locked task opens the assessment
          child: InkWell(
            onTap: onLockedTap,
            borderRadius: BorderRadius.circular(10),
            child: Row(
              children: [
                const _IconBox(Icons.lock_outline),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task,
                        style: TextStyle(color: t.text, fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Setup exam track',
                        style: TextStyle(color: t.textMuted, fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      const SizedBox(height: 4),
      Text(
        'Daily tasks will generate automatically after completing your assessment.',
        style: TextStyle(color: t.textMuted, fontSize: 12),
      ),
    ];
  }

  List<Widget> _unlockedTasks(DashTheme t) {
    final tasks = [
      (Icons.mic_none_outlined, t.coral, 'Speaking Challenge', 'Part 2 cue card • 10 min', 'Start'),
      (Icons.edit_note_outlined, t.amber, 'Writing Task 2', 'Opinion essay • 40 min', 'Submit Essay'),
      (Icons.spellcheck_outlined, t.tealBright, 'Grammar Practice', 'Conditionals • 15 min', 'Start'),
    ];
    return [
      for (final task in tasks)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              _IconBox(task.$1, color: task.$2, fill: task.$2.withValues(alpha: 0.14)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.$3,
                      style: TextStyle(color: t.text, fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    Text(task.$4, style: TextStyle(color: t.textMuted, fontSize: 11.5)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => onTaskAction(task.$3),
                style: _outlineButton(t).copyWith(
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
                child: Text(task.$5),
              ),
            ],
          ),
        ),
    ];
  }
}

// ---------------------------------------------------------------------------
// Exam readiness profile (2 x 2 stat tiles)
// ---------------------------------------------------------------------------
class ReadinessCard extends StatelessWidget {
  final bool locked;
  final int daysRemaining;
  final String targetLabel;
  final String examName;

  const ReadinessCard({
    super.key,
    required this.locked,
    required this.daysRemaining,
    required this.targetLabel,
    required this.examName,
  });

  @override
  Widget build(BuildContext context) {
    final t = DashTheme.of(context);
    final examType = examName.replaceFirst('IELTS ', '').replaceFirst('CELPIP ', '');

    final tiles = locked
        ? [
            ('— Days', 'remaining'),
            ('0 / 8', 'Mock Exams'),
            ('0 hrs', 'studied'),
            ('Target:\nUnset', ''),
          ]
        : [
            ('$daysRemaining Days', 'remaining'),
            ('3 / 8', 'Mock Exams'),
            ('14.5 hrs', 'studied this week'),
            ('Target Goal:\n$targetLabel', '($examType)'),
          ];

    return DashCard(
      title: 'Exam Readiness Profile',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _tile(t, tiles[0])),
              const SizedBox(width: 12),
              Expanded(child: _tile(t, tiles[1])),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _tile(t, tiles[2])),
              const SizedBox(width: 12),
              Expanded(child: _tile(t, tiles[3])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tile(DashTheme t, (String, String) data) {
    return Container(
      height: 84,
      padding: const EdgeInsets.all(12),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: t.subtleFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: t.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.$1,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: t.text,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          if (data.$2.isNotEmpty)
            Text(
              data.$2,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: t.textMuted, fontSize: 11),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Recent assessments table
// ---------------------------------------------------------------------------
class RecentAssessmentsCard extends StatelessWidget {
  final bool locked;
  final void Function(String name) onViewReport;

  const RecentAssessmentsCard({super.key, required this.locked, required this.onViewReport});

  static const _rows = [
    ('Writing Task 2 — Technology Essay', 'Writing', '12 Dec 2026', '6.5'),
    ('Speaking Mock Interview', 'Speaking', '10 Dec 2026', '7.0'),
    ('Full Mock Exam #1', 'Full Mock', '05 Dec 2026', '7.0'),
    ('Reading — Matching Headings', 'Reading', '02 Dec 2026', '7.5'),
  ];

  @override
  Widget build(BuildContext context) {
    final t = DashTheme.of(context);
    return DashCard(
      title: 'Recent AI Assessments & Reports',
      child: locked ? _empty(t) : _table(t),
    );
  }

  // Empty state shown before the assessment is done
  Widget _empty(DashTheme t) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(Icons.folder_open_outlined, size: 54, color: t.textMuted.withValues(alpha: 0.6)),
                Positioned(
                  right: -4,
                  bottom: -2,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(color: t.card, shape: BoxShape.circle),
                    child: Icon(Icons.lock_outline, size: 18, color: t.textMuted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'No practice tests submitted yet.',
              style: TextStyle(color: t.text, fontSize: 14, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Your graded writing essays, speaking responses, and mock tests will appear here after your assessment.',
              textAlign: TextAlign.center,
              style: TextStyle(color: t.textMuted, fontSize: 12.5, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _table(DashTheme t) {
    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 560;
        if (!wide) return _compactList(t);

        final headerStyle = TextStyle(
          color: t.textMuted,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        );
        return Column(
          children: [
            Row(
              children: [
                Expanded(flex: 5, child: Text('Name', style: headerStyle)),
                Expanded(flex: 2, child: Text('Module', style: headerStyle)),
                Expanded(flex: 3, child: Text('Submission Date', style: headerStyle)),
                Expanded(flex: 2, child: Text('Est. Band', style: headerStyle)),
                Expanded(
                  flex: 2,
                  child: Text('Action', textAlign: TextAlign.right, style: headerStyle),
                ),
              ],
            ),
            Divider(color: t.border, height: 20),
            for (final r in _rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Text(
                        r.$1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: t.text, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(r.$2, style: TextStyle(color: t.textMuted, fontSize: 12.5)),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(r.$3, style: TextStyle(color: t.textMuted, fontSize: 12.5)),
                    ),
                    Expanded(flex: 2, child: Align(alignment: Alignment.centerLeft, child: _band(t, r.$4))),
                    Expanded(
                      flex: 2,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => onViewReport(r.$1),
                          child: Text('View', style: TextStyle(color: t.tealBright, fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  // Phone-friendly version: each assessment becomes a small stacked item
  Widget _compactList(DashTheme t) {
    return Column(
      children: [
        for (final r in _rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.$1,
                        style: TextStyle(color: t.text, fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text('${r.$2} • ${r.$3}', style: TextStyle(color: t.textMuted, fontSize: 12)),
                    ],
                  ),
                ),
                _band(t, r.$4),
                const SizedBox(width: 6),
                TextButton(
                  onPressed: () => onViewReport(r.$1),
                  child: Text('View', style: TextStyle(color: t.tealBright, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _band(DashTheme t, String band) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: t.tealBright.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        band,
        style: TextStyle(color: t.tealBright, fontSize: 12.5, fontWeight: FontWeight.w800),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Top AI recommended fixes
// ---------------------------------------------------------------------------
class AiFixesCard extends StatelessWidget {
  final bool locked;
  const AiFixesCard({super.key, required this.locked});

  @override
  Widget build(BuildContext context) {
    final t = DashTheme.of(context);
    return DashCard(
      title: 'Top AI Recommended Fixes',
      child: locked ? _locked(t) : _tips(t),
    );
  }

  Widget _locked(DashTheme t) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.lock_outline, size: 30, color: t.textMuted),
            const SizedBox(height: 12),
            Text(
              'AI Insights Pending',
              style: TextStyle(color: t.text, fontSize: 14, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'AI will analyze your first practice response to show strengths and weak areas.',
              textAlign: TextAlign.center,
              style: TextStyle(color: t.textMuted, fontSize: 12.5, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tips(DashTheme t) {
    final tips = [
      (Icons.warning_amber_rounded, t.coral, 'Lexical Resource',
          'Repeating common words. Try more precise academic vocabulary in Writing Task 2.'),
      (Icons.graphic_eq, t.amber, 'Fluency',
          'Frequent pauses in Speaking Part 2. Practice linking phrases to keep flowing.'),
      (Icons.check_circle_outline, t.emerald, 'Strength',
          'Great range of grammar and strong coherence in your Reading answers.'),
    ];
    return Column(
      children: [
        for (final tip in tips)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(tip.$1, size: 20, color: tip.$2),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tip.$3,
                        style: TextStyle(color: t.text, fontSize: 13, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tip.$4,
                        style: TextStyle(color: t.textMuted, fontSize: 12.5, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Full-width mock exam banner
// ---------------------------------------------------------------------------
class MockExamBanner extends StatelessWidget {
  final bool locked;
  final VoidCallback onPressed;
  const MockExamBanner({super.key, required this.locked, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final t = DashTheme.of(context);

    final title = locked
        ? 'Full IELTS Mock Exam Simulation • Ready for Mock Exam #1 (3h 10m)'
        : 'Full IELTS Mock Exam Simulation • Ready for Mock Exam #2';
    final subtitle = locked
        ? 'Complete initial assessment to unlock mock exams'
        : 'Timed, exam-day conditions with AI scoring and a full report.';

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(color: t.text, fontSize: 14, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(subtitle, style: TextStyle(color: t.textMuted, fontSize: 12.5)),
      ],
    );

    final button = locked
        ? OutlinedButton.icon(
            onPressed: onPressed,
            icon: const Icon(Icons.lock_outline, size: 15),
            label: const Text('Complete Assessment to Unlock'),
            style: _outlineButton(t),
          )
        : FilledButton(
            onPressed: onPressed,
            style: _solidButton(t),
            child: const Text('Start Full Mock Exam →'),
          );

    final icon = locked
        ? const _IconBox(Icons.lock_outline, size: 42)
        : _IconBox(
            Icons.assignment_outlined,
            size: 42,
            color: t.tealBright,
            fill: t.tealBright.withValues(alpha: 0.14),
          );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.border),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          if (c.maxWidth < 640) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [icon, const SizedBox(width: 14), Expanded(child: text)],
                ),
                const SizedBox(height: 14),
                SizedBox(width: double.infinity, child: button),
              ],
            );
          }
          return Row(
            children: [
              icon,
              const SizedBox(width: 14),
              Expanded(child: text),
              const SizedBox(width: 14),
              button,
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Quick skills practice card (Listening / Reading / Writing / Speaking)
// ---------------------------------------------------------------------------
class SkillCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final int exerciseCount;
  final bool locked;
  final VoidCallback onTap;

  const SkillCard({
    super.key,
    required this.icon,
    required this.title,
    required this.exerciseCount,
    required this.locked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = DashTheme.of(context);
    return Material(
      color: t.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _IconBox(
                    icon,
                    color: locked ? null : t.tealBright,
                    fill: locked ? null : t.tealBright.withValues(alpha: 0.14),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: t.text, fontSize: 14, fontWeight: FontWeight.w800),
                    ),
                  ),
                  // Padlock overlay in the corner while locked
                  if (locked) Icon(Icons.lock_outline, size: 18, color: t.textMuted),
                ],
              ),
              const SizedBox(height: 12),
              if (locked)
                Row(
                  children: [
                    Icon(Icons.lock_outline, size: 13, color: t.bannerText),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        'Assessment Required to Practice',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: t.bannerText,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$exerciseCount exercises',
                        style: TextStyle(color: t.textMuted, fontSize: 12.5),
                      ),
                    ),
                    FilledButton(
                      onPressed: onTap,
                      style: _solidButton(t).copyWith(
                        padding: const WidgetStatePropertyAll(
                          EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                      ),
                      child: const Text('Practice'),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
