import 'package:ariston/practice_setup_page.dart';
import 'package:flutter/material.dart';

class PracticePage extends StatefulWidget {
  const PracticePage({super.key});

  @override
  State<PracticePage> createState() => PracticePageState();
}

class PracticePageState extends State<PracticePage> {
  bool showSetup = false;

  Widget pathCard({
    required IconData icon,
    required Color tileColor,
    required Color iconColor,
    required String title,
    required String description,
    required String buttonText,
    required double scale,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18 * scale),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE9ECF4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44 * scale,
            height: 44 * scale,
            decoration: BoxDecoration(color: tileColor, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: iconColor, size: 24 * scale),
          ),
          SizedBox(height: 14 * scale),
          Text(title, style: TextStyle(fontSize: 20 * scale, fontWeight: FontWeight.w800)),
          SizedBox(height: 6 * scale),
          Text(
            description,
            style: TextStyle(fontSize: 13 * scale, height: 1.4, color: const Color(0xFF5A6178)),
          ),
          SizedBox(height: 18 * scale),
          SizedBox(
            width: double.infinity,
            height: 46 * scale,
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF003FB1),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(buttonText, style: TextStyle(fontSize: 14 * scale, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final scale = (width / 390).clamp(0.85, 1.25);
    final padding = (width * 0.06).clamp(16.0, 32.0);

    return Column(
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
          child: showSetup
              ? PracticeSetupPage(onBack: () => setState(() => showSetup = false))
              : Container(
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
                              SizedBox(height: 8 * scale),
                              Text(
                                'Choose Your Path',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 26 * scale, fontWeight: FontWeight.w800, color: const Color(0xFF003FB1)),
                              ),
                              SizedBox(height: 6 * scale),
                              Text(
                                'How would you like to prepare today?',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 13 * scale, color: const Color(0xFF5A6178)),
                              ),
                              SizedBox(height: 22 * scale),
                              // TODO: open the study materials screen
                              pathCard(
                                icon: Icons.menu_book_outlined,
                                tileColor: const Color(0xFFE3E8FF),
                                iconColor: const Color(0xFF003FB1),
                                title: 'Study Materials',
                                description: 'Read through curated notes, textbooks, and summaries to build your foundation.',
                                buttonText: 'Start Reading',
                                scale: scale,
                                onPressed: () {},
                              ),
                              SizedBox(height: 16 * scale),
                              pathCard(
                                icon: Icons.edit_note,
                                tileColor: const Color(0xFFFFF1CC),
                                iconColor: const Color(0xFFB7791F),
                                title: 'Practice Questions',
                                description: 'Test your knowledge with real exam questions and timed mock tests.',
                                buttonText: 'Start Practicing',
                                scale: scale,
                                onPressed: () => setState(() => showSetup = true),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}