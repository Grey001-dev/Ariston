import 'package:flutter/material.dart';

class ResultPage extends StatelessWidget {
  final Map<String, dynamic> result;
  final List<Map<String, dynamic>> questions;

  const ResultPage({super.key, required this.result, required this.questions});

  String keyOf(dynamic year, dynamic subject, dynamic number) => '$year|$subject|$number';

  String optionText(Map<String, dynamic>? question, dynamic letter) {
    if (question == null || letter == null) return '';
    final options = question['options'];
    if (options is! List) return '';
    for (final option in options) {
      if ('$option'.toUpperCase().startsWith('$letter')) return '$option';
    }
    return '$letter';
  }

  Widget reviewCard(Map<String, dynamic> item, Map<String, dynamic>? question, double scale) {
    final choice = item['choice'];
    final correct = item['correct'] == true;
    final skipped = choice == null;
    final color = skipped
        ? const Color(0xFF8A90A8)
        : correct
            ? const Color(0xFF1B7F4B)
            : const Color(0xFFC62828);
    final icon = skipped
        ? Icons.remove_circle_outline
        : correct
            ? Icons.check_circle
            : Icons.cancel;
    final explanation = '${item['explanation'] ?? ''}';

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 12 * scale),
      padding: EdgeInsets.all(14 * scale),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE9ECF4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18 * scale),
              SizedBox(width: 6 * scale),
              Expanded(
                child: Text(
                  'Q${item['question_number']} · ${item['subject']} · ${item['year']}',
                  style: TextStyle(fontSize: 11 * scale, fontWeight: FontWeight.w700, color: const Color(0xFF5A6178)),
                ),
              ),
            ],
          ),
          if (question != null) ...[
            SizedBox(height: 8 * scale),
            Text(
              '${question['question_text'] ?? ''}',
              style: TextStyle(fontSize: 14 * scale, fontWeight: FontWeight.w700, height: 1.3),
            ),
          ],
          SizedBox(height: 10 * scale),
          Text(
            skipped ? 'Not answered' : 'Your answer: ${optionText(question, choice)}',
            style: TextStyle(fontSize: 13 * scale, fontWeight: FontWeight.w600, color: color),
          ),
          if (!correct) ...[
            SizedBox(height: 4 * scale),
            Text(
              'Correct answer: ${optionText(question, item['correct_option'])}',
              style: TextStyle(fontSize: 13 * scale, fontWeight: FontWeight.w600, color: const Color(0xFF1B7F4B)),
            ),
          ],
          if (explanation.isNotEmpty) ...[
            SizedBox(height: 10 * scale),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(10 * scale),
              decoration: BoxDecoration(
                color: const Color(0xFFF6F7FB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                explanation,
                style: TextStyle(fontSize: 12 * scale, height: 1.4, color: const Color(0xFF5A6178)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final scale = (width / 390).clamp(0.85, 1.25);
    final padding = (width * 0.06).clamp(16.0, 32.0);

    final score = (result['score'] as num?)?.toInt() ?? 0;
    final total = (result['total'] as num?)?.toInt() ?? questions.length;
    final percent = total > 0 ? (score / total * 100).round() : 0;
    final review = result['review'] is List ? (result['review'] as List) : [];
    final lookup = {
      for (final question in questions)
        keyOf(question['year'], question['subject'], question['question_number']): question,
    };

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: SafeArea(
        child: Column(
          children: [
            Container(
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
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: ListView.builder(
                    padding: EdgeInsets.all(padding),
                    itemCount: review.length + 2,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Container(
                          width: double.infinity,
                          margin: EdgeInsets.only(bottom: 18 * scale),
                          padding: EdgeInsets.all(20 * scale),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE9ECF4)),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'Your Score',
                                style: TextStyle(fontSize: 13 * scale, color: const Color(0xFF5A6178)),
                              ),
                              SizedBox(height: 6 * scale),
                              Text(
                                '$score / $total',
                                style: TextStyle(fontSize: 38 * scale, fontWeight: FontWeight.w800, color: const Color(0xFF003FB1)),
                              ),
                              SizedBox(height: 12 * scale),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: total > 0 ? score / total : 0,
                                  minHeight: 8,
                                  color: const Color(0xFF003FB1),
                                  backgroundColor: const Color(0xFFD9DEEC),
                                ),
                              ),
                              SizedBox(height: 8 * scale),
                              Text(
                                '$percent%',
                                style: TextStyle(fontSize: 13 * scale, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        );
                      }
                      if (index == 1) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: 12 * scale),
                          child: Text('Review', style: TextStyle(fontSize: 18 * scale, fontWeight: FontWeight.w800)),
                        );
                      }
                      final item = Map<String, dynamic>.from(review[index - 2] as Map);
                      final question = lookup[keyOf(item['year'], item['subject'], item['question_number'])];
                      return reviewCard(item, question, scale);
                    },
                  ),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(padding),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE4E7F0))),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48 * scale,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF003FB1),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text('Done', style: TextStyle(fontSize: 16 * scale, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}