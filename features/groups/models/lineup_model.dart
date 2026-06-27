// Maç kadro modelleri

class LineupPlayer {
  final int id;
  final String name;
  final int number;
  final String pos; // G, D, M, F
  final String? grid; // "satır:sütun" formatı, örn. "2:3"

  const LineupPlayer({
    required this.id,
    required this.name,
    required this.number,
    required this.pos,
    this.grid,
  });

  factory LineupPlayer.fromJson(Map<String, dynamic> json) {
    return LineupPlayer(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      number: json['number'] ?? 0,
      pos: json['pos'] ?? '',
      grid: json['grid'],
    );
  }

  // Grid satırı (GK=1, artarak ileri pozisyona doğru gider)
  int get gridRow {
    if (grid == null) return 0;
    return int.tryParse(grid!.split(':').first) ?? 0;
  }

  // Grid sütunu (1=en sol)
  int get gridCol {
    if (grid == null) return 0;
    final parts = grid!.split(':');
    return parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
  }

  // Formasyon üzerinde göstermek için soyadı
  String get shortName => name.split(' ').last;
}

class TeamLineup {
  final String teamName;
  final String teamLogo;
  final String coachName;
  final String formation;
  final List<LineupPlayer> startXI;
  final List<LineupPlayer> substitutes;

  const TeamLineup({
    required this.teamName,
    required this.teamLogo,
    required this.coachName,
    required this.formation,
    required this.startXI,
    required this.substitutes,
  });

  factory TeamLineup.fromJson(Map<String, dynamic> json) {
    final startXIJson = json['startXI'] as List? ?? [];
    final subsJson = json['substitutes'] as List? ?? [];

    return TeamLineup(
      teamName: json['team']?['name'] ?? '',
      teamLogo: json['team']?['logo'] ?? '',
      coachName: json['coach']?['name'] ?? '',
      formation: json['formation'] ?? '',
      startXI: startXIJson
          .map((p) => LineupPlayer.fromJson(p['player'] ?? p))
          .toList(),
      substitutes: subsJson
          .map((p) => LineupPlayer.fromJson(p['player'] ?? p))
          .toList(),
    );
  }
}

class MatchLineups {
  final TeamLineup? home;
  final TeamLineup? away;

  const MatchLineups({this.home, this.away});

  bool get hasData => home != null || away != null;

  // api_service.fetchMatchLineups() döndürdüğü {'home': ..., 'away': ...} haritasından parse eder
  factory MatchLineups.fromMap(Map<String, dynamic> map) {
    return MatchLineups(
      home: map['home'] != null ? TeamLineup.fromJson(map['home']) : null,
      away: map['away'] != null ? TeamLineup.fromJson(map['away']) : null,
    );
  }
}
