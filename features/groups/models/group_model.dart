class Team {
  final int id;
  final String name;
  final String flag;
  final int played;
  final int won;
  final int drawn;
  final int lost;
  final int goalsFor;
  final int goalsAgainst;

  const Team({
    this.id = 0,
    required this.name,
    required this.flag,
    this.played = 0,
    this.won = 0,
    this.drawn = 0,
    this.lost = 0,
    this.goalsFor = 0,
    this.goalsAgainst = 0,
  });

  int get goalDiff => goalsFor - goalsAgainst;
  int get points => won * 3 + drawn;

  // API'den gelen JSON verisini Dart objesine dönüştüren metod
  factory Team.fromJson(Map<String, dynamic> json) {
    final allStats = json['all'] ?? {};
    final goals = allStats['goals'] ?? {};

    return Team(
      id: json['team']['id'] ?? 0,
      name: json['team']['name'] ?? 'Bilinmiyor',
      flag: json['team']['logo'] ?? '',
      played: allStats['played'] ?? 0,
      won: allStats['win'] ?? 0,
      drawn: allStats['draw'] ?? 0,
      lost: allStats['lose'] ?? 0,
      goalsFor: goals['for'] ?? 0,
      goalsAgainst: goals['against'] ?? 0,
    );
  }
}

class Group {
  final String name;
  final List<Team> teams;

  const Group({required this.name, required this.teams});

  List<Team> get sortedTeams => List<Team>.from(teams)
    ..sort((a, b) {
      if (b.points != a.points) return b.points.compareTo(a.points);
      if (b.goalDiff != a.goalDiff) return b.goalDiff.compareTo(a.goalDiff);
      return b.goalsFor.compareTo(a.goalsFor);
    });

  // API'den gelen Grup JSON verisini parse eden metod
  factory Group.fromJson(Map<String, dynamic> json) {
    var teamList = json['teams'] as List? ?? [];
    return Group(
      name: json['group_letter'] ?? '',
      teams: teamList.map((teamJson) => Team.fromJson(teamJson)).toList(),
    );
  }
}