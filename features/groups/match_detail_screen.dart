import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../services/api_service.dart';
import '../../services/ai_service.dart';
import 'models/match_model.dart';
import '../matches/widgets/ai_prediction_widget.dart';

class MatchDetailScreen extends StatefulWidget {
  final Match match;
  const MatchDetailScreen({super.key, required this.match});

  @override
  State<MatchDetailScreen> createState() => _MatchDetailScreenState();
}

class _MatchDetailScreenState extends State<MatchDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Future<Map<String, dynamic>> _statsFuture;
  late Future<List<Map<String, dynamic>>> _eventsFuture;
  late Future<AdvancedPredictionResult?> _predictionFuture;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _statsFuture  = ApiService().fetchMatchStatistics(widget.match.id);
    _eventsFuture = ApiService().fetchMatchEvents(widget.match.id);

    // Gelişmiş AI analizi: xG/şut/possession mock verileriyle her maç için çalıştır
    _predictionFuture = AiService().getAdvancedPrediction(
      homeTeam: widget.match.home.name,
      awayTeam: widget.match.away.name,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Maç Ayrıntıları')),
      body: Column(
        children: [
          // Maç başlık kartı
          _MatchHeader(match: widget.match),
          // Sekmeler
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'İstatistikler'),
              Tab(text: 'Olaylar'),
              Tab(text: 'AI Tahmin'),
            ],
            indicatorColor: theme.colorScheme.primary,
            labelColor: theme.colorScheme.primary,
            unselectedLabelColor: theme.colorScheme.onSurface.withValues(alpha: 0.55),
          ),
          // Sekme içerikleri
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // --- Sekme 1: İstatistikler ---
                FutureBuilder<Map<String, dynamic>>(
                  future: _statsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final stats = snapshot.data;
                    if (stats == null || stats.isEmpty) {
                      return const Center(child: Text('Bu maça ait istatistik bulunamadı.'));
                    }
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                            child: AiPredictionWidget(
                              homeTeam: widget.match.home.name,
                              awayTeam: widget.match.away.name,
                            ),
                          ),
                          _StatisticsSection(stats: stats),
                        ],
                      ),
                    );
                  },
                ),
                // --- Sekme 2: Olaylar ---
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: _eventsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final events = snapshot.data ?? [];
                    if (events.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Text(
                            'Maç olayları henüz mevcut değil.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }
                    return _EventsTab(
                      events: events,
                      homeTeam: widget.match.home.name,
                      awayTeam: widget.match.away.name,
                    );
                  },
                ),
                // --- Sekme 3: AI Tahmin ---
                _PredictionTab(
                  match: widget.match,
                  predictionFuture: _predictionFuture,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Maç başlık kartı ───────────────────────────────────────────────
class _MatchHeader extends StatelessWidget {
  final Match match;
  const _MatchHeader({required this.match});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            match.round,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _HeaderTeam(team: match.home, align: CrossAxisAlignment.end)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: match.isFinished || match.isLive
                    ? Text(
                        '${match.home.goals ?? 0}  –  ${match.away.goals ?? 0}',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      )
                    : Column(
                        children: [
                          Text(
                            _formatTime(match.date.toLocal()),
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          Text(
                            _formatDate(match.date.toLocal()),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
              ),
              Expanded(child: _HeaderTeam(team: match.away, align: CrossAxisAlignment.start)),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: match.isLive
                  ? Colors.green.withValues(alpha: 0.2)
                  : theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              match.isLive
                  ? '● CANLI${match.elapsed != null ? "  ${match.elapsed}'" : ""}'
                  : match.isFinished
                      ? 'Maç Sona Erdi'
                      : 'Başlamadı',
              style: theme.textTheme.labelSmall?.copyWith(
                color: match.isLive ? Colors.green : theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  String _formatDate(DateTime dt) {
    const months = ['Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', 'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }
}

class _HeaderTeam extends StatelessWidget {
  final MatchTeam team;
  final CrossAxisAlignment align;
  const _HeaderTeam({required this.team, required this.align});

  @override
  Widget build(BuildContext context) {
    final logo = team.logo.isNotEmpty
        ? SvgPicture.network(team.logo, width: 40, height: 40, fit: BoxFit.contain,
            placeholderBuilder: (_) => const Icon(Icons.shield, size: 36))
        : const Icon(Icons.shield, size: 36);

    return Column(
      crossAxisAlignment: align,
      children: [
        logo,
        const SizedBox(height: 8),
        Text(
          team.name,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: team.isWinner == true ? FontWeight.bold : FontWeight.normal,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
          textAlign: align == CrossAxisAlignment.end ? TextAlign.right : TextAlign.left,
        ),
      ],
    );
  }
}

// ─── İstatistikler bölümü ────────────────────────────────────────────
class _StatisticsSection extends StatelessWidget {
  final Map<String, dynamic> stats;
  const _StatisticsSection({required this.stats});

  static const _labels = {
    'Ball Possession':  'Topla Oynama',
    'Shots on Goal':    'İsabetli Şut',
    'Total Shots':      'Toplam Şut',
    'Blocked Shots':    'Engellenen Şut',
    'Corner Kicks':     'Korner',
    'Fouls':            'Faul',
    'Yellow Cards':     'Sarı Kart',
    'Red Cards':        'Kırmızı Kart',
    'Offsides':         'Ofsayt',
    'Goalkeeper Saves': 'Kurtarış',
    'Passes %':         'Pas İsabeti',
    'Substitutions':    'Değişiklik',
  };

  @override
  Widget build(BuildContext context) {
    final homeList = stats['home'] as List? ?? [];
    final awayList = stats['away'] as List? ?? [];

    Map<String, dynamic> toMap(List list) =>
        {for (final s in list) s['type'] as String: s['value']};

    final homeMap = toMap(homeList);
    final awayMap = toMap(awayList);

    final rows = _labels.entries
        .where((e) => homeMap.containsKey(e.key) || awayMap.containsKey(e.key))
        .map((e) => _StatRow(
              label: e.value,
              homeRaw: homeMap[e.key],
              awayRaw: awayMap[e.key],
            ))
        .toList();

    if (rows.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: Text('İstatistik verisi bulunamadı.')),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('İstatistikler',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ...rows,
            ],
          ),
        ),
      ),
    );
  }
}

// ─── AI Tahmin sekmesi ───────────────────────────────────────────────
class _PredictionTab extends StatelessWidget {
  final Match match;
  final Future<AdvancedPredictionResult?> predictionFuture;

  const _PredictionTab({required this.match, required this.predictionFuture});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AdvancedPredictionResult?>(
      future: predictionFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final result = snapshot.data;
        if (result == null) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                'Tahmin alınamadı.\nAI servisinin çalışıp çalışmadığını kontrol edin.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PredictionBadge(result: result, match: match),
              const SizedBox(height: 12),
              _ProbabilityBar(result: result, match: match),
              if (result.homeStats != null && result.awayStats != null) ...[
                const SizedBox(height: 12),
                _PlayStyleRow(
                  homeTeam: match.home.name,
                  awayTeam: match.away.name,
                  homeStats: result.homeStats!,
                  awayStats: result.awayStats!,
                ),
              ],
              const SizedBox(height: 12),
              _ShapCard(explanations: result.explanations),
            ],
          ),
        );
      },
    );
  }
}

// Tahmin rozeti: "Ev Sahibi Galip" / "Beraberlik" / "Deplasman Galip"
class _PredictionBadge extends StatelessWidget {
  final AdvancedPredictionResult result;
  final Match match;

  const _PredictionBadge({required this.result, required this.match});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pred = result.prediction;

    // API'nin döndürdüğü İngilizce veya Türkçe tahmin metnini Türkçe'ye çevir
    final Color color;
    final String label;
    final String icon;
    if (pred.contains('Home') || pred.contains('Ev')) {
      color = theme.colorScheme.primary;
      label = 'Ev Sahibi Kazanır';
      icon = '🏠';
    } else if (pred.contains('Away') || pred.contains('Dep')) {
      color = theme.colorScheme.error;
      label = 'Deplasman Kazanır';
      icon = '✈️';
    } else {
      color = Colors.orange;
      label = 'Beraberlik';
      icon = '🤝';
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color.withValues(alpha: 0.35), width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.auto_awesome, color: color, size: 16),
                const SizedBox(width: 6),
                Text('AI Tahmini',
                    style: theme.textTheme.labelMedium?.copyWith(
                        color: color, fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '$icon  $label',
              style: theme.textTheme.headlineSmall?.copyWith(
                  color: color, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              '${match.home.name} vs ${match.away.name}',
              style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// Ev sahibi kazanma olasılığı çubuğu
class _ProbabilityBar extends StatelessWidget {
  final AdvancedPredictionResult result;
  final Match match;

  const _ProbabilityBar({required this.result, required this.match});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final homeProb = result.homeWinProbabilityPercent.clamp(0.0, 100.0);
    final awayProb = (100 - homeProb).clamp(0.0, 100.0);
    final homeFrac = homeProb / 100;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kazanma Olasılığı',
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    match.home.name,
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    '${homeProb.toStringAsFixed(1)}%  –  ${awayProb.toStringAsFixed(1)}%',
                    style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: Text(
                    match.away.name,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Row(
                children: [
                  Flexible(
                    flex: (homeFrac * 100).round().clamp(1, 99),
                    child: Container(height: 14, color: theme.colorScheme.primary),
                  ),
                  Flexible(
                    flex: ((1 - homeFrac) * 100).round().clamp(1, 99),
                    child: Container(height: 14, color: theme.colorScheme.error),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// SHAP açıklamaları listesi
class _ShapCard extends StatelessWidget {
  final List<ShapExplanation> explanations;
  const _ShapCard({required this.explanations});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (explanations.isEmpty) return const SizedBox.shrink();

    // Etkiye göre büyükten küçüğe sırala
    final sorted = [...explanations]
      ..sort((a, b) => b.shapValue.abs().compareTo(a.shapValue.abs()));

    final maxAbs = sorted.first.shapValue.abs().clamp(0.001, double.infinity);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Model Açıklaması (SHAP)',
                    style:
                        theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                const Spacer(),
                Text('Ev  |  Dep',
                    style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.45))),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Pozitif SHAP → ev sahibini destekler, negatif → deplasmanı',
              style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.45)),
            ),
            const SizedBox(height: 14),
            ...sorted.map((s) => _ShapRow(shap: s, maxAbs: maxAbs)),
          ],
        ),
      ),
    );
  }
}

class _ShapRow extends StatelessWidget {
  final ShapExplanation shap;
  final double maxAbs;
  const _ShapRow({required this.shap, required this.maxAbs});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPositive = shap.shapValue >= 0;
    final barColor = isPositive ? theme.colorScheme.primary : theme.colorScheme.error;
    final barFrac = (shap.shapValue.abs() / maxAbs).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(shap.feature,
                    style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
              ),
              Text(
                (isPositive ? '+' : '') + shap.shapValue.toStringAsFixed(3),
                style: theme.textTheme.labelSmall?.copyWith(
                    color: barColor, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LayoutBuilder(builder: (context, c) {
            final barW = c.maxWidth * barFrac;
            return Stack(
              children: [
                // Arka plan
                Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                // Dolgu — pozitif ise soldan, negatif ise sağdan büyür
                Positioned(
                  left: isPositive ? null : c.maxWidth - barW,
                  right: isPositive ? c.maxWidth - barW : null,
                  child: Container(
                    width: barW,
                    height: 6,
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            );
          }),
          const SizedBox(height: 2),
          Text(shap.effect,
              style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.45))),
        ],
      ),
    );
  }
}

// Oyun kimliği satırı — her iki takımın play_style, xG, şut, korner verilerini gösterir
class _PlayStyleRow extends StatelessWidget {
  final String homeTeam;
  final String awayTeam;
  final TeamMatchStats homeStats;
  final TeamMatchStats awayStats;

  const _PlayStyleRow({
    required this.homeTeam,
    required this.awayTeam,
    required this.homeStats,
    required this.awayStats,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Oyun Kimliği Analizi',
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _TeamStyleColumn(
                    name: homeTeam,
                    stats: homeStats,
                    color: theme.colorScheme.primary,
                    align: CrossAxisAlignment.start,
                    theme: theme,
                  ),
                ),
                Container(
                  width: 1,
                  height: 100,
                  color: theme.colorScheme.outlineVariant,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                ),
                Expanded(
                  child: _TeamStyleColumn(
                    name: awayTeam,
                    stats: awayStats,
                    color: theme.colorScheme.error,
                    align: CrossAxisAlignment.end,
                    theme: theme,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TeamStyleColumn extends StatelessWidget {
  final String name;
  final TeamMatchStats stats;
  final Color color;
  final CrossAxisAlignment align;
  final ThemeData theme;

  const _TeamStyleColumn({
    required this.name,
    required this.stats,
    required this.color,
    required this.align,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final isRight = align == CrossAxisAlignment.end;
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(name,
            style: theme.textTheme.labelMedium
                ?.copyWith(color: color, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(stats.playStyle,
              style: theme.textTheme.labelSmall
                  ?.copyWith(color: color, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 8),
        _MiniStat(
            label: 'xG',
            value: stats.xG.toStringAsFixed(2),
            isRight: isRight,
            theme: theme),
        _MiniStat(
            label: 'Şut',
            value: stats.shots.toStringAsFixed(0),
            isRight: isRight,
            theme: theme),
        _MiniStat(
            label: 'Korner',
            value: stats.corners.toStringAsFixed(0),
            isRight: isRight,
            theme: theme),
        _MiniStat(
            label: 'Top',
            value: '%${stats.possession.toStringAsFixed(0)}',
            isRight: isRight,
            theme: theme),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final bool isRight;
  final ThemeData theme;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.isRight,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final labelWidget = Text(label,
        style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.55)));
    final valueWidget = Text(value,
        style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold));

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        mainAxisAlignment:
            isRight ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: isRight
            ? [valueWidget, const SizedBox(width: 4), labelWidget]
            : [labelWidget, const SizedBox(width: 4), valueWidget],
      ),
    );
  }
}

// ─── Maç Olayları sekmesi ───────────────────────────────────────────
class _EventsTab extends StatelessWidget {
  final List<Map<String, dynamic>> events;
  final String homeTeam;
  final String awayTeam;

  const _EventsTab({
    required this.events,
    required this.homeTeam,
    required this.awayTeam,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      child: Column(
        children: [
          // Takım başlık satırı
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(homeTeam,
                      style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 48),
                Expanded(
                  child: Text(awayTeam,
                      textAlign: TextAlign.right,
                      style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.error,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          const SizedBox(height: 8),
          ...events.map((e) => _EventRow(event: e, theme: theme)),
        ],
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  final Map<String, dynamic> event;
  final ThemeData theme;

  const _EventRow({required this.event, required this.theme});

  @override
  Widget build(BuildContext context) {
    final isHome   = event['isHome'] as bool? ?? true;
    final type     = event['type']   as String? ?? '';
    final player   = event['player'] as String? ?? '';
    final second   = event['second'] as String?;
    final minute   = event['minute'] as int? ?? 0;

    final (icon, color) = switch (type) {
      'GOAL'         => ('⚽', theme.colorScheme.primary),
      'OWN_GOAL'     => ('⚽', theme.colorScheme.error),
      'PENALTY'      => ('⚽ P', theme.colorScheme.primary),
      'YELLOW_CARD'  => ('🟨', const Color(0xFFF9A825)),
      'RED_CARD'     => ('🟥', theme.colorScheme.error),
      'SUBSTITUTION' => ('🔄', theme.colorScheme.secondary),
      _              => ('•', theme.colorScheme.onSurface),
    };

    // Oyuncu adının soyadını al (uzun isimler için)
    String shortName(String name) {
      final parts = name.trim().split(' ');
      return parts.length > 1 ? parts.last : name;
    }

    final playerWidget = Column(
      crossAxisAlignment: isHome ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          shortName(player),
          style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, color: color),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (second != null && second.isNotEmpty)
          Text(
            type == 'SUBSTITUTION' ? '↓ ${shortName(second)}' : '🅰 ${shortName(second)}',
            style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          // Ev sahibi tarafı
          Expanded(
            child: isHome ? playerWidget : const SizedBox.shrink(),
          ),
          // Merkez: dakika + ikon
          SizedBox(
            width: 56,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(icon, style: const TextStyle(fontSize: 14)),
                Text(
                  "$minute'",
                  style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
                ),
              ],
            ),
          ),
          // Deplasman tarafı
          Expanded(
            child: !isHome ? playerWidget : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

// Tek istatistik satırı: [ev değeri] [====|====] [deplasman değeri]
class _StatRow extends StatelessWidget {
  final String label;
  final dynamic homeRaw;
  final dynamic awayRaw;

  const _StatRow({required this.label, required this.homeRaw, required this.awayRaw});

  double _parse(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString().replaceAll('%', '')) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final homeVal = _parse(homeRaw);
    final awayVal = _parse(awayRaw);
    final total = homeVal + awayVal;
    final homeFrac = total > 0 ? homeVal / total : 0.5;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 44,
                child: Text(
                  homeRaw?.toString() ?? '0',
                  textAlign: TextAlign.right,
                  style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Row(
                    children: [
                      Flexible(
                        flex: (homeFrac * 100).round().clamp(1, 99),
                        child: Container(height: 8, color: theme.colorScheme.primary),
                      ),
                      Flexible(
                        flex: ((1 - homeFrac) * 100).round().clamp(1, 99),
                        child: Container(height: 8, color: theme.colorScheme.secondary),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 44,
                child: Text(
                  awayRaw?.toString() ?? '0',
                  textAlign: TextAlign.left,
                  style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}
