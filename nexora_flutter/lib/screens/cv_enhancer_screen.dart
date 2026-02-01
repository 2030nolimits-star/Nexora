import 'package:flutter/material.dart';
import '../models/user_data.dart';

class CVEnhancerScreen extends StatefulWidget {
  final UserData userData;
  const CVEnhancerScreen({super.key, required this.userData});

  @override
  State<CVEnhancerScreen> createState() => _CVEnhancerScreenState();
}

class _CVEnhancerScreenState extends State<CVEnhancerScreen> {
  String? sampleCVContent;
  String? yourCVContent;
  Map<String, double>? comparisonScores;

  // Standard CV format template
  final List<String> requiredSections = [
    'Personal Information',
    'Professional Summary',
    'Work Experience',
    'Education',
    'Skills',
    'Certifications',
  ];

  Future<void> _uploadSampleCV() async {
    // In a real app, use file_picker to select file
    // For now, simulate with a sample CV
    setState(() {
      sampleCVContent = '''
PERSONAL INFORMATION
Name: John Doe
Email: john.doe@email.com
Phone: +1234567890

PROFESSIONAL SUMMARY
Experienced software developer with 5+ years in full-stack development.

WORK EXPERIENCE
Senior Developer at Tech Corp (2020-Present)
- Led team of 5 developers
- Implemented microservices architecture

EDUCATION
BS Computer Science, University XYZ (2015-2019)

SKILLS
JavaScript, Python, React, Node.js, AWS

CERTIFICATIONS
AWS Certified Solutions Architect
''';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sample CV uploaded')),
    );
  }

  Future<void> _uploadYourCV() async {
    // In a real app, use file_picker to select file
    // For now, simulate with user input
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1F),
        title: const Text(
          'Upload Your CV',
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: controller,
          maxLines: 10,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Paste your CV content here...',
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
              setState(() {
                yourCVContent = controller.text;
              });
              Navigator.pop(context);
              _compareCVs();
            },
            child: const Text('Upload'),
          ),
        ],
      ),
    );
  }

  void _compareCVs() {
    if (sampleCVContent == null || yourCVContent == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload both CVs first')),
      );
      return;
    }

    final scores = <String, double>{};
    final sampleLower = sampleCVContent!.toLowerCase();
    final yourLower = yourCVContent!.toLowerCase();

    // Compare each required section
    for (final section in requiredSections) {
      final sectionLower = section.toLowerCase();
      final hasInSample = sampleLower.contains(sectionLower);
      final hasInYours = yourLower.contains(sectionLower);

      if (hasInSample && hasInYours) {
        scores[section] = 100.0;
      } else if (hasInYours) {
        scores[section] = 80.0; // You have it but sample doesn't
      } else if (hasInSample) {
        scores[section] = 0.0; // Missing in your CV
      } else {
        scores[section] = 50.0; // Neither has it
      }
    }

    // Calculate overall score
    final overallScore = scores.values.reduce((a, b) => a + b) / scores.length;
    scores['Overall'] = overallScore;

    setState(() {
      comparisonScores = scores;
    });
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return const Color(0xFF10B981);
    if (score >= 50) return const Color(0xFFF59E0B);
    return const Color(0xFFEF4444);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF581C87), Color(0xFF9D174D), Color(0xFF1E3A8A)],
            ),
          ),
        ),
        title: const Text('CV Enhancer'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'CV Comparison Tool',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Upload a sample CV and your CV to get detailed comparison scores',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),

            // Upload buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _uploadSampleCV,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Upload Sample CV'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3B82F6),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _uploadYourCV,
                    icon: const Icon(Icons.person),
                    label: const Text('Upload Your CV'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9333EA),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Status indicators
            if (sampleCVContent != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1F),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFF3B82F6).withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Color(0xFF3B82F6)),
                    const SizedBox(width: 8),
                    const Text('Sample CV uploaded'),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            if (yourCVContent != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1F),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFF9333EA).withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Color(0xFF9333EA)),
                    const SizedBox(width: 8),
                    const Text('Your CV uploaded'),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            // Comparison Results
            if (comparisonScores != null) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1F),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF9333EA).withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Comparison Results',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ...comparisonScores!.entries.map((entry) {
                      if (entry.key == 'Overall') {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                _getScoreColor(
                                  entry.value,
                                ).withValues(alpha: 0.2),
                                _getScoreColor(
                                  entry.value,
                                ).withValues(alpha: 0.1),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _getScoreColor(
                                entry.value,
                              ).withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                entry.key,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${entry.value.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: _getScoreColor(entry.value),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(entry.key)),
                            Container(
                              width: 100,
                              height: 8,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2A2A2F),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: entry.value / 100,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: _getScoreColor(entry.value),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 50,
                              child: Text(
                                '${entry.value.toStringAsFixed(0)}%',
                                style: TextStyle(
                                  color: _getScoreColor(entry.value),
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
