// ============================================================================
// GAMIFICATION TEST SCREEN - MOCK UI FOR TESTING
// ============================================================================
// This screen provides mock controls to test gamification features
// without needing Phase 2 assessment functionality.
//
// Features:
// - Simulate assessment completions
// - Add mock assessment data
// - Test badge awarding
// - View progress with mock data
// - Reset gamification data
// ============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../authentication/providers/auth_provider.dart';
import '../providers/gamification_provider.dart';
import '../services/gamification_service.dart';
import '../../../core/services/database_service.dart';
import '../../assessment/services/assessment_service.dart';
import '../../assessment/models/assessment_model.dart';

class GamificationTestScreen extends StatefulWidget {
  const GamificationTestScreen({super.key});

  @override
  State<GamificationTestScreen> createState() => _GamificationTestScreenState();
}

class _GamificationTestScreenState extends State<GamificationTestScreen> {
  final TextEditingController _studyIdController = TextEditingController();
  bool _isEarly = false;
  int _mockAssessmentsToAdd = 1;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Set default study ID
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final currentUser = authProvider.currentUser;
      if (currentUser != null) {
        _studyIdController.text = currentUser.studyId;
      }
    });
  }

  @override
  void dispose() {
    _studyIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gamification Test'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Study ID Input
            _buildStudyIdSection(),

            const SizedBox(height: 24),

            // Current Stats Display
            _buildCurrentStats(),

            const SizedBox(height: 24),

            // Assessment Simulation
            _buildAssessmentSimulation(),

            const SizedBox(height: 24),

            // Mock Data Generation
            _buildMockDataSection(),

            const SizedBox(height: 24),

            // Badge Testing
            _buildBadgeTesting(),

            const SizedBox(height: 24),

            // Data Management
            _buildDataManagement(),

            const SizedBox(height: 24),

            // Navigation
            _buildNavigationButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildStudyIdSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Study ID',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _studyIdController,
              decoration: const InputDecoration(
                labelText: 'Enter Study ID',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentStats() {
    return Consumer<GamificationProvider>(
      builder: (context, provider, child) {
        final stats = provider.userStats;
        final earnedBadges = provider.earnedBadges.length;
        final totalBadges = 13; // BadgeType.values.length

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Current Stats',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatDisplay('Level', '${stats?.level ?? 0}'),
                    _buildStatDisplay('Points', '${stats?.totalPoints ?? 0}'),
                    _buildStatDisplay('Streak', '${stats?.currentStreak ?? 0}'),
                    _buildStatDisplay('Badges', '$earnedBadges/$totalBadges'),
                  ],
                ),
                if (stats != null) ...[
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: stats.levelProgress,
                    backgroundColor: Colors.grey[300],
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${stats.pointsToNextLevel} points to level ${stats.level + 1}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatDisplay(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        Text(
          label,
          style: TextStyle(color: Colors.grey[600], fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildAssessmentSimulation() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Simulate Assessment Completion',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Early completion toggle
            SwitchListTile(
              title: const Text('Early Completion'),
              subtitle: const Text('Award bonus points for completing early'),
              value: _isEarly,
              onChanged: (value) {
                setState(() {
                  _isEarly = value;
                });
              },
            ),

            const SizedBox(height: 16),

            // Simulate button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _simulateAssessmentCompletion,
                icon: const Icon(Icons.add_task),
                label: const Text('Complete Assessment'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ),

            const SizedBox(height: 8),
            Text(
              'This will award points, update streaks, and check for new badges',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMockDataSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add Mock Assessment Data',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Number of assessments
            Row(
              children: [
                const Text('Number of assessments:'),
                const SizedBox(width: 16),
                Expanded(
                  child: Slider(
                    value: _mockAssessmentsToAdd.toDouble(),
                    min: 1,
                    max: 10,
                    divisions: 9,
                    label: _mockAssessmentsToAdd.toString(),
                    onChanged: (value) {
                      setState(() {
                        _mockAssessmentsToAdd = value.toInt();
                      });
                    },
                  ),
                ),
                Text('${_mockAssessmentsToAdd}'),
              ],
            ),

            const SizedBox(height: 16),

            // Date picker
            ListTile(
              title: const Text('Assessment Date'),
              subtitle: Text(_formatDate(_selectedDate)),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 30)),
                  lastDate: DateTime.now().add(const Duration(days: 1)),
                );
                if (picked != null) {
                  setState(() {
                    _selectedDate = picked;
                  });
                }
              },
            ),

            const SizedBox(height: 16),

            // Add mock data button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _addMockAssessments,
                icon: const Icon(Icons.add_circle),
                label: Text('Add $_mockAssessmentsToAdd Mock Assessment(s)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadgeTesting() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Badge Testing',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Check badges button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _checkBadges,
                icon: const Icon(Icons.emoji_events),
                label: const Text('Check & Award Badges'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // View badges button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, '/badges');
                },
                icon: const Icon(Icons.view_list),
                label: const Text('View Badge Gallery'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataManagement() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Data Management',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Clear newly earned badges
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _clearNewBadges,
                icon: const Icon(Icons.clear),
                label: const Text('Clear New Badges'),
              ),
            ),

            const SizedBox(height: 8),

            // Reset gamification data
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _resetGamificationData,
                icon: const Icon(Icons.delete_forever),
                label: const Text('Reset All Gamification Data'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ),

            const SizedBox(height: 8),
            Text(
              'Warning: This will delete all gamification progress!',
              style: TextStyle(color: Colors.red[600], fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          onPressed: () {
            Navigator.pushNamed(context, '/progress');
          },
          icon: const Icon(Icons.show_chart),
          label: const Text('View Progress Screen'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.all(16),
          ),
        ),

        const SizedBox(height: 8),

        OutlinedButton.icon(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back),
          label: const Text('Back'),
        ),
      ],
    );
  }

  // ==========================================================================
  // ACTION METHODS
  // ==========================================================================

  Future<void> _refreshData() async {
    final studyId = _studyIdController.text.trim();
    if (studyId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a Study ID')),
      );
      return;
    }

    final provider = context.read<GamificationProvider>();
    await provider.loadUserStats(studyId);
    await provider.refreshGamificationData(studyId);
  }

  Future<void> _simulateAssessmentCompletion() async {
    final studyId = _studyIdController.text.trim();
    if (studyId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a Study ID')),
      );
      return;
    }

    try {
      final provider = context.read<GamificationProvider>();
      await provider.recordAssessmentCompletion(
        studyId: studyId,
        isEarly: _isEarly,
      );

      final points = provider.lastPointsAwarded;
      final newBadges = provider.newlyEarnedBadges;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Assessment completed! +$points points${newBadges.isNotEmpty ? ', ${newBadges.length} new badge(s)!' : ''}',
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _addMockAssessments() async {
    final studyId = _studyIdController.text.trim();
    if (studyId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a Study ID')),
      );
      return;
    }

    try {
      // Get services
      final databaseService = context.read<DatabaseService>();
      final assessmentService = AssessmentService(databaseService);

      // Add mock assessments
      for (int i = 0; i < _mockAssessmentsToAdd; i++) {
        final assessment = AssessmentModel(
          studyId: studyId,
          nrsScore: 3 + (i % 5), // Vary scores between 3-7
          vasScore: 30 + (i % 40), // Vary scores between 30-70
          timestamp: _selectedDate.subtract(Duration(hours: i)), // Spread them out
        );
        await assessmentService.saveAssessment(assessment);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added $_mockAssessmentsToAdd mock assessment(s)')),
      );

      // Refresh data
      await _refreshData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding mock data: $e')),
      );
    }
  }

  Future<void> _checkBadges() async {
    final studyId = _studyIdController.text.trim();
    if (studyId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a Study ID')),
      );
      return;
    }

    try {
      final databaseService = context.read<DatabaseService>();
      final assessmentService = AssessmentService(databaseService);
      final gamificationService = GamificationService(databaseService, assessmentService);

      final newBadges = await gamificationService.checkAndAwardBadges(studyId);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${newBadges.length} badge(s) checked/awarded'),
          duration: const Duration(seconds: 2),
        ),
      );

      // Refresh data
      await _refreshData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error checking badges: $e')),
      );
    }
  }

  Future<void> _clearNewBadges() async {
    final provider = context.read<GamificationProvider>();
    provider.clearNewBadges();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('New badges cleared')),
    );
  }

  Future<void> _resetGamificationData() async {
    final studyId = _studyIdController.text.trim();
    if (studyId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a Study ID')),
      );
      return;
    }

    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Gamification Data'),
        content: const Text(
          'This will permanently delete all gamification progress for this study ID. '
          'This action cannot be undone. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final databaseService = context.read<DatabaseService>();
      final assessmentService = AssessmentService(databaseService);
      final gamificationService = GamificationService(databaseService, assessmentService);

      await gamificationService.deleteUserGamificationData(studyId);

      final provider = context.read<GamificationProvider>();
      provider.resetState();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gamification data reset')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error resetting data: $e')),
      );
    }
  }

  // ==========================================================================
  // HELPER METHODS
  // ==========================================================================

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
