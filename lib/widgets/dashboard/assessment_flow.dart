import 'package:flutter/material.dart';
import 'package:learnflow/constants/dashboard_theme.dart';

// Everything the student tells us during the 3-step assessment
class AssessmentResult {
  final String exam;
  final double targetScore;
  final DateTime examDate;
  final bool isFirstTime;
  final String? previousScore;

  const AssessmentResult({
    required this.exam,
    required this.targetScore,
    required this.examDate,
    required this.isFirstTime,
    this.previousScore,
  });

  bool get isCelpip => exam.startsWith('CELPIP');

  // IELTS uses half-bands (7.5), CELPIP uses whole levels (9)
  String get targetLabel =>
      isCelpip ? targetScore.round().toString() : targetScore.toStringAsFixed(1);

  // Days left until the exam (never negative)
  int get daysUntilExam {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = examDate.difference(today).inDays;
    return days < 0 ? 0 : days;
  }
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String formatShortDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

// Opens the assessment as a dialog on big screens and a bottom sheet on phones.
// Returns the answers once the user finishes, or null if they close it.
Future<AssessmentResult?> showAssessmentFlow(BuildContext context) {
  final isWide = MediaQuery.sizeOf(context).width >= 700;
  if (isWide) {
    return showDialog<AssessmentResult>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: const AssessmentFlow(),
        ),
      ),
    );
  }
  return showModalBottomSheet<AssessmentResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const AssessmentFlow(),
  );
}

class AssessmentFlow extends StatefulWidget {
  const AssessmentFlow({super.key});

  @override
  State<AssessmentFlow> createState() => _AssessmentFlowState();
}

class _AssessmentFlowState extends State<AssessmentFlow> {
  static const _exams = [
    ('IELTS Academic', 'For university and professional registration'),
    ('IELTS General', 'For work and migration'),
    ('CELPIP General', 'Canadian English test for PR and citizenship'),
  ];

  int _step = 0; // 0, 1, 2 -> Step 1, 2, 3
  String? _exam;
  double _target = 7.0;
  DateTime? _date;
  bool? _isFirstTime;
  final _previousScoreController = TextEditingController();

  bool get _isCelpip => _exam?.startsWith('CELPIP') ?? false;

  @override
  void dispose() {
    _previousScoreController.dispose();
    super.dispose();
  }

  // Each step only lets the user continue once it is filled in
  bool get _canContinue {
    switch (_step) {
      case 0:
        return _exam != null;
      case 1:
        return _date != null;
      default:
        if (_isFirstTime == null) return false;
        if (_isFirstTime == false) {
          return _previousScoreController.text.trim().isNotEmpty;
        }
        return true;
    }
  }

  void _next() {
    if (_step < 2) {
      setState(() => _step++);
      return;
    }
    // Last step: hand the answers back to the dashboard
    Navigator.pop(
      context,
      AssessmentResult(
        exam: _exam!,
        targetScore: _target,
        examDate: _date!,
        isFirstTime: _isFirstTime!,
        previousScore: _isFirstTime! ? null : _previousScoreController.text.trim(),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now.add(const Duration(days: 30)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 730)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = DashTheme.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 700;
    final radius = isWide
        ? BorderRadius.circular(24)
        : const BorderRadius.vertical(top: Radius.circular(24));

    return Padding(
      // Keeps the sheet above the keyboard when typing the previous score
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Material(
        color: t.card,
        borderRadius: radius,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _header(t),
                const SizedBox(height: 20),
                _stepBody(t),
                const SizedBox(height: 24),
                _footer(t),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Title, close button and the 3-bar progress indicator
  Widget _header(DashTheme t) {
    const titles = ['Choose your exam', 'Set your goal', 'Your current level'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Step ${_step + 1} of 3',
                style: TextStyle(
                  color: t.tealBright,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => Navigator.pop(context),
              icon: Icon(Icons.close, color: t.textMuted),
            ),
          ],
        ),
        Row(
          children: List.generate(3, (i) {
            return Expanded(
              child: Container(
                height: 5,
                margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
                decoration: BoxDecoration(
                  color: i <= _step ? t.tealBright : t.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
        Text(
          titles[_step],
          style: TextStyle(color: t.text, fontSize: 22, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }

  Widget _stepBody(DashTheme t) {
    switch (_step) {
      case 0:
        return _examStep(t);
      case 1:
        return _goalStep(t);
      default:
        return _levelStep(t);
    }
  }

  // Step 1: which exam are you taking?
  Widget _examStep(DashTheme t) {
    return Column(
      children: [
        for (final exam in _exams)
          _OptionTile(
            title: exam.$1,
            subtitle: exam.$2,
            selected: _exam == exam.$1,
            onTap: () => setState(() {
              _exam = exam.$1;
              // Reset the score so it always fits the scale of the chosen exam
              _target = exam.$1.startsWith('CELPIP') ? 9 : 7;
            }),
          ),
      ],
    );
  }

  // Step 2: target score and exam date
  Widget _goalStep(DashTheme t) {
    final min = _isCelpip ? 1.0 : 5.0;
    final max = _isCelpip ? 12.0 : 9.0;
    final divisions = _isCelpip ? 11 : 8;
    final label = _isCelpip ? _target.round().toString() : _target.toStringAsFixed(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _isCelpip ? 'Target CELPIP level' : 'Target band score',
          style: TextStyle(color: t.textMuted, fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text(
              label,
              style: TextStyle(color: t.tealBright, fontSize: 34, fontWeight: FontWeight.w800),
            ),
            const SizedBox(width: 8),
            Text(
              _isCelpip ? '/ 12' : '/ 9.0',
              style: TextStyle(color: t.textMuted, fontSize: 14),
            ),
          ],
        ),
        Slider(
          value: _target,
          min: min,
          max: max,
          divisions: divisions,
          label: label,
          activeColor: t.tealBright,
          onChanged: (v) => setState(() => _target = v),
        ),
        const SizedBox(height: 12),
        Text(
          'Exam date',
          style: TextStyle(color: t.textMuted, fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _pickDate,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(color: _date == null ? t.border : t.tealBright),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_month_outlined, color: t.textMuted, size: 20),
                const SizedBox(width: 10),
                Text(
                  _date == null ? 'Pick your exam date' : formatShortDate(_date!),
                  style: TextStyle(color: _date == null ? t.textMuted : t.text),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Step 3: first-timer or already have a score?
  Widget _levelStep(DashTheme t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _OptionTile(
          title: 'First-time test taker',
          subtitle: "I haven't taken this exam before",
          selected: _isFirstTime == true,
          onTap: () => setState(() => _isFirstTime = true),
        ),
        _OptionTile(
          title: 'I have a previous score',
          subtitle: 'I have taken this exam and want to improve',
          selected: _isFirstTime == false,
          onTap: () => setState(() => _isFirstTime = false),
        ),
        if (_isFirstTime == false) ...[
          const SizedBox(height: 4),
          TextField(
            controller: _previousScoreController,
            onChanged: (_) => setState(() {}),
            style: TextStyle(color: t.text),
            decoration: InputDecoration(
              labelText: _isCelpip ? 'Previous CELPIP level' : 'Previous overall band',
              hintText: _isCelpip ? 'e.g. 7' : 'e.g. 6.5',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ],
    );
  }

  // Back and Continue / Finish buttons
  Widget _footer(DashTheme t) {
    final isLast = _step == 2;
    return Row(
      children: [
        if (_step > 0)
          TextButton(
            onPressed: () => setState(() => _step--),
            child: const Text('Back'),
          ),
        const Spacer(),
        FilledButton(
          onPressed: _canContinue ? _next : null,
          style: FilledButton.styleFrom(
            backgroundColor: t.tealBright,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text(isLast ? 'Finish & Unlock Dashboard' : 'Continue'),
        ),
      ],
    );
  }
}

// A tappable choice card used in step 1 and step 3
class _OptionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _OptionTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = DashTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? t.tealBright.withValues(alpha: 0.08) : Colors.transparent,
            border: Border.all(
              color: selected ? t.tealBright : t.border,
              width: selected ? 1.6 : 1,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                color: selected ? t.tealBright : t.textMuted,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: t.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle, style: TextStyle(color: t.textMuted, fontSize: 12.5)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
