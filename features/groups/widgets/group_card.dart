import 'package:flutter/material.dart';
import '../matches_screen.dart';
import '../models/group_model.dart';
import 'team_row.dart';

// Tek bir grup için puan durumu kartı
class GroupCard extends StatelessWidget {
  final Group group;

  const GroupCard({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sortedTeams = group.sortedTeams;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Grup başlığı
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Text(
              'Grup ${group.name}',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          // Sütun başlıkları
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                const SizedBox(width: 26), // sıra + boşluk
                const SizedBox(width: 26), // bayrak
                const Expanded(child: SizedBox()),
                ..._columnHeaders(context),
              ],
            ),
          ),
          const Divider(height: 1),
          // Takım satırları
          ...sortedTeams.asMap().entries.map(
                (entry) => TeamRow(team: entry.value, rank: entry.key + 1),
              ),
          const Divider(height: 1),
          // Maçları gör butonu
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => GroupMatchesScreen(group: group),
              ),
            ),
            icon: const Icon(Icons.sports_soccer, size: 16),
            label: const Text('Maçları Gör'),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ],
      ),
    );
  }

  // Sütun başlık etiketleri
  List<Widget> _columnHeaders(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
        );
    return ['O', 'G', 'B', 'M', 'A/Y', 'Pts']
        .map(
          (label) => SizedBox(
            width: 30,
            child: Text(label, textAlign: TextAlign.center, style: style),
          ),
        )
        .toList();
  }
}
