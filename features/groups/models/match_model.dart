// Maç ve takım bilgilerini tutan modeller

class MatchTeam {
  final int id;
  final String name;
  final String logo;
  final int? goals;
  final bool? isWinner;

  const MatchTeam({
    this.id = 0,
    required this.name,
    required this.logo,
    this.goals,
    this.isWinner,
  });

  factory MatchTeam.fromJson(Map<String, dynamic> json, int? goals, bool? winner) {
    return MatchTeam(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      logo: json['logo'] ?? '',
      goals: goals,
      isWinner: winner,
    );
  }
}

class Match {
  final int id;
  final DateTime date;
  final String statusShort; // NS, 1H, HT, 2H, FT, AET, PEN
  final int? elapsed;
  final MatchTeam home;
  final MatchTeam away;
  final String round;

  const Match({
    required this.id,
    required this.date,
    required this.statusShort,
    this.elapsed,
    required this.home,
    required this.away,
    required this.round,
  });

  bool get isFinished => ['FT', 'AET', 'PEN'].contains(statusShort);
  bool get isLive => ['1H', '2H', 'HT', 'ET', 'BT', 'LIVE'].contains(statusShort);

  factory Match.fromJson(Map<String, dynamic> json) {
    final fixture = json['fixture'] as Map<String, dynamic>;
    final status = fixture['status'] as Map<String, dynamic>;
    final teams = json['teams'] as Map<String, dynamic>;
    final goals = json['goals'] as Map<String, dynamic>;
    final league = json['league'] as Map<String, dynamic>;

    return Match(
      id: fixture['id'] ?? 0,
      date: DateTime.tryParse(fixture['date'] ?? '') ?? DateTime.now(),
      statusShort: status['short'] ?? 'NS',
      elapsed: status['elapsed'],
      home: MatchTeam.fromJson(teams['home'], goals['home'], teams['home']['winner']),
      away: MatchTeam.fromJson(teams['away'], goals['away'], teams['away']['winner']),
      round: league['round'] ?? '',
    );
  }
}
