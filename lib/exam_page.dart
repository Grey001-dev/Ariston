import 'dart:async';
import 'package:ariston/services/question_service.dart';
import 'package:ariston/session.dart';
import 'package:flutter/material.dart';
import 'package:ariston/result_page.dart';

class ExamPage extends StatefulWidget {
  final String mode;
  final List<String> subjects;
  final Map<String, int> years;
  final int count;
  final int timing;

  const ExamPage({
    super.key,
    required this.mode,
    required this.subjects,
    required this.years,
    this.count = 0,
    this.timing = 0,
  });

  @override
  State<ExamPage> createState() => ExamPageState();
}

class ExamPageState extends State<ExamPage> {
  final questionService = QuestionService();
  final answers = <int, int>{};

  Timer? timer;
  DateTime? endTime;
  Duration remaining = Duration.zero;
  List<Map<String, dynamic>> questions = [];
  String sessionId = '';
  String? error;
  bool loading = true;
  bool submitting = false;
  int current = 0;

  double get scale => (MediaQuery.of(context).size.width / 390).clamp(0.85, 1.25);
  double get padding => (MediaQuery.of(context).size.width * 0.06).clamp(16.0, 32.0);

  @override
  void initState() {
    super.initState();
    loadQuestions();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  DateTime? parseEnd(dynamic value) {
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value > 100000000000 ? value : value * 1000);
    }
    if (value is String) return DateTime.tryParse(value)?.toLocal();
    return null;
  }

  Future<void> loadQuestions() async {
    final result = widget.mode == 'cbt'
        ? await questionService.cbtQuestions(
            subjects: widget.subjects,
            years: widget.years,
            token: Session.token,
          )
        : await questionService.customQuestions(
            subjects: widget.subjects,
            years: widget.years,
            count: widget.count,
            timing: widget.timing,
            token: Session.token,
          );
    if (!mounted) return;

    if (result['success'] != true) {
      setState(() {
        loading = false;
        error = result['message'] ?? 'Could not load questions';
      });
      return;
    }

    final list = result['questions'];
    if (list is! List || list.isEmpty) {
      setState(() {
        loading = false;
        error = 'No questions found for your selection. Try other subjects or years.';
      });
      return;
    }

    final minutes = widget.mode == 'cbt' ? 120 : widget.timing;
    questions = list.map<Map<String, dynamic>>((q) => Map<String, dynamic>.from(q as Map)).toList();
    sessionId = '${result['sessionId']}';
    endTime = parseEnd(result['endsAt']) ?? DateTime.now().add(Duration(minutes: minutes));
    setState(() => loading = false);
    startTimer();
  }

  void startTimer() {
    timer?.cancel();
    tick();
    timer = Timer.periodic(const Duration(seconds: 1), (t) => tick());
  }

  void tick() {
    final left = endTime!.difference(DateTime.now());
    if (left <= Duration.zero) {
      timer?.cancel();
      setState(() => remaining = Duration.zero);
      showMessage("Time's up. Submitting your answers.");
      submit();
      return;
    }
    setState(() => remaining = left);
  }

  String clock(Duration duration) {
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return duration.inHours > 0 ? '${duration.inHours}:$minutes:$seconds' : '$minutes:$seconds';
  }

  String questionText(Map<String, dynamic> question) {
    return '${question['question_text'] ?? ''}';
  }

  List<String> optionsOf(Map<String, dynamic> question) {
    final raw = question['options'];
    if (raw is! List) return [];
    return raw.map((option) => '$option'.replaceFirst(RegExp(r'^[A-Da-d][\.\)]\s*'), '')).toList();
  }

  List<String> mediaOf(Map<String, dynamic> question) {
    final raw = question['media_paths'];
    if (raw is! List) return [];
    return raw.map((path) => '$path').where((path) => path.isNotEmpty).toList();
  }

  String mediaUrl(String path) {
    if (path.startsWith('http')) return path;
    return '${questionService.baseUrl}${path.startsWith('/') ? '' : '/'}$path';
  }

  Map<String, dynamic> pickFor(int index) {
    final question = questions[index];
    return {
      'year': question['year'],
      'subject': question['subject'],
      'question_number': question['question_number'],
      'choice': String.fromCharCode(65 + answers[index]!),
    };
  }

  Future<bool> confirm(String title, String message, String action) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(action)),
        ],
      ),
    );
    return result == true;
  }

  Future<void> confirmLeave() async {
    final leave = await confirm('Leave this session?', 'Your progress will be lost.', 'Leave');
    if (!mounted) return;
    if (leave) Navigator.of(context).pop();
  }

  Future<void> confirmSubmit() async {
    final unanswered = questions.length - answers.length;
    final message = unanswered > 0
        ? 'You have $unanswered unanswered question${unanswered == 1 ? '' : 's'}.'
        : 'You have answered every question.';
    final go = await confirm('Submit session?', message, 'Submit');
    if (go) submit();
  }

  Future<void> submit() async {
    if (submitting) return;
    setState(() => submitting = true);
    timer?.cancel();

    final picks = [
      for (var i = 0; i < questions.length; i++)
        if (answers.containsKey(i)) pickFor(i),
    ];
    final result = await questionService.submitSession(
      mode: widget.mode,
      sessionId: sessionId,
      picks: picks,
      token: Session.token,
    );
    if (!mounted) return;
    setState(() => submitting = false);

    if (result['success'] != true) {
      final retry = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Could not submit'),
          content: Text('${result['message'] ?? 'Check your connection and try again.'}'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Close')),
            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Retry')),
          ],
        ),
      );
      if (!mounted) return;
      if (retry == true) {
        submit();
      } else if (endTime!.isAfter(DateTime.now())) {
        startTimer();
      }
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => ResultPage(result: result, questions: questions),
      ),
    );
  }

  Widget header() {
    final low = remaining.inSeconds <= 60;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: padding, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE4E7F0))),
      ),
      child: Row(
        children: [
          Icon(Icons.school, color: const Color(0xFF003FB1), size: 24 * scale),
          const SizedBox(width: 6),
          Text(
            'Ariston',
            style: TextStyle(fontSize: 20 * scale, fontWeight: FontWeight.w900, color: const Color(0xFF003FB1)),
          ),
          const Spacer(),
          if (!loading && error == null)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10 * scale, vertical: 6 * scale),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: low ? Colors.red : const Color(0xFFC4C8D4)),
              ),
              child: Row(
                children: [
                  Icon(Icons.timer_outlined, size: 16 * scale, color: low ? Colors.red : Colors.black),
                  SizedBox(width: 4 * scale),
                  Text(
                    clock(remaining),
                    style: TextStyle(
                      fontSize: 13 * scale,
                      fontWeight: FontWeight.w800,
                      color: low ? Colors.red : Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(width: 10 * scale),
          GestureDetector(
            onTap: confirmLeave,
            child: Container(
              width: 32 * scale,
              height: 32 * scale,
              decoration: const BoxDecoration(color: Color(0xFFE4E7F0), shape: BoxShape.circle),
              child: Icon(Icons.close, size: 18 * scale),
            ),
          ),
        ],
      ),
    );
  }

  Widget optionTile(int index, String text) {
    final selected = answers[current] == index;

    return GestureDetector(
      onTap: () => setState(() => answers[current] = index),
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.only(bottom: 12 * scale),
        padding: EdgeInsets.all(12 * scale),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEEF2FF) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? const Color(0xFF003FB1) : const Color(0xFFE4E7F0),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 28 * scale,
              height: 28 * scale,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF003FB1) : Colors.white,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: selected ? const Color(0xFF003FB1) : const Color(0xFFC4C8D4)),
              ),
              child: Text(
                String.fromCharCode(65 + index),
                style: TextStyle(
                  fontSize: 13 * scale,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : Colors.black,
                ),
              ),
            ),
            SizedBox(width: 12 * scale),
            Expanded(child: Text(text, style: TextStyle(fontSize: 14 * scale))),
          ],
        ),
      ),
    );
  }

  Widget examBody() {
    final question = questions[current];
    final options = optionsOf(question);
    final subject = '${question['subject'] ?? ''}';
    final year = '${question['year'] ?? ''}';
    final progress = (current + 1) / questions.length;
    final isLast = current == questions.length - 1;

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'QUESTION ${current + 1} OF ${questions.length}',
                      style: TextStyle(fontSize: 11 * scale, fontWeight: FontWeight.w700, color: const Color(0xFF5A6178)),
                    ),
                    Text(
                      '${(progress * 100).round()}% Complete',
                      style: TextStyle(fontSize: 11 * scale, fontWeight: FontWeight.w700, color: const Color(0xFF003FB1)),
                    ),
                  ],
                ),
                SizedBox(height: 8 * scale),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    color: const Color(0xFF003FB1),
                    backgroundColor: const Color(0xFFD9DEEC),
                  ),
                ),
                SizedBox(height: 18 * scale),
                Container(
                  padding: EdgeInsets.all(18 * scale),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE9ECF4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (subject.isNotEmpty) ...[
                        Text(
                          year.isEmpty ? subject.toUpperCase() : '${subject.toUpperCase()} · $year',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 10 * scale, fontWeight: FontWeight.w700, color: const Color(0xFF003FB1)),
                        ),
                        SizedBox(height: 8 * scale),
                      ],
                      Text(
                        questionText(question),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 19 * scale, fontWeight: FontWeight.w800, height: 1.3),
                      ),
                      for (final path in mediaOf(question)) ...[
                        SizedBox(height: 12 * scale),
                        Image.network(
                          mediaUrl(path),
                          headers: const {'ngrok-skip-browser-warning': 'true'},
                          errorBuilder: (context, error, stack) => const SizedBox.shrink(),
                        ),
                      ],
                      SizedBox(height: 16 * scale),
                      const Divider(color: Color(0xFFE4E7F0)),
                      SizedBox(height: 12 * scale),
                      for (var i = 0; i < options.length; i++) optionTile(i, options[i]),
                    ],
                  ),
                ),
                SizedBox(height: 18 * scale),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: 110 * scale,
                      height: 44 * scale,
                      child: ElevatedButton(
                        onPressed: current == 0 ? null : () => setState(() => current--),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD9DBE1),
                          foregroundColor: Colors.black,
                          disabledBackgroundColor: const Color(0xFFE9EAEE),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text('Back', style: TextStyle(fontSize: 14 * scale, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    SizedBox(
                      width: 110 * scale,
                      height: 44 * scale,
                      child: ElevatedButton(
                        onPressed: submitting ? null : isLast ? confirmSubmit : () => setState(() => current++),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF003FB1),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: submitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : Text(isLast ? 'Submit' : 'Next', style: TextStyle(fontSize: 14 * scale, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget errorView() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 40 * scale, color: const Color(0xFF5A6178)),
            SizedBox(height: 12 * scale),
            Text(
              error!,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14 * scale, color: const Color(0xFF5A6178)),
            ),
            SizedBox(height: 18 * scale),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  loading = true;
                  error = null;
                });
                loadQuestions();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF003FB1),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Try Again'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Back to setup'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) confirmLeave();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F7FB),
        body: SafeArea(
          child: Column(
            children: [
              header(),
              Expanded(
                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : error != null
                        ? errorView()
                        : examBody(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}