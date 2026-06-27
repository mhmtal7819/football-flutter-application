import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../services/api_service.dart';

// Takım bazlı turnuva istatistikleri ekranı
class TeamStatsScreen extends StatefulWidget {
  final int teamId;
  final String teamName;
  final String teamLogo;

  const TeamStatsScreen({
    super.key,
    required this.teamId,
    required this.teamName,
    required this.teamLogo,
  });

  @override
  State<TeamStatsScreen> createState() => _TeamStatsScreenState();
}

class _TeamStatsScreenState extends State<TeamStatsScreen> {
  late Future<Map<String, dynamic>> _statsFuture;

  @override
  void initState() {
    super.initState();
    _statsFuture = ApiService().fetchTeamStatistics(widget.teamId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.teamName)),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _statsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data;
          if (data == null || data.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Bu takıma ait istatistik bulunamadı.\n(API verisi henüz mevcut olmayabilir.)',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return _TeamStatsBody(data: data, teamLogo: widget.teamLogo);
        },
      ),
    );
  }
}

// ─── İstatistik gövdesi ──────────────────────────────────────────────
class _TeamStatsBody extends StatelessWidget {
  final Map<String, dynamic> data;
  final String teamLogo;

  const _TeamStatsBody({required this.data, required this.teamLogo});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TeamHeader(data: data, teamLogo: teamLogo),
          const SizedBox(height: 16),
          _FixtureCard(data: data),
          const SizedBox(height: 12),
          _GoalCard(data: data),
          const SizedBox(height: 12),
          _StreaksCard(data: data),
          const SizedBox(height: 12),
          _ExtrasCard(data: data),
          const SizedBox(height: 12),
          _CardsCard(data: data),
        ],
      ),
    );
  }
}

// ─── Takım başlığı: logo + form şeridi ──────────────────────────────
class _TeamHeader extends StatelessWidget {
  final Map<String, dynamic> data;
  final String teamLogo;

  const _TeamHeader({required this.data, required this.teamLogo});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final form = data['form']?.toString() ?? '';
    final logoUrl = data['team']?['logo']?.toString() ?? teamLogo;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          // Logo
          SizedBox(
            width: 72, height: 72,
            child: logoUrl.isNotEmpty
                ? SvgPicture.network(logoUrl, fit: BoxFit.contain,
                    placeholderBuilder: (_) => const Icon(Icons.shield, size: 56))
                : const Icon(Icons.shield, size: 56),
          ),
          const SizedBox(height: 12),
          // Takım adı (API'den)
          Text(
            data['team']?['name']?.toString() ?? '',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          if (form.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'Son Form',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 6),
            // Son 5 maç form çipleri (soldan sağa en yenisi)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: form.characters.take(10).map((c) => _FormChip(c)).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

// W / D / L renkli form çipi
class _FormChip extends StatelessWidget {
  final String letter;
  const _FormChip(this.letter);

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final String label;
    switch (letter) {
      case 'W':
        bg = Colors.green;
        label = 'G';
      case 'D':
        bg = Colors.orange;
        label = 'B';
      case 'L':
        bg = Colors.red;
        label = 'M';
      default:
        bg = Colors.grey;
        label = letter;
    }
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      width: 26, height: 26,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Center(
        child: Text(label,
            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

// ─── Fikstür özet kartı ──────────────────────────────────────────────
class _FixtureCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _FixtureCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final fixtures = data['fixtures'] as Map<String, dynamic>? ?? {};
    final played  = fixtures['played']  as Map? ?? {};
    final wins    = fixtures['wins']    as Map? ?? {};
    final draws   = fixtures['draws']   as Map? ?? {};
    final loses   = fixtures['loses']   as Map? ?? {};

    return _SectionCard(
      title: 'Fikstür Özeti',
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(2),
          1: FlexColumnWidth(1),
          2: FlexColumnWidth(1),
          3: FlexColumnWidth(1),
        },
        children: [
          _tableHeader(context, ['', 'Ev', 'Dep', 'Top']),
          _tableRow(context, 'Oynanan', played),
          _tableRow(context, 'Galibiyet', wins),
          _tableRow(context, 'Beraberlik', draws),
          _tableRow(context, 'Mağlubiyet', loses),
        ],
      ),
    );
  }

  TableRow _tableHeader(BuildContext context, List<String> cols) {
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5));
    return TableRow(
      children: cols
          .map((c) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(c, style: style, textAlign: TextAlign.center),
              ))
          .toList(),
    );
  }

  TableRow _tableRow(BuildContext context, String label, Map row) {
    final theme = Theme.of(context);
    cell(dynamic v) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text('${v ?? '-'}',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
        );
    return TableRow(children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(label, style: theme.textTheme.bodySmall),
      ),
      cell(row['home']),
      cell(row['away']),
      cell(row['total']),
    ]);
  }
}

// ─── Gol istatistikleri kartı ────────────────────────────────────────
class _GoalCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _GoalCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final goals = data['goals'] as Map<String, dynamic>? ?? {};
    final forG   = goals['for']     as Map<String, dynamic>? ?? {};
    final againstG = goals['against'] as Map<String, dynamic>? ?? {};

    final forTotal   = forG['total']   as Map? ?? {};
    final forAvg     = forG['average'] as Map? ?? {};
    final agTotal    = againstG['total']   as Map? ?? {};
    final agAvg      = againstG['average'] as Map? ?? {};

    return _SectionCard(
      title: 'Gol İstatistikleri',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _GoalStat(
                  label: 'Atılan Gol',
                  total: '${forTotal['total'] ?? 0}',
                  evAvg: forAvg['home']?.toString() ?? '-',
                  depAvg: forAvg['away']?.toString() ?? '-',
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _GoalStat(
                  label: 'Yenilen Gol',
                  total: '${agTotal['total'] ?? 0}',
                  evAvg: agAvg['home']?.toString() ?? '-',
                  depAvg: agAvg['away']?.toString() ?? '-',
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _GoalMinutes(label: 'Atılan Gol Dağılımı', minuteMap: forG['minute'] as Map?),
        ],
      ),
    );
  }
}

class _GoalStat extends StatelessWidget {
  final String label, total, evAvg, depAvg;
  final Color color;
  const _GoalStat({required this.label, required this.total, required this.evAvg, required this.depAvg, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelSmall?.copyWith(color: color)),
          const SizedBox(height: 4),
          Text(total, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 8),
          Text('Ev ort: $evAvg', style: theme.textTheme.labelSmall),
          Text('Dep ort: $depAvg', style: theme.textTheme.labelSmall),
        ],
      ),
    );
  }
}

// Dakika bazlı gol dağılımı çubukları
class _GoalMinutes extends StatelessWidget {
  final String label;
  final Map? minuteMap;
  const _GoalMinutes({required this.label, required this.minuteMap});

  static const _slots = ['0-15', '16-30', '31-45', '46-60', '61-75', '76-90', '91-105', '106-120'];

  @override
  Widget build(BuildContext context) {
    if (minuteMap == null) return const SizedBox.shrink();
    final theme = Theme.of(context);

    final counts = _slots.map((s) {
      final entry = minuteMap![s] as Map?;
      return (entry?['total'] as int?) ?? 0;
    }).toList();
    final maxCount = counts.reduce((a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.5))),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(_slots.length, (i) {
            final count = counts[i];
            final heightFrac = maxCount > 0 ? count / maxCount : 0.0;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (count > 0)
                      Text('$count', style: theme.textTheme.labelSmall?.copyWith(fontSize: 9)),
                    const SizedBox(height: 2),
                    Container(
                      height: 40 * heightFrac + 4,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(_slots[i].replaceAll('-', '\n'),
                        style: const TextStyle(fontSize: 7),
                        textAlign: TextAlign.center),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

// ─── En uzun seriler kartı ───────────────────────────────────────────
class _StreaksCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _StreaksCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final biggest = data['biggest'] as Map<String, dynamic>? ?? {};
    final streak  = biggest['streak'] as Map? ?? {};

    return _SectionCard(
      title: 'En Uzun Seriler',
      child: Row(
        children: [
          Expanded(child: _StreakItem(label: 'Galibiyet', value: '${streak['wins'] ?? 0}', color: Colors.green)),
          Expanded(child: _StreakItem(label: 'Beraberlik', value: '${streak['draws'] ?? 0}', color: Colors.orange)),
          Expanded(child: _StreakItem(label: 'Mağlubiyet', value: '${streak['loses'] ?? 0}', color: Colors.red)),
        ],
      ),
    );
  }
}

class _StreakItem extends StatelessWidget {
  final String label, value;
  final Color color;
  const _StreakItem({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.labelSmall, textAlign: TextAlign.center),
        const SizedBox(height: 2),
        Text('maç', style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45))),
      ],
    );
  }
}

// ─── Ek bilgiler: temiz kale, gol atamayan ──────────────────────────
class _ExtrasCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _ExtrasCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final cleanSheet    = data['clean_sheet']     as Map? ?? {};
    final failedToScore = data['failed_to_score'] as Map? ?? {};
    final penalty       = data['penalty']         as Map? ?? {};

    return _SectionCard(
      title: 'Ek Bilgiler',
      child: Column(
        children: [
          _ExtraRow('Temiz Kale', '${cleanSheet['total'] ?? 0} maç'),
          _ExtraRow('Gol Atamayan Maç', '${failedToScore['total'] ?? 0} maç'),
          if ((penalty['total'] as int? ?? 0) > 0) ...[
            const Divider(height: 20),
            _ExtraRow(
              'Penaltı (${penalty['total'] ?? 0} toplam)',
              'İsabet: ${penalty['scored']?['total'] ?? 0} / Kaçırılan: ${penalty['missed']?['total'] ?? 0}',
            ),
          ],
        ],
      ),
    );
  }
}

class _ExtraRow extends StatelessWidget {
  final String label, value;
  const _ExtraRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          Text(value, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// ─── Kart istatistikleri ─────────────────────────────────────────────
class _CardsCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _CardsCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final cards  = data['cards'] as Map<String, dynamic>? ?? {};
    final yellow = cards['yellow'] as Map? ?? {};
    final red    = cards['red']    as Map? ?? {};

    int sumCards(Map m) => (m.values)
        .whereType<Map>()
        .fold(0, (acc, e) => acc + ((e['total'] as int?) ?? 0));

    return _SectionCard(
      title: 'Kartlar',
      child: Row(
        children: [
          Expanded(
            child: _CardStat(
              label: 'Sarı Kart',
              total: sumCards(yellow),
              color: Colors.amber.shade700,
              icon: Icons.rectangle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _CardStat(
              label: 'Kırmızı Kart',
              total: sumCards(red),
              color: Colors.red,
              icon: Icons.rectangle,
            ),
          ),
        ],
      ),
    );
  }
}

class _CardStat extends StatelessWidget {
  final String label;
  final int total;
  final Color color;
  final IconData icon;
  const _CardStat({required this.label, required this.total, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$total', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
              Text(label, style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Bölüm kart şablonu ──────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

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
            Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}
