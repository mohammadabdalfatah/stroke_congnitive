import 'package:flutter/material.dart';

import '../../services/app_state.dart';

class CognitiveProfilePage extends StatelessWidget {
  const CognitiveProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final recommendations = state.getAIRecommendations();

        return Scaffold(
          appBar: AppBar(
            title: Text(
              state.tr('ملف أداء التمارين', 'Exercise Performance Profile'),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(22),
              children: [
                // Clinician-approved training level.
                _buildAILevelCard(state),
                const SizedBox(height: 25),

                // 2. مضلع القدرات المعرفية (Cognitive Radar Map)
                _buildRadarCard(state),
                const SizedBox(height: 30),

                // Domains with lower exercise scores are shown for review.
                _buildInsightCard(
                  title: state.tr(
                    'مجالات لمراجعتها مع المعالج',
                    'Domains to review with your therapist',
                  ),
                  icon: Icons.auto_awesome,
                  color: Colors.purple,
                  content: recommendations
                      .map(
                        (domain) => state.tr(
                          'كانت نتائج التمارين أقل في مجال: $domain',
                          'Exercise scores were lower in: $domain',
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 20),

                // 4. نقاط القوة المكتشفة (AI Insight)
                _buildInsightCard(
                  title: state.tr(
                    'نتائج مرتفعة في بعض المجالات',
                    'Detected Strengths',
                  ),
                  icon: Icons.star_rounded,
                  color: Colors.green,
                  content: _generateAIStrengths(state),
                ),
                const SizedBox(height: 30),

                // 5. التنبيه الطبي القانوني (Clinical Disclaimer) - المطلب الإلزامي
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.grey),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          state.clinicalDisclaimer,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAILevelCard(AppState state) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF159A9C), Color(0xFF123B66)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF159A9C).withOpacity(0.3),
            blurRadius: 12,
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.psychology, color: Colors.white, size: 55),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.tr(
                    'المستوى التدريبي الذي اعتمده المعالج',
                    'Therapist-approved training level',
                  ),
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
                Text(
                  '${state.tr("المستوى", "Level")} ${state.userLevel}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              state.tr('خطة المعالج', 'Therapist plan'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadarCard(AppState state) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15),
        ],
      ),
      child: Column(
        children: [
          Text(
            state.tr('خريطة القدرات المعرفية', 'Cognitive Abilities Map'),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF123B66),
            ),
          ),
          const SizedBox(height: 25),
          SizedBox(
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.hexagon_outlined,
                  size: 180,
                  color: Colors.grey.shade200,
                ),
                Icon(
                  Icons.hub,
                  size: 120,
                  color: const Color(0xFF159A9C).withOpacity(0.2),
                ),
                _positionSkill(
                  state.tr('الذاكرة', 'Mem'),
                  state.memoryScore,
                  Alignment.topCenter,
                ),
                _positionSkill(
                  state.tr('الانتباه', 'Att'),
                  state.attentionScore,
                  Alignment.topRight,
                ),
                _positionSkill(
                  state.tr('السرعة', 'Spd'),
                  state.reactionScore,
                  Alignment.bottomRight,
                ),
                _positionSkill(
                  state.tr('الحل', 'Slv'),
                  state.problemSolvingScore,
                  Alignment.bottomLeft,
                ),
                _positionSkill(
                  state.tr('الإدراك', 'Vis'),
                  state.visualScore,
                  Alignment.topLeft,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _positionSkill(String label, int score, Alignment align) {
    return Align(
      alignment: align,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$score%',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF159A9C),
              fontSize: 16,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<String> content,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color.withOpacity(0.2), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          if (content.isEmpty)
            Text(
              AppState.instance.tr(
                'أكمل بعض التمارين لعرض ملخص الأداء.',
                'Complete exercises to see a performance summary.',
              ),
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            )
          else
            ...content.map(
              (text) => Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        text,
                        style: const TextStyle(
                          fontSize: 18,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<String> _generateAIStrengths(AppState state) {
    List<String> s = [];
    if (state.memoryScore >= 75)
      s.add(
        state.tr(
          'سجلت نتائج مرتفعة في تمارين الذاكرة.',
          'You recorded strong scores in memory exercises.',
        ),
      );
    if (state.visualScore >= 75)
      s.add(
        state.tr(
          'سجلت نتائج مرتفعة في تمارين الإدراك البصري.',
          'You recorded strong scores in visual perception exercises.',
        ),
      );
    if (state.reactionScore >= 75)
      s.add(
        state.tr(
          'سجلت نتائج مرتفعة في تمارين سرعة الاستجابة.',
          'You recorded strong scores in reaction exercises.',
        ),
      );
    if (s.isEmpty && state.completedExercisesCount > 0)
      s.add(
        state.tr(
          'أداء مستقر في جميع المهارات المعرفية.',
          'Stable performance across all cognitive skills.',
        ),
      );
    return s;
  }
}
