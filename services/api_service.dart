import 'dart:convert';
import 'package:http/http.dart' as http;
import '../features/groups/models/group_model.dart';
import '../features/groups/models/match_model.dart';

class ApiService {
  // Football-Data.org API Anahtarın
  static const String apiKey = 'ab0521014ae14f0eb8b3e839df0daee2';
  
  static const String baseUrl = 'https://api.football-data.org/v4';
  
  static const Map<String, String> apiHeaders = {
    'X-Auth-Token': apiKey,
    // Bazı durumlarda Football-Data JSON formatını açıkça istemek gerekir
    'Accept': 'application/json', 
  };

  // ----------------------------------------------------------------
  // 1. GRUPLARI ÇEKME
  // ----------------------------------------------------------------
  Future<List<Group>> fetchGroups() async {
    try {
      // Proxy + BaseURL birleşimi
      final String url = '$baseUrl/competitions/WC/standings';
      
      final response = await http.get(
        Uri.parse(url),
        headers: apiHeaders,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> standings = data['standings'] ?? [];

        if (standings.isEmpty) {
          throw Exception('Sunucudan grup verisi boş döndü.');
        }
        
        List<Group> parsedGroups = [];

        for (var groupData in standings) {
          if (groupData['type'] == 'TOTAL') {
            // API "GROUP_A" veya "Group A" formatında dönebilir — her ikisini de yakala
            String groupNameFull = groupData['group'] ?? '';
            String groupLetter = groupNameFull.split(RegExp(r'[_ ]')).last;

            List<Team> teams = (groupData['table'] as List).map((t) {
              return Team(
                id: t['team']['id'] ?? 0,
                name: t['team']['name'] ?? 'Bilinmiyor',
                flag: t['team']['crest'] ?? '', 
                played: t['playedGames'] ?? 0,
                won: t['won'] ?? 0,
                drawn: t['draw'] ?? 0,
                lost: t['lost'] ?? 0,
                goalsFor: t['goalsFor'] ?? 0,
                goalsAgainst: t['goalsAgainst'] ?? 0,
              );
            }).toList();

            parsedGroups.add(Group(name: groupLetter, teams: teams));
          }
        }
        return parsedGroups;
      } else {
        print('🚨 403 HATA DETAYI: ${response.body}');
        throw Exception('API 403 Hatası Detayı: ${response.body}');
      }
    } catch (e) {
      print('Grup Çekme Hatası Detayı: $e');
      throw Exception('Gruplar çekilemedi: $e');
    }
  }

  // ----------------------------------------------------------------
  // 2. BELİRLİ BİR GRUBUN MAÇLARINI ÇEKME
  // ----------------------------------------------------------------
  Future<List<Match>> fetchGroupMatches(Group group) async {
    try {
      final String url = '$baseUrl/competitions/WC/matches';
      final response = await http.get(
        Uri.parse(url),
        headers: apiHeaders,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> matchesData = data['matches'] ?? [];

        // Gruptaki takımların isimleri
        final teamNames = group.teams.map((t) => t.name).toList();

        final result = matchesData
          .where((m) {
            final stage = m['stage']?.toString() ?? '';
            // Sadece grup aşaması
            if (stage != 'GROUP_STAGE') return false;

            final homeTeamName = m['homeTeam']?['name'];
            final awayTeamName = m['awayTeam']?['name'];
            
            // Eğer maç bu gruptaki takımlardan birini içeriyorsa listeye ekle
            return teamNames.contains(homeTeamName) || teamNames.contains(awayTeamName);
          })
          .map((m) => _parseFootballDataMatch(m)) // Yardımcı fonksiyonla parse ediyoruz
          .toList();

        return result;
      }
      throw Exception('API Hatası: Sunucu ${response.statusCode} kodu döndürdü.');
    } catch (e) {
      print('Maç Çekme Hatası: $e');
      throw Exception('Maçlar çekilemedi: $e');
    }
  }

  // ----------------------------------------------------------------
  // 3. ELEME AŞAMASI (KNOCKOUT) ÇEKME
  // ----------------------------------------------------------------
  static const _knockoutStageNames = {
    'LAST_16': 'Son 16',
    'QUARTER_FINALS': 'Çeyrek Final',
    'SEMI_FINALS': 'Yarı Final',
    'THIRD_PLACE': '3. lük Maçı',
    'FINAL': 'Final',
  };

  Future<Map<String, List<Match>>> fetchKnockoutRounds() async {
    try {
      final String url = '$baseUrl/competitions/WC/matches';
      
      final response = await http.get(
        Uri.parse(url),
        headers: apiHeaders,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final matchesData = data['matches'] as List? ?? [];

        final Map<String, List<Match>> rounds = {};

        for (final m in matchesData) {
          final stage = m['stage']?.toString() ?? '';
          if (stage == 'GROUP_STAGE') continue;

          final turkishRound = _knockoutStageNames[stage];
          if (turkishRound == null) continue;

          try {
             rounds.putIfAbsent(turkishRound, () => []).add(_parseFootballDataMatch(m));
          } catch (_) {}
        }
        return rounds;
      }
      throw Exception('API Hatası: Sunucu ${response.statusCode} kodu döndürdü.');
    } catch (e) {
      print('Eleme Çekme Hatası: $e');
      throw Exception('Eleme turları çekilemedi: $e');
    }
  }

  // ----------------------------------------------------------------
  // YARDIMCI METOT: Football-Data JSON'ını Match objesine çevirir
  // ----------------------------------------------------------------
  Match _parseFootballDataMatch(Map<String, dynamic> m) {
    // Skor belirleme (Önce normal süre, sonra uzatma/penaltı)
    final score = m['score'] ?? {};
    final fullTime = score['fullTime'] ?? {};
    final penalties = score['penalties'] ?? {};
    
    int? homeGoals = fullTime['home'];
    int? awayGoals = fullTime['away'];
    
    // Eğer penaltılara gidildiyse penaltı skorunu baz alabiliriz (veya birleştirebiliriz)
    if (penalties['home'] != null) {
      homeGoals = penalties['home'];
      awayGoals = penalties['away'];
    }

    final homeWinner = score['winner'] == 'HOME_TEAM';
    final awayWinner = score['winner'] == 'AWAY_TEAM';

    // Durum kısaltmaları (Match modelinle uyumlu olması için)
    String statusShort = 'NS';
    if (m['status'] == 'FINISHED') statusShort = 'FT';
    if (m['status'] == 'IN_PLAY') statusShort = 'LIVE';
    if (m['status'] == 'PAUSED') statusShort = 'HT';

    return Match(
      id: m['id'] ?? 0,
      date: DateTime.tryParse(m['utcDate'] ?? '') ?? DateTime.now(),
      statusShort: statusShort,
      round: m['stage'] ?? '',
      home: MatchTeam(
        id: m['homeTeam']['id'] ?? 0,
        name: m['homeTeam']['name'] ?? 'Bilinmiyor',
        logo: m['homeTeam']['crest'] ?? '',
        goals: homeGoals,
        isWinner: homeWinner,
      ),
      away: MatchTeam(
        id: m['awayTeam']['id'] ?? 0,
        name: m['awayTeam']['name'] ?? 'Bilinmiyor',
        logo: m['awayTeam']['crest'] ?? '',
        goals: awayGoals,
        isWinner: awayWinner,
      ),
    );
  }

  // ----------------------------------------------------------------
  // 4. MAÇ OLAYLARI — gol, kart, değişiklik → dakikaya göre sıralı liste
  // ----------------------------------------------------------------
  Future<List<Map<String, dynamic>>> fetchMatchEvents(int matchId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/matches/$matchId'),
        headers: apiHeaders,
      );
      if (response.statusCode != 200) return [];

      final data = json.decode(response.body);
      final homeId = data['homeTeam']?['id'];
      final List<Map<String, dynamic>> events = [];

      for (final g in data['goals'] as List? ?? []) {
        final rawType = g['type'] as String? ?? '';
        events.add({
          'minute': g['minute'] ?? 0,
          'type': rawType == 'OWN_GOAL' ? 'OWN_GOAL'
                : rawType == 'PENALTY'  ? 'PENALTY'
                : 'GOAL',
          'player': g['scorer']?['name'] ?? '',
          'second': g['assist']?['name'],
          'isHome': g['team']?['id'] == homeId,
        });
      }

      for (final b in data['bookings'] as List? ?? []) {
        events.add({
          'minute': b['minute'] ?? 0,
          'type': b['card'] == 'RED' ? 'RED_CARD' : 'YELLOW_CARD',
          'player': b['player']?['name'] ?? '',
          'second': null,
          'isHome': b['team']?['id'] == homeId,
        });
      }

      for (final s in data['substitutions'] as List? ?? []) {
        events.add({
          'minute': s['minute'] ?? 0,
          'type': 'SUBSTITUTION',
          'player': s['playerIn']?['name']  ?? '',
          'second': s['playerOut']?['name'],
          'isHome': s['team']?['id'] == homeId,
        });
      }

      events.sort((a, b) => (a['minute'] as int).compareTo(b['minute'] as int));
      return events;
    } catch (e) {
      print('Olaylar Hatası: $e');
      return [];
    }
  }

  // ----------------------------------------------------------------
  // 5. MAÇ İSTATİSTİKLERİ — gol, kart, değişiklik olaylarından üretilir
  // ----------------------------------------------------------------
  Future<Map<String, dynamic>> fetchMatchStatistics(int matchId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/matches/$matchId'),
        headers: apiHeaders,
      );
      if (response.statusCode != 200) return {};

      final data = json.decode(response.body);
      final homeId = data['homeTeam']?['id'];

      final bookings = data['bookings'] as List? ?? [];
      final substitutions = data['substitutions'] as List? ?? [];

      int homeYellow = 0, awayYellow = 0;
      int homeRed = 0, awayRed = 0;
      int homeSubs = 0, awaySubs = 0;

      for (final b in bookings) {
        final isHome = b['team']?['id'] == homeId;
        final card = b['card'] as String? ?? '';
        if (card == 'YELLOW') { isHome ? homeYellow++ : awayYellow++; }
        if (card == 'RED')    { isHome ? homeRed++    : awayRed++;    }
      }
      for (final s in substitutions) {
        s['team']?['id'] == homeId ? homeSubs++ : awaySubs++;
      }

      return {
        'home': [
          {'type': 'Yellow Cards',   'value': homeYellow},
          {'type': 'Red Cards',      'value': homeRed},
          {'type': 'Substitutions',  'value': homeSubs},
        ],
        'away': [
          {'type': 'Yellow Cards',   'value': awayYellow},
          {'type': 'Red Cards',      'value': awayRed},
          {'type': 'Substitutions',  'value': awaySubs},
        ],
      };
    } catch (e) {
      print('İstatistik Hatası: $e');
      return {};
    }
  }

  // ----------------------------------------------------------------
  // 5. MAÇ KADROSU — lineup + bench + coach → mevcut modele dönüştürülür
  // ----------------------------------------------------------------
  Future<Map<String, dynamic>> fetchMatchLineups(int matchId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/matches/$matchId'),
        headers: apiHeaders,
      );
      if (response.statusCode != 200) return {};

      final data = json.decode(response.body);
      final homeData = data['homeTeam'] as Map<String, dynamic>?;
      final awayData = data['awayTeam']  as Map<String, dynamic>?;

      final homeLineup = homeData?['lineup'] as List? ?? [];
      final awayLineup = awayData?['lineup']  as List? ?? [];
      if (homeLineup.isEmpty && awayLineup.isEmpty) return {};

      return {
        'home': homeData != null ? _buildLineupMap(homeData) : null,
        'away': awayData  != null ? _buildLineupMap(awayData)  : null,
      };
    } catch (e) {
      print('Kadro Hatası: $e');
      return {};
    }
  }

  // Football-data.org takım verisini TeamLineup.fromJson'un beklediği formata çevirir
  Map<String, dynamic> _buildLineupMap(Map<String, dynamic> teamData) {
    const posToRow  = {'Goalkeeper': 1, 'Defender': 2, 'Midfielder': 3, 'Attacker': 4};
    const posToCode = {'Goalkeeper': 'G', 'Defender': 'D', 'Midfielder': 'M', 'Attacker': 'F'};

    final lineupList = teamData['lineup'] as List? ?? [];
    final benchList  = teamData['bench']  as List? ?? [];

    // Satır başına oyuncuları grupla (sütun ataması için)
    final rowGroups = <int, List<dynamic>>{};
    for (final p in lineupList) {
      final row = posToRow[p['position']] ?? 3;
      rowGroups.putIfAbsent(row, () => []).add(p);
    }

    // Formasyon stringi: "4-3-3" vb.
    final def = rowGroups[2]?.length ?? 0;
    final mid = rowGroups[3]?.length ?? 0;
    final att = rowGroups[4]?.length ?? 0;
    final formation = (def > 0 || mid > 0 || att > 0) ? '$def-$mid-$att' : '';

    // İlk 11'i grid verisiyle birlikte oluştur
    final startXI = lineupList.map((p) {
      final row = posToRow[p['position']] ?? 3;
      final col = (rowGroups[row]?.indexOf(p) ?? 0) + 1;
      return {
        'player': {
          'id':     p['id']          ?? 0,
          'name':   p['name']        ?? '',
          'number': p['shirtNumber'] ?? 0,
          'pos':    posToCode[p['position']] ?? 'M',
          'grid':   '$row:$col',
        }
      };
    }).toList();

    // Yedekleri oluştur (grid yok)
    final subs = benchList.map((p) => {
      'player': {
        'id':     p['id']          ?? 0,
        'name':   p['name']        ?? '',
        'number': p['shirtNumber'] ?? 0,
        'pos':    posToCode[p['position']] ?? 'M',
        'grid':   null,
      }
    }).toList();

    final coach = teamData['coach'] as Map<String, dynamic>?;
    return {
      'team':        {'name': teamData['name'] ?? '', 'logo': teamData['crest'] ?? ''},
      'coach':       {'name': coach?['name'] ?? ''},
      'formation':   formation,
      'startXI':     startXI,
      'substitutes': subs,
    };
  }

  Future<Map<String, dynamic>> fetchTeamStatistics(int teamId) async => {};
}