import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../match_detail_screen.dart';
import '../models/match_model.dart';
import '../../stats/team_stats_screen.dart';

// Tek bir maçı gösteren kart widget'ı
class MatchCard extends StatelessWidget {
  final Match match;

  const MatchCard({super.key, required this.match});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MatchDetailScreen(match: match)),
        ),
        child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          children: [
            // Tur bilgisi ve durum
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  match.round,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
                _StatusBadge(match: match),
              ],
            ),
            const SizedBox(height: 12),
            // Ana skor satırı
            Row(
              children: [
                // Ev sahibi
                Expanded(
                  child: _TeamSide(
                    team: match.home,
                    isHome: true,
                    onTap: match.home.id > 0
                        ? () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TeamStatsScreen(
                                  teamId: match.home.id,
                                  teamName: match.home.name,
                                  teamLogo: match.home.logo,
                                ),
                              ),
                            )
                        : null,
                  ),
                ),
                // Skor veya saat
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: _ScoreOrTime(match: match),
                ),
                // Deplasman
                Expanded(
                  child: _TeamSide(
                    team: match.away,
                    isHome: false,
                    onTap: match.away.id > 0
                        ? () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TeamStatsScreen(
                                  teamId: match.away.id,
                                  teamName: match.away.name,
                                  teamLogo: match.away.logo,
                                ),
                              ),
                            )
                        : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }

}

// Takım logosu ve adı — onTap verilirse tıklanabilir olur
class _TeamSide extends StatelessWidget {
  final MatchTeam team;
  final bool isHome;
  final VoidCallback? onTap;

  const _TeamSide({required this.team, required this.isHome, this.onTap});

  @override
  Widget build(BuildContext context) {
    final nameWidget = Text(
      team.name,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: team.isWinner == true ? FontWeight.bold : FontWeight.normal,
          ),
      textAlign: isHome ? TextAlign.right : TextAlign.left,
      overflow: TextOverflow.ellipsis,
    );
    final logo = _TeamLogo(url: team.logo);

    final content = Row(
      mainAxisAlignment: isHome ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: isHome
          ? [Flexible(child: nameWidget), const SizedBox(width: 8), logo]
          : [logo, const SizedBox(width: 8), Flexible(child: nameWidget)],
    );

    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(padding: const EdgeInsets.all(4), child: content),
    );
  }
}

// Takım logosu — URL yoksa veya yüklenemezse ikon göster
class _TeamLogo extends StatelessWidget {
  final String url;
  const _TeamLogo({required this.url});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 28,
      child: url.isNotEmpty
          ? SvgPicture.network(
              url,
              fit: BoxFit.contain,
              placeholderBuilder: (_) => const Icon(Icons.shield, size: 24),
            )
          : const Icon(Icons.shield, size: 24),
    );
  }
}

// Bitti ise skor, başlamadıysa saat
class _ScoreOrTime extends StatelessWidget {
  final Match match;
  const _ScoreOrTime({required this.match});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (match.isFinished || match.isLive) {
      return Column(
        children: [
          Text(
            '${match.home.goals ?? 0}  -  ${match.away.goals ?? 0}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: match.isLive ? Colors.green : null,
            ),
          ),
          if (match.isLive && match.elapsed != null)
            Text(
              "${match.elapsed}'",
              style: theme.textTheme.labelSmall?.copyWith(color: Colors.green),
            ),
        ],
      );
    }

    // Henüz başlamadı — saat göster
    final local = match.date.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return Column(
      children: [
        Text(
          '$hour:$minute',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(
          _formatDate(local),
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime dt) {
    const months = ['Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', 'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'];
    return '${dt.day} ${months[dt.month - 1]}';
  }
}

// Maç durum etiketi (Bitti / Canlı / Yaklaşan)
class _StatusBadge extends StatelessWidget {
  final Match match;
  const _StatusBadge({required this.match});

  @override
  Widget build(BuildContext context) {
    final Color color;
    final String label;

    if (match.isLive) {
      color = Colors.green;
      label = '● CANLI';
    } else if (match.isFinished) {
      color = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4);
      label = 'Bitti';
    } else {
      color = Theme.of(context).colorScheme.primary;
      label = 'Yaklaşan';
    }

    return Text(
      label,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
    );
  }
}
