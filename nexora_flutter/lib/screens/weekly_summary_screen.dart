import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user_data.dart';

class WeeklySummaryScreen extends StatelessWidget {
  final UserData userData;

  const WeeklySummaryScreen({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final lastWeek = now.subtract(const Duration(days: 7));

    // Filter data
    final completedTodos = userData.todos.where((t) {
      if (t.completedAt == null) return false;
      final completedDate = DateTime.parse(t.completedAt!);
      return completedDate.isAfter(lastWeek);
    }).toList();

    final newNotes = userData.notes.where((n) {
      final createdDate = DateTime.parse(n.createdAt);
      return createdDate.isAfter(lastWeek);
    }).toList();

    final events = userData.calendarEvents.where((e) {
      final eventDate = DateTime.parse(e.date);
      return eventDate.isAfter(lastWeek) &&
          eventDate.isBefore(now.add(const Duration(days: 1)));
    }).toList();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Weekly Summary',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${DateFormat('MMM dd').format(lastWeek)} - ${DateFormat('MMM dd, yyyy').format(now)}",
              style: TextStyle(color: Colors.grey[400], fontSize: 16),
            ),
            const SizedBox(height: 32),

            // Stats Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.3,
              children: [
                _buildStatCard(
                  'Tasks',
                  '${completedTodos.length}',
                  Icons.check_circle_outline,
                  const Color(0xFFBF40BF),
                ),
                _buildStatCard(
                  'Events',
                  '${events.length}',
                  Icons.calendar_today,
                  const Color(0xFF00F5FF),
                ),
                _buildStatCard(
                  'Notes',
                  '${newNotes.length}',
                  Icons.note_add_outlined,
                  Colors.orange,
                ),
                _buildStatCard(
                  'Projects',
                  '${userData.projects.length}',
                  Icons.folder_open,
                  Colors.green,
                ),
              ],
            ),

            const SizedBox(height: 40),
            _buildSectionTitle('Completed Tasks'),
            const SizedBox(height: 12),
            if (completedTodos.isEmpty)
              _buildEmptyState('No tasks completed this week')
            else
              ...completedTodos.map(
                (t) => _buildDetailItem(t.text, t.completedAt!),
              ),

            const SizedBox(height: 32),
            _buildSectionTitle('Activities & Events'),
            const SizedBox(height: 12),
            if (events.isEmpty)
              _buildEmptyState('No events recorded this week')
            else
              ...events.map((e) => _buildDetailItem(e.title, e.date)),

            const SizedBox(height: 32),
            _buildSectionTitle('Recent Notes'),
            const SizedBox(height: 12),
            if (newNotes.isEmpty)
              _buildEmptyState('No notes created this week')
            else
              ...newNotes.map((n) => _buildDetailItem(n.title, n.createdAt)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 28),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                title,
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Text(
      message,
      style: TextStyle(
        color: Colors.grey[700],
        fontSize: 14,
        fontStyle: FontStyle.italic,
      ),
    );
  }

  Widget _buildDetailItem(String title, String dateStr) {
    final date = DateTime.parse(dateStr);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Color(0xFFBF40BF),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: Colors.white70, fontSize: 15),
            ),
          ),
          Text(
            DateFormat('E').format(date),
            style: TextStyle(color: Colors.grey[700], fontSize: 13),
          ),
        ],
      ),
    );
  }
}
