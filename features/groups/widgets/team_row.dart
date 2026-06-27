import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/group_model.dart';
import '../../stats/team_stats_screen.dart';

// Puan durumu tablosunda her takımı gösteren tek satır
class TeamRow extends StatelessWidget {
  final Team team;
  final int rank; // Sıralama (1-4)

  const TeamRow({super.key, required this.team, required this.rank});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // İlk 2 sıra eleme turuna gider — yeşil vurgu
    final isQualifying = rank <= 2;

    return InkWell(
      onTap: team.id > 0
          ? () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TeamStatsScreen(
                    teamId: team.id,
                    teamName: team.name,
                    teamLogo: team.flag,
                  ),
                ),
              )
          : null,
      child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: isQualifying ? Colors.green : Colors.transparent,
            width: 3,
          ),
        ),
      ),
      child: Row(
        children: [
          // Sıra numarası
          SizedBox(
            width: 20,
            child: Text(
              '$rank',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ),
          const SizedBox(width: 6),
          // Bayrak
          SizedBox(
            width: 24,
            height: 24,
            child: team.flag.isNotEmpty
                ? SvgPicture.network(
                    team.flag,
                    fit: BoxFit.contain,
                    placeholderBuilder: (_) => const Icon(Icons.flag, size: 20),
                  )
                : const Icon(Icons.flag, size: 20),
          ),
          const SizedBox(width: 8),
          // Takım adı
          Expanded(
            child: Text(
              team.name,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // İstatistik sütunları: O G B M A Y Pts
          _StatCell(value: '${team.played}'),
          _StatCell(value: '${team.won}'),
          _StatCell(value: '${team.drawn}'),
          _StatCell(value: '${team.lost}'),
          _StatCell(value: '${team.goalsFor}:${team.goalsAgainst}'),
          _StatCell(
            value: '${team.points}',
            bold: true,
            color: isQualifying ? Colors.green : null,
          ),
        ],
      ),
    ), // Container
    ); // InkWell
  }
}

// Tekrar kullanılabilir istatistik hücresi
class _StatCell extends StatelessWidget {
  final String value;
  final bool bold;
  final Color? color;

  const _StatCell({required this.value, this.bold = false, this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 30,
      child: Text(
        value,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              color: color,
            ),
      ),
    );
  }
}
