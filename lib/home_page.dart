import 'package:ariston/bottom_nav_bar.dart';
import 'package:ariston/practice_page.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  final String username;

  const HomeScreen({super.key, this.username = 'Student'});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  int currentIndex = 0;

  Widget actionButton({
    required String label,
    required IconData icon,
    required Color color,
    required double scale,
  }) {
    return Expanded(
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {},
          child: SizedBox(
            height: 130 * scale,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 44 * scale),
                SizedBox(height: 10 * scale),
                Text(
                  label,
                  style: TextStyle(color: Colors.white, fontSize: 16 * scale, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget homeTab() {
    final width = MediaQuery.of(context).size.width;
    final scale = (width / 390).clamp(0.85, 1.25);
    final padding = (width * 0.06).clamp(16.0, 32.0);

    // TODO: load these from the backend
    const progress = 0.45;
    const course = 'Mathematics:\nTrigonometry';

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, ${widget.username}!',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 28 * scale, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  'Ready to dominate the leaderboard today?',
                  style: TextStyle(fontSize: 13 * scale, color: const Color(0xFF5A6178)),
                ),
                SizedBox(height: 20 * scale),
                Row(
                  children: [
                    actionButton(
                      label: 'Start Practice',
                      icon: Icons.play_circle_outline,
                      color: const Color(0xFF003FB1),
                      scale: scale,
                    ),
                    SizedBox(width: 14 * scale),
                    actionButton(
                      label: 'Find Duel',
                      icon: Icons.sports_martial_arts,
                      color: const Color(0xFF9B0000),
                      scale: scale,
                    ),
                  ],
                ),
                SizedBox(height: 22 * scale),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(14 * scale),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDE3FF),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFB4C0F5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Continue Practicing',
                        style: TextStyle(fontSize: 16 * scale, fontWeight: FontWeight.w700, color: const Color(0xFF5A6178)),
                      ),
                      Text(
                        'Kick off where you left!',
                        style: TextStyle(fontSize: 11 * scale, color: const Color(0xFF8A90A8)),
                      ),
                      SizedBox(height: 10 * scale),
                      Text(
                        course,
                        style: TextStyle(fontSize: 28 * scale, fontWeight: FontWeight.w800, height: 1.1),
                      ),
                      SizedBox(height: 8 * scale),
                      Text(
                        'You are making steady progress. Keep going to earn more rewards!',
                        style: TextStyle(fontSize: 12 * scale),
                      ),
                      SizedBox(height: 14 * scale),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Mastery', style: TextStyle(fontSize: 12 * scale, color: const Color(0xFF003FB1))),
                          Text('${(progress * 100).round()}%', style: TextStyle(fontSize: 12 * scale, color: const Color(0xFF003FB1))),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: const LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          color: Color(0xFF003FB1),
                          backgroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 18 * scale),
                // TODO: replace with real upcoming events
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(14 * scale),
                  decoration: BoxDecoration(
                    color: const Color(0xFF14102B),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.event_outlined, color: Colors.white, size: 22 * scale),
                          const SizedBox(width: 8),
                          Text(
                            'Upcoming Events',
                            style: TextStyle(color: Colors.white, fontSize: 17 * scale, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      SizedBox(height: 26 * scale),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF003FB1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'Arena Event',
                                    style: TextStyle(color: Colors.white, fontSize: 10 * scale, fontWeight: FontWeight.w600),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Physics Blitz',
                                  style: TextStyle(color: Colors.white, fontSize: 22 * scale, fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 8 * scale),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.white38),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              children: [
                                Text('Starts in', style: TextStyle(color: Colors.white, fontSize: 12 * scale)),
                                Text(
                                  '24:15:39',
                                  style: TextStyle(color: Colors.white, fontSize: 18 * scale, fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 18 * scale),
                Row(
                  children: [
                    Icon(Icons.notifications_active_outlined, color: const Color(0xFF003FB1), size: 26 * scale),
                    const SizedBox(width: 8),
                    Text(
                      'Notifications',
                      style: TextStyle(fontSize: 20 * scale, fontWeight: FontWeight.w800, color: const Color(0xFF003FB1)),
                    ),
                  ],
                ),
                SizedBox(height: 10 * scale),
                // TODO: replace with real notifications
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(14 * scale),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDE3FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.chat_bubble_rounded, color: const Color(0xFF003FB1), size: 22 * scale),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Daniel sent you a message',
                          style: TextStyle(fontSize: 14 * scale, color: const Color(0xFF003FB1)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final scale = (width / 390).clamp(0.85, 1.25);
    final padding = (width * 0.06).clamp(16.0, 32.0);
    final initial = widget.username.isNotEmpty ? widget.username[0].toUpperCase() : 'U';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            if (currentIndex != 1)
            Container(
              padding: EdgeInsets.symmetric(horizontal: padding, vertical: 12),
              decoration: const BoxDecoration(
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
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE4E7F0),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.local_fire_department, color: Colors.red, size: 16 * scale),
                        Text('12', style: TextStyle(fontSize: 12 * scale, fontWeight: FontWeight.w700)),
                        const SizedBox(width: 8),
                        Icon(Icons.bolt, color: Colors.amber[800], size: 16 * scale),
                        Text('500', style: TextStyle(fontSize: 12 * scale, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  CircleAvatar(
                    radius: 14 * scale,
                    backgroundColor: const Color(0xFF003FB1),
                    child: Text(initial, style: TextStyle(color: Colors.white, fontSize: 13 * scale, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: currentIndex == 0
                  ? homeTab()
                  : currentIndex == 1 ? const PracticePage() : const Center(child: Text('Coming soon')),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: currentIndex,
        onTap: (index) => setState(() => currentIndex = index),
      ),
    );
  }
}