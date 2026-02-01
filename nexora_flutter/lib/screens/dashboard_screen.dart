import 'package:flutter/material.dart';
import '../models/user_data.dart';
import 'cv_enhancer_screen.dart';
import 'weekly_summary_screen.dart';

class DashboardScreen extends StatelessWidget {
  final UserData userData;
  const DashboardScreen({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    final completedTodos = userData.todos.where((t) => t.completed).length;
    final totalTodos = userData.todos.length;
    final activeProjects = userData.projects
        .where((p) => p.status == 'in-progress' || p.status == 'active')
        .length;
    final coursesInProgress = userData.courses
        .where((c) => c.completed < c.target)
        .length;

    // ignore: unused_local_variable
    final upcomingEvents = userData.calendarEvents
        .where((e) {
          try {
            final eventDate = DateTime.parse(e.date);
            return eventDate.isAfter(DateTime.now()) ||
                eventDate.isAtSameMomentAs(DateTime.now());
          } catch (_) {
            return false;
          }
        })
        .take(3)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with developer-style code brackets
          Row(
            children: [
              const Text(
                '<',
                style: TextStyle(
                  fontSize: 32,
                  color: Color(0xFF9333EA),
                  fontWeight: FontWeight.bold,
                ),
              ),
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [
                    Color(0xFF9333EA),
                    Color(0xFFEC4899),
                    Color(0xFF3B82F6),
                  ],
                ).createShader(bounds),
                child: const Text(
                  'Welcome to Nexora',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const Text(
                ' />',
                style: TextStyle(
                  fontSize: 32,
                  color: Color(0xFF3B82F6),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2F),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFF9333EA).withValues(alpha: 0.3),
              ),
            ),
            child: const Text(
              '// Your intelligent productivity companion for seamless task management',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
                fontFamily: 'monospace',
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Quick Stats Grid
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Daily To-Dos',
                  value: '$totalTodos',
                  subtitle: '$completedTodos completed',
                  gradient: const [Color(0xFF581C87), Color(0xFF7E22CE)],
                  icon: Icons.check_box,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  title: 'Bookmarks',
                  value: '${userData.bookmarks.length}',
                  subtitle: 'Saved links',
                  gradient: const [Color(0xFF9D174D), Color(0xFFBE185D)],
                  icon: Icons.bookmark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Projects',
                  value: '$activeProjects',
                  subtitle: 'Active',
                  gradient: const [Color(0xFF1E3A8A), Color(0xFF1E40AF)],
                  icon: Icons.folder,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  title: 'Courses',
                  value: '$coursesInProgress',
                  subtitle: 'In progress',
                  gradient: const [Color(0xFF7C3AED), Color(0xFF8B5CF6)],
                  icon: Icons.school,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Calendar',
                  value: '${userData.calendarEvents.length}',
                  subtitle: 'Events',
                  gradient: const [Color(0xFFEC4899), Color(0xFFF472B6)],
                  icon: Icons.calendar_today,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            WeeklySummaryScreen(userData: userData),
                      ),
                    );
                  },
                  child: _StatCard(
                    title: 'Weekly Summary',
                    value: 'View',
                    subtitle: 'Insights & Stats',
                    gradient: const [Color(0xFFBF40BF), Color(0xFFD946EF)],
                    icon: Icons.analytics,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Progress Overview with developer-style container
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1F),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFF9333EA).withValues(alpha: 0.3),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF9333EA).withValues(alpha: 0.1),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF9333EA), Color(0xFFEC4899)],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.track_changes,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Progress Overview',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _ProgressBar(
                  label: 'Completed To-Dos',
                  value: totalTodos > 0 ? completedTodos / totalTodos : 0,
                  current: completedTodos,
                  total: totalTodos,
                  color: const Color(0xFF10B981),
                ),
                const SizedBox(height: 16),
                _ProgressBar(
                  label: 'Active Projects',
                  value: userData.projects.isNotEmpty
                      ? activeProjects / userData.projects.length
                      : 0,
                  current: activeProjects,
                  total: userData.projects.length,
                  color: const Color(0xFF9333EA),
                ),
                const SizedBox(height: 16),
                _ProgressBar(
                  label: 'Courses in Progress',
                  value: userData.courses.isNotEmpty
                      ? coursesInProgress / userData.courses.length
                      : 0,
                  current: coursesInProgress,
                  total: userData.courses.length,
                  color: const Color(0xFF3B82F6),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // CV Enhancer Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1F),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFF3B82F6).withValues(alpha: 0.3),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF3B82F6), Color(0xFF60A5FA)],
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.description,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'CV Enhancer',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${userData.badges.length} badges earned',
                              style: TextStyle(
                                color: Colors.grey.shade400,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                CVEnhancerScreen(userData: userData),
                          ),
                        );
                      },
                      icon: const Icon(Icons.upload_file),
                      label: const Text('Enhance CV'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Badges Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1F),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF2A2A2F)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.emoji_events, color: Color(0xFFFBBF24)),
                    const SizedBox(width: 8),
                    Text(
                      'Your Badges (${userData.badges.length})',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                userData.badges.isEmpty
                    ? const Text(
                        'Complete tasks to earn badges!',
                        style: TextStyle(color: Colors.grey),
                      )
                    : Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: userData.badges
                            .map(
                              (badge) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFEAB308),
                                      Color(0xFFF59E0B),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text('🏆 $badge'),
                              ),
                            )
                            .toList(),
                      ),
              ],
            ),
          ),

          const SizedBox(height: 80),

          // Footer with developer-style
          Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1F),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF9333EA).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        '© 2026 Nexora. All rights reserved.',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [
                            Color(0xFF9333EA),
                            Color(0xFFEC4899),
                            Color(0xFF3B82F6),
                          ],
                        ).createShader(bounds),
                        child: const Text(
                          'Made with ❤️ by Trushi Patel and Mahek Shah',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final List<Color> gradient;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.gradient,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient.map((c) => c.withValues(alpha: 0.5)).toList(),
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: gradient.first.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: gradient.first.withValues(alpha: 0.8),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(icon, color: gradient.first, size: 32),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final String label;
  final double value;
  final int current;
  final int total;
  final Color color;

  const _ProgressBar({
    required this.label,
    required this.value,
    required this.current,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            Text(
              '$current / $total',
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: const Color(0xFF2A2A2F),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
