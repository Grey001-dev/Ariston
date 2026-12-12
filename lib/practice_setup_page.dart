import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ariston/exam_page.dart';

class PracticeSetupPage extends StatefulWidget {
  final VoidCallback onBack;

  const PracticeSetupPage({super.key, required this.onBack});

  @override
  State<PracticeSetupPage> createState() => PracticeSetupPageState();
}

class PracticeSetupPageState extends State<PracticeSetupPage> {
  final questionsController = TextEditingController();

  final allSubjects = [
    'Use of English',
    'Mathematics',
    'Physics',
    'Chemistry',
    'Biology',
  ];
  final subjects = ['Use of English', 'Mathematics', 'Chemistry', 'Physics'];
  final questionPresets = [10, 20, 40, 60, 100];

  String? selectedSubject;
  bool soloMode = true;
  bool minutesEdited = false;
  int selectedFormat = 0;
  int minutes = 45;
  int yearFrom = 2015;
  int yearTo = 2024;

  double get scale => (MediaQuery.of(context).size.width / 390).clamp(0.85, 1.25);

  @override
  void dispose() {
    questionsController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void addSubject() {
    if (selectedSubject == null) {
      showMessage('Choose a subject first');
      return;
    }
    if (subjects.length >= 4) {
      showMessage('You can pick up to 4 subjects');
      return;
    }
    setState(() {
      subjects.add(selectedSubject!);
      selectedSubject = null;
    });
  }

  void setQuestions(int count) {
    final capped = count.clamp(1, 180);
    if (questionsController.text != capped.toString()) {
      questionsController.text = capped.toString();
      questionsController.selection = TextSelection.collapsed(offset: questionsController.text.length);
    }
    setState(() {
      selectedFormat = 2;
      if (!minutesEdited) minutes = ((capped * 45 / 60 / 5).ceil() * 5).clamp(5, 180);
    });
  }

  void changeMinutes(int change) {
    setState(() {
      minutes = (minutes + change).clamp(5, 180);
      minutesEdited = true;
      selectedFormat = 2;
    });
  }

  String backendName(String subject) {
  return subject == 'Use of English' ? 'ENGLISH' : subject.toUpperCase();
}

  void startPractice() {
  if (subjects.isEmpty) {
    showMessage('Add at least one subject');
    return;
  }
  final years = {'from': yearFrom, 'to': yearTo};

  if (selectedFormat == 0) {
    if (subjects.length != 4 || !subjects.contains('Use of English')) {
      showMessage('Standard CBT needs Use of English plus 3 other subjects');
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ExamPage(mode: 'cbt', subjects: List<String>.from(subjects), years: years),
      ),
    );
  } else if (selectedFormat == 1) {
    showMessage('To the Bitter End is coming soon');
  } else {
    final count = int.tryParse(questionsController.text) ?? 0;
    if (count < 1) {
      showMessage('Enter the number of questions');
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ExamPage(
          mode: 'custom',
          subjects: List<String>.from(subjects),
          years: years,
          count: count,
          timing: minutes,
        ),
      ),
    );
  }
}

  OutlineInputBorder outline(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  Widget modeButton({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 44 * scale,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF003FB1) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18 * scale, color: selected ? Colors.white : const Color(0xFF5A6178)),
              SizedBox(width: 8 * scale),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14 * scale,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : const Color(0xFF5A6178),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget subjectChip(String name) {
    return Container(
      margin: EdgeInsets.only(bottom: 10 * scale),
      padding: EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 10 * scale),
      decoration: BoxDecoration(
        color: const Color(0xFF003FB1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle_outline, color: Colors.white, size: 18 * scale),
          SizedBox(width: 8 * scale),
          Expanded(
            child: Text(
              name,
              style: TextStyle(color: Colors.white, fontSize: 13 * scale, fontWeight: FontWeight.w600),
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => subjects.remove(name)),
            child: Icon(Icons.delete_outline, color: const Color(0xFFFF5252), size: 20 * scale),
          ),
        ],
      ),
    );
  }

  Widget formatCard({
    required int index,
    required IconData icon,
    required Color tileColor,
    required Color iconColor,
    required String title,
    String? note,
    String? description,
    Widget? child,
  }) {
    final selected = selectedFormat == index;

    return GestureDetector(
      onTap: () => setState(() => selectedFormat = index),
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.only(bottom: 14 * scale),
        padding: EdgeInsets.all(16 * scale),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? const Color(0xFF003FB1) : const Color(0xFFE9ECF4),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38 * scale,
                  height: 38 * scale,
                  decoration: BoxDecoration(color: tileColor, borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, color: iconColor, size: 22 * scale),
                ),
                const Spacer(),
                if (note != null)
                  Padding(
                    padding: EdgeInsets.only(right: 10 * scale, top: 2 * scale),
                    child: Text(note, style: TextStyle(fontSize: 11 * scale, color: const Color(0xFF5A6178))),
                  ),
                Icon(
                  selected ? Icons.check_circle : Icons.circle_outlined,
                  color: selected ? const Color(0xFF003FB1) : const Color(0xFFC4C8D4),
                  size: 24 * scale,
                ),
              ],
            ),
            SizedBox(height: 12 * scale),
            Text(title, style: TextStyle(fontSize: 17 * scale, fontWeight: FontWeight.w800)),
            if (description != null) ...[
              SizedBox(height: 6 * scale),
              Text(
                description,
                style: TextStyle(fontSize: 12.5 * scale, height: 1.4, color: const Color(0xFF5A6178)),
              ),
            ],
            if (child != null) ...[
              SizedBox(height: 14 * scale),
              child,
            ],
          ],
        ),
      ),
    );
  }

  Widget customOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: questionsController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onTap: () => setState(() => selectedFormat = 2),
          onChanged: (value) {
            final count = int.tryParse(value);
            if (count == null || count == 0) {
              setState(() {});
              return;
            }
            setQuestions(count);
          },
          style: TextStyle(fontSize: 13 * scale),
          decoration: InputDecoration(
            hintText: 'Enter the number of questions (1-180)',
            hintStyle: TextStyle(fontSize: 12 * scale, color: const Color(0xFF8A90A8)),
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 14 * scale),
            border: outline(const Color(0xFFC4C8D4)),
            enabledBorder: outline(const Color(0xFFC4C8D4)),
            focusedBorder: outline(const Color(0xFF003FB1), width: 1.5),
          ),
        ),
        SizedBox(height: 10 * scale),
        Wrap(
          spacing: 8 * scale,
          runSpacing: 8 * scale,
          children: [
            for (final count in questionPresets)
              GestureDetector(
                onTap: () => setQuestions(count),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 6 * scale),
                  decoration: BoxDecoration(
                    color: questionsController.text == '$count' ? const Color(0xFF003FB1) : const Color(0xFFE3E8FF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 12 * scale,
                      fontWeight: FontWeight.w700,
                      color: questionsController.text == '$count' ? Colors.white : const Color(0xFF003FB1),
                    ),
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: 16 * scale),
        Text('Timing', style: TextStyle(fontSize: 16 * scale, fontWeight: FontWeight.w800)),
        SizedBox(height: 8 * scale),
        Container(
          height: 46 * scale,
          padding: EdgeInsets.symmetric(horizontal: 12 * scale),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.black, width: 1.5),
          ),
          child: Row(
            children: [
              Icon(Icons.schedule, size: 20 * scale),
              Expanded(
                child: Text(
                  '$minutes Mins',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18 * scale, fontWeight: FontWeight.w800),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => changeMinutes(5),
                    child: Icon(Icons.keyboard_arrow_up, size: 20 * scale),
                  ),
                  GestureDetector(
                    onTap: () => changeMinutes(-5),
                    child: Icon(Icons.keyboard_arrow_down, size: 20 * scale),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: 16 * scale),
        Row(
          children: [
            Icon(Icons.event_note_outlined, size: 20 * scale),
            SizedBox(width: 8 * scale),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Past Question Years', style: TextStyle(fontSize: 13 * scale, fontWeight: FontWeight.w700)),
                  Text(
                    '$yearFrom - $yearTo (${yearTo - yearFrom + 1} Years)',
                    style: TextStyle(fontSize: 12 * scale, color: const Color(0xFF5A6178)),
                  ),
                ],
              ),
            ),
            // TODO: open the year range filter
            OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFC4C8D4)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: EdgeInsets.symmetric(horizontal: 12 * scale),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Filter', style: TextStyle(fontSize: 12 * scale, color: Colors.black)),
                  Icon(Icons.keyboard_arrow_down, size: 18 * scale, color: Colors.black),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final padding = (width * 0.06).clamp(16.0, 32.0);
    final questions = int.tryParse(questionsController.text) ?? 0;
    final secs = questions > 0 ? (minutes * 60 / questions).round() : 0;

    return Container(
      color: const Color(0xFFF6F7FB),
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: widget.onBack,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: Icon(Icons.arrow_back, size: 24 * scale),
                      ),
                      SizedBox(width: 12 * scale),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Practice Setup',
                              style: TextStyle(fontSize: 24 * scale, fontWeight: FontWeight.w800, color: const Color(0xFF003FB1)),
                            ),
                            Text(
                              'Configure your practice drill',
                              style: TextStyle(fontSize: 12 * scale, color: const Color(0xFF5A6178)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 18 * scale),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDEFF5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        modeButton(
                          label: 'Solo Mode',
                          icon: Icons.person_outline,
                          selected: soloMode,
                          onTap: () => setState(() => soloMode = true),
                        ),
                        modeButton(
                          label: 'Group Mode',
                          icon: Icons.groups_outlined,
                          selected: !soloMode,
                          onTap: () => setState(() => soloMode = false),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 22 * scale),
                  if (!soloMode)
                    Container(
                      padding: EdgeInsets.all(18 * scale),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE9ECF4)),
                      ),
                      child: Text(
                        'Group mode is coming soon. Switch back to Solo Mode to set up a practice drill.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13 * scale, color: const Color(0xFF5A6178)),
                      ),
                    )
                  else ...[
                    Row(
                      children: [
                        Icon(Icons.menu_book_outlined, color: const Color(0xFF003FB1), size: 22 * scale),
                        SizedBox(width: 8 * scale),
                        Text('Subjects of Interest', style: TextStyle(fontSize: 16 * scale, fontWeight: FontWeight.w800)),
                      ],
                    ),
                    SizedBox(height: 12 * scale),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 44 * scale,
                            padding: EdgeInsets.symmetric(horizontal: 12 * scale),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFC4C8D4)),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                isExpanded: true,
                                value: selectedSubject,
                                hint: Text(
                                  'Choose a subject',
                                  style: TextStyle(fontSize: 13 * scale, color: const Color(0xFF8A90A8)),
                                ),
                                icon: const Icon(Icons.keyboard_arrow_down),
                                items: allSubjects
                                    .where((subject) => !subjects.contains(subject))
                                    .map((subject) => DropdownMenuItem(
                                          value: subject,
                                          child: Text(subject, style: TextStyle(fontSize: 13 * scale)),
                                        ))
                                    .toList(),
                                onChanged: (value) => setState(() => selectedSubject = value),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12 * scale),
                        GestureDetector(
                          onTap: addSubject,
                          child: Container(
                            width: 38 * scale,
                            height: 38 * scale,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black, width: 1.5),
                            ),
                            child: Icon(Icons.add, size: 20 * scale),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14 * scale),
                    for (final name in subjects) subjectChip(name),
                    SizedBox(height: 12 * scale),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Choose Format', style: TextStyle(fontSize: 18 * scale, fontWeight: FontWeight.w800)),
                        // TODO: show the mode rules
                        GestureDetector(
                          onTap: () {},
                          child: Text(
                            'Mode Rules',
                            style: TextStyle(fontSize: 12 * scale, fontWeight: FontWeight.w700, color: const Color(0xFF003FB1)),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12 * scale),
                    formatCard(
                      index: 0,
                      icon: Icons.timer_outlined,
                      tileColor: const Color(0xFFE3E8FF),
                      iconColor: const Color(0xFF003FB1),
                      title: 'Standard CBT Test',
                      description: 'Standard CBT of 180 questions and 2 hrs, simulation of a standard UTME environment.',
                    ),
                    formatCard(
                      index: 1,
                      icon: Icons.local_fire_department_outlined,
                      tileColor: const Color(0xFFEDEFF5),
                      iconColor: const Color(0xFF5A3A1A),
                      title: 'To the Bitter End',
                      description: 'Survival gauntlet. One single mistake ends your session!',
                    ),
                    formatCard(
                      index: 2,
                      icon: Icons.assignment_outlined,
                      tileColor: const Color(0xFFE3E8FF),
                      iconColor: const Color(0xFF003FB1),
                      title: 'Custom Practice',
                      note: secs > 0 ? '~$secs secs / question' : null,
                      child: customOptions(),
                    ),

                    SizedBox(
                      height: 50 * scale,
                      child: ElevatedButton(
                        onPressed: startPractice,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF003FB1),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Text('Start Practice', style: TextStyle(fontSize: 16 * scale, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    SizedBox(height: 16 * scale),

                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(14 * scale),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF4D6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFF3DFA2)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40 * scale,
                            height: 40 * scale,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD966),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.groups_outlined, color: const Color(0xFF5C4300), size: 22 * scale),
                          ),
                          SizedBox(width: 12 * scale),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Want to study with friends?',
                                  style: TextStyle(fontSize: 14 * scale, fontWeight: FontWeight.w800),
                                ),
                                SizedBox(height: 2 * scale),
                                Text(
                                  'Host a peer room or join via a 6-digit code.',
                                  style: TextStyle(fontSize: 12 * scale, color: const Color(0xFF6B5A2E)),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 8 * scale),
                          ElevatedButton(
                            onPressed: () => setState(() => soloMode = false),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2B1D0E),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: EdgeInsets.symmetric(horizontal: 12 * scale),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: Text('Switch →', style: TextStyle(fontSize: 12 * scale, fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}