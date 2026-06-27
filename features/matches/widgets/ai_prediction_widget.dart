import 'package:flutter/material.dart';
import '../../../services/ai_service.dart';

class AiPredictionWidget extends StatefulWidget {
  final String homeTeam;
  final String awayTeam;

  const AiPredictionWidget({
    super.key,
    required this.homeTeam,
    required this.awayTeam,
  });

  @override
  State<AiPredictionWidget> createState() => _AiPredictionWidgetState();
}

class _AiPredictionWidgetState extends State<AiPredictionWidget> {
  late Future<AdvancedPredictionResult?> _predictionFuture;

  @override
  void initState() {
    super.initState();
    _predictionFuture = AiService().getAdvancedPrediction(
      homeTeam: widget.homeTeam,
      awayTeam: widget.awayTeam,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FutureBuilder<AdvancedPredictionResult?>(
      future: _predictionFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(32.0),
            child: Center(
              child: Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Yapay Zeka Maçı Analiz Ediyor...'),
                ],
              ),
            ),
          );
        }

        if (snapshot.hasError || snapshot.data == null) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('Yapay zeka analizi şu an kullanılamıyor.'),
            ),
          );
        }

        final result = snapshot.data!;
        final isHomeFavorite = result.homeWinProbabilityPercent > 50;

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Başlık
                Row(
                  children: [
                    Icon(Icons.psychology,
                        color: theme.colorScheme.primary, size: 28),
                    const SizedBox(width: 8),
                    Text(
                      'AI Tahmin Raporu',
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Tahmin etiketi
                Text(
                  result.prediction,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: isHomeFavorite
                        ? theme.colorScheme.primary
                        : theme.colorScheme.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                // Kazanma olasılığı çubuğu
                LinearProgressIndicator(
                  value: result.homeWinProbabilityPercent / 100,
                  backgroundColor:
                      theme.colorScheme.error.withValues(alpha: 0.3),
                  color: theme.colorScheme.primary,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(6),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${widget.homeTeam}: %${result.homeWinProbabilityPercent.toStringAsFixed(1)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${widget.awayTeam}: %${(100 - result.homeWinProbabilityPercent).toStringAsFixed(1)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),

                // Oyun Kimliği kartları (backend'den geliyorsa göster)
                if (result.homeStats != null && result.awayStats != null) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.0),
                    child: Divider(),
                  ),
                  Text(
                    'Oyun Kimliği Analizi',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _PlayStyleCard(
                          teamName: widget.homeTeam,
                          stats: result.homeStats!,
                          color: theme.colorScheme.primary,
                          theme: theme,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _PlayStyleCard(
                          teamName: widget.awayTeam,
                          stats: result.awayStats!,
                          color: theme.colorScheme.error,
                          theme: theme,
                        ),
                      ),
                    ],
                  ),
                ],

                // SHAP açıklamaları
                if (result.explanations.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.0),
                    child: Divider(),
                  ),
                  Text(
                    'Model Neden Böyle Düşünüyor?',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ...result.explanations
                      .map((exp) => _buildShapRow(exp, theme)),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildShapRow(ShapExplanation exp, ThemeData theme) {
    // SHAP değeri pozitifse ev sahibi lehine (↑), negatifse deplasman lehine (↓)
    final isPositive = exp.shapValue > 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isPositive ? Icons.trending_up : Icons.trending_down,
            color: isPositive
                ? theme.colorScheme.primary
                : theme.colorScheme.error,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exp.feature,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  exp.effect,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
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

// Takım oyun kimliği mini kartı
class _PlayStyleCard extends StatelessWidget {
  final String teamName;
  final TeamMatchStats stats;
  final Color color;
  final ThemeData theme;

  const _PlayStyleCard({
    required this.teamName,
    required this.stats,
    required this.color,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            teamName,
            style: theme.textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          // Oyun tarzı etiketi
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              stats.playStyle,
              style: theme.textTheme.labelSmall
                  ?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 8),
          _StatLine(label: 'xG', value: stats.xG.toStringAsFixed(2), theme: theme),
          _StatLine(label: 'Şut', value: stats.shots.toStringAsFixed(0), theme: theme),
          _StatLine(label: 'Korner', value: stats.corners.toStringAsFixed(0), theme: theme),
          _StatLine(
              label: 'Top Hak.',
              value: '%${stats.possession.toStringAsFixed(0)}',
              theme: theme),
        ],
      ),
    );
  }
}

class _StatLine extends StatelessWidget {
  final String label;
  final String value;
  final ThemeData theme;

  const _StatLine({
    required this.label,
    required this.value,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
          Text(value,
              style: theme.textTheme.labelSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
