import 'dart:math';
import 'package:flutter/material.dart';
import '../models/lineup_model.dart';

// Ana widget: Formasyon sahasını ve yedek listesini gösterir
class PitchWidget extends StatelessWidget {
  final TeamLineup home;
  final TeamLineup? away;

  const PitchWidget({super.key, required this.home, this.away});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Takım renk göstergesi
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: _TeamLegend(home: home, away: away),
          ),
          // Saha
          Padding(
            padding: const EdgeInsets.all(16),
            child: AspectRatio(
              aspectRatio: 0.58,
              child: _Pitch(home: home, away: away),
            ),
          ),
          // Yedekler
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: _SubstitutesList(home: home, away: away),
          ),
        ],
      ),
    );
  }
}

// ─── Saha widget'ı ───────────────────────────────────────────────────
class _Pitch extends StatelessWidget {
  final TeamLineup home;
  final TeamLineup? away;

  const _Pitch({required this.home, this.away});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final w = constraints.maxWidth;
      final h = constraints.maxHeight;

      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          children: [
            // Saha zemini ve çizgileri
            CustomPaint(size: Size(w, h), painter: _PitchPainter()),
            // Deplasman formasyon etiketi (üst)
            if (away != null)
              Positioned(
                top: 8, left: 0, right: 0,
                child: Center(child: _FormationChip(away!.formation)),
              ),
            // Ev sahibi formasyon etiketi (alt)
            Positioned(
              bottom: 8, left: 0, right: 0,
              child: Center(child: _FormationChip(home.formation)),
            ),
            // Deplasman oyuncuları (üst yarı)
            if (away != null)
              ..._placePlayers(away!.startXI, w, h, isHome: false),
            // Ev sahibi oyuncuları (alt yarı)
            ..._placePlayers(home.startXI, w, h, isHome: true),
          ],
        ),
      );
    });
  }

  List<Widget> _placePlayers(List<LineupPlayer> players, double w, double h, {required bool isHome}) {
    final withGrid = players.where((p) => p.gridRow > 0).toList();
    if (withGrid.isEmpty) return [];

    final maxRow = withGrid.map((p) => p.gridRow).reduce(max);

    // Aynı satırdaki oyuncu sayısı (yatay dağılım için)
    final countPerRow = <int, int>{};
    for (final p in withGrid) {
      countPerRow[p.gridRow] = (countPerRow[p.gridRow] ?? 0) + 1;
    }

    const pw = 54.0; // oyuncu widget genişliği
    const ph = 50.0; // oyuncu widget yüksekliği

    return withGrid.map((player) {
      final row = player.gridRow;
      final col = player.gridCol;
      final inRow = countPerRow[row] ?? 1;

      // Yatay konum: satırdaki oyuncular eşit aralıklı
      final xFrac = col / (inRow + 1);

      // Dikey konum: GK alt/üstte, forvetler orta çizgiye yakın
      final rowFrac = maxRow > 1 ? (row - 1) / (maxRow - 1) : 0.5;
      final yFrac = isHome
          ? 0.93 - rowFrac * 0.38 // GK=0.93 (alt), Forvet=0.55 (üste doğru)
          : 0.07 + rowFrac * 0.38; // GK=0.07 (üst), Forvet=0.45 (alta doğru)

      return Positioned(
        left: (xFrac * w - pw / 2).clamp(2.0, w - pw - 2),
        top: (yFrac * h - ph / 2).clamp(2.0, h - ph - 2),
        child: _PlayerMarker(player: player, isHome: isHome),
      );
    }).toList();
  }
}

// Oyuncu dairesi + isim etiketi
class _PlayerMarker extends StatelessWidget {
  final LineupPlayer player;
  final bool isHome;

  const _PlayerMarker({required this.player, required this.isHome});

  @override
  Widget build(BuildContext context) {
    final color = isHome ? const Color(0xFF1565C0) : const Color(0xFFB71C1C);

    return SizedBox(
      width: 54,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 4, offset: const Offset(0, 2)),
              ],
            ),
            child: Center(
              child: Text(
                '${player.number}',
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              player.shortName,
              style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}

// Formasyon etiketi (4-3-3 vb.)
class _FormationChip extends StatelessWidget {
  final String formation;
  const _FormationChip(this.formation);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        formation,
        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
      ),
    );
  }
}

// ─── Saha CustomPainter ──────────────────────────────────────────────
class _PitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Zemin — koyu yeşil
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = const Color(0xFF1B5E20));

    // Şeritler (8 yatay şerit, daha açık yeşil)
    final stripePaint = Paint()..color = const Color(0xFF2E7D32);
    final stripeH = h / 8;
    for (int i = 0; i < 8; i += 2) {
      canvas.drawRect(Rect.fromLTWH(0, i * stripeH, w, stripeH), stripePaint);
    }

    // Beyaz çizgi stili
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.80)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    final dot = Paint()..color = Colors.white.withValues(alpha: 0.80);

    // Kenar boşlukları
    const mx = 0.05;
    const my = 0.025;
    final lx = w * mx;
    final rx = w * (1 - mx);
    final ty = h * my;
    final by = h * (1 - my);
    final fw = rx - lx;
    final fh = by - ty;

    // Dış çerçeve
    canvas.drawRect(Rect.fromLTRB(lx, ty, rx, by), line);

    // Orta çizgi
    canvas.drawLine(Offset(lx, h * 0.5), Offset(rx, h * 0.5), line);

    // Orta çember
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), fw * 0.15, line);
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), 3.5, dot);

    // Ceza sahaları
    final paW = fw * 0.60;
    final paH = fh * 0.175;
    // Üst
    canvas.drawRect(Rect.fromLTRB(lx + (fw - paW) / 2, ty, lx + (fw + paW) / 2, ty + paH), line);
    // Alt
    canvas.drawRect(Rect.fromLTRB(lx + (fw - paW) / 2, by - paH, lx + (fw + paW) / 2, by), line);

    // 6 metre sahaları
    final gyW = fw * 0.30;
    final gyH = fh * 0.075;
    canvas.drawRect(Rect.fromLTRB(lx + (fw - gyW) / 2, ty, lx + (fw + gyW) / 2, ty + gyH), line);
    canvas.drawRect(Rect.fromLTRB(lx + (fw - gyW) / 2, by - gyH, lx + (fw + gyW) / 2, by), line);

    // Penaltı noktaları
    final penY = fh * 0.14;
    canvas.drawCircle(Offset(w * 0.5, ty + penY), 3.5, dot);
    canvas.drawCircle(Offset(w * 0.5, by - penY), 3.5, dot);

    // Penaltı yayları
    canvas.drawArc(
      Rect.fromCircle(center: Offset(w * 0.5, ty + penY), radius: fw * 0.15),
      pi * 0.18, pi * 0.64, false, line,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(w * 0.5, by - penY), radius: fw * 0.15),
      -pi * 0.82, pi * 0.64, false, line,
    );

    // Köşe yayları
    final cr = w * 0.025;
    void cornerArc(Offset c, double start) =>
        canvas.drawArc(Rect.fromCircle(center: c, radius: cr), start, pi / 2, false, line);
    cornerArc(Offset(lx, ty), 0);
    cornerArc(Offset(rx, ty), pi / 2);
    cornerArc(Offset(lx, by), -pi / 2);
    cornerArc(Offset(rx, by), pi);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ─── Takım renk göstergesi ───────────────────────────────────────────
class _TeamLegend extends StatelessWidget {
  final TeamLineup home;
  final TeamLineup? away;

  const _TeamLegend({required this.home, this.away});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        _dot(const Color(0xFF1565C0)),
        const SizedBox(width: 6),
        Expanded(child: Text(home.teamName, style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold))),
        if (away != null) ...[
          Expanded(child: Text(away!.teamName, textAlign: TextAlign.right, style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold))),
          const SizedBox(width: 6),
          _dot(const Color(0xFFB71C1C)),
        ],
      ],
    );
  }

  Widget _dot(Color c) => Container(width: 12, height: 12, decoration: BoxDecoration(color: c, shape: BoxShape.circle));
}

// ─── Yedekler listesi ────────────────────────────────────────────────
class _SubstitutesList extends StatelessWidget {
  final TeamLineup home;
  final TeamLineup? away;

  const _SubstitutesList({required this.home, this.away});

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
            Text('Yedek Oyuncular', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _SubColumn(lineup: home, isHome: true)),
                if (away != null) ...[
                  Container(width: 1, color: theme.colorScheme.outlineVariant, margin: const EdgeInsets.symmetric(horizontal: 12)),
                  Expanded(child: _SubColumn(lineup: away!, isHome: false)),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SubColumn extends StatelessWidget {
  final TeamLineup lineup;
  final bool isHome;
  const _SubColumn({required this.lineup, required this.isHome});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isHome ? const Color(0xFF1565C0) : const Color(0xFFB71C1C);
    return Column(
      crossAxisAlignment: isHome ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        // Teknik direktör
        Text(
          '🧑‍💼 ${lineup.coachName}',
          style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w600),
          textAlign: isHome ? TextAlign.start : TextAlign.end,
        ),
        const SizedBox(height: 8),
        ...lineup.substitutes.map((p) => Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Row(
            mainAxisAlignment: isHome ? MainAxisAlignment.start : MainAxisAlignment.end,
            children: isHome
                ? [
                    Container(
                      width: 22, height: 22,
                      decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle,
                          border: Border.all(color: color.withValues(alpha: 0.4))),
                      child: Center(child: Text('${p.number}', style: TextStyle(fontSize: 9, color: color, fontWeight: FontWeight.bold))),
                    ),
                    const SizedBox(width: 6),
                    Flexible(child: Text(p.name, style: theme.textTheme.bodySmall)),
                  ]
                : [
                    Flexible(child: Text(p.name, style: theme.textTheme.bodySmall, textAlign: TextAlign.end)),
                    const SizedBox(width: 6),
                    Container(
                      width: 22, height: 22,
                      decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle,
                          border: Border.all(color: color.withValues(alpha: 0.4))),
                      child: Center(child: Text('${p.number}', style: TextStyle(fontSize: 9, color: color, fontWeight: FontWeight.bold))),
                    ),
                  ],
          ),
        )),
      ],
    );
  }
}
