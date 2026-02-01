import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/user_data.dart';

class SkillsScreen extends StatefulWidget {
  final UserData userData;
  final VoidCallback onUpdate;

  const SkillsScreen({super.key, required this.userData, required this.onUpdate});

  @override
  State<SkillsScreen> createState() => _SkillsScreenState();
}

class _SkillsScreenState extends State<SkillsScreen> {
  Future<List<String>> _getAISuggestions() async {
    try {
      final model = GenerativeModel(
        model: 'gemini-pro',
        apiKey: 'AIzaSyDtru3Uau98GQyJwOoAXROYzXSMuS_TbsM',
      );
      final prompt =
          'Based on these skills: ${widget.userData.skills.join(", ")}, suggest 5 complementary skills for career development. Return only skill names, one per line.';
      final response = await model.generateContent([Content.text(prompt)]);
      return response.text
              ?.split('\n')
              .where((s) => s.trim().isNotEmpty)
              .take(5)
              .toList() ??
          [];
    } catch (e) {
      return [
        'Project Management',
        'Agile Methodology',
        'Data Analysis',
        'Cloud Computing',
        'UI/UX Design',
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Skills',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.userData.skills
                .map(
                  (skill) => Chip(
                    label: Text(skill),
                    backgroundColor: const Color(0xFF2A2A2F),
                    deleteIcon: const Icon(Icons.close, size: 18),
                    onDeleted: () {
                      setState(() {
                        widget.userData.skills.remove(skill);
                        widget.onUpdate();
                      });
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () async {
              final controller = TextEditingController();
              await showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: const Color(0xFF1A1A1F),
                  title: const Text(
                    'Add Skill',
                    style: TextStyle(color: Colors.white),
                  ),
                  content: TextField(
                    controller: controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Skill name',
                      filled: true,
                      fillColor: Color(0xFF2A2A2F),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        if (controller.text.isNotEmpty) {
                          setState(() {
                            widget.userData.skills.add(controller.text.trim());
                            widget.onUpdate();
                          });
                          Navigator.pop(context);
                        }
                      },
                      child: const Text('Add'),
                    ),
                  ],
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Skill'),
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<String>>(
            future: _getAISuggestions(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'AI Suggestions:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...snapshot.data!.map(
                    (skill) => ListTile(
                      title: Text(skill),
                      trailing: IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () {
                          setState(() {
                            if (!widget.userData.skills.contains(skill)) {
                              widget.userData.skills.add(skill);
                              widget.onUpdate();
                            }
                          });
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
