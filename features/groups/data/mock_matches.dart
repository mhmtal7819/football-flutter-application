// Gerçek API maç verisi gelene kadar kullanılacak örnek maçlar
import '../models/match_model.dart';

Match _m(int id, String home, String away, String round,
    {int? hGoals, int? aGoals, bool finished = false}) {
  return Match(
    id: id,
    date: DateTime(2026, 6, 11 + (id % 20), 18 + (id % 3)),
    statusShort: finished ? 'FT' : 'NS',
    home: MatchTeam(
        name: home, logo: '', goals: hGoals, isWinner: hGoals != null && aGoals != null ? hGoals > aGoals : null),
    away: MatchTeam(
        name: away, logo: '', goals: aGoals, isWinner: hGoals != null && aGoals != null ? aGoals > hGoals : null),
    round: round,
  );
}

const _r1 = 'Grup Aşaması - 1. Hafta';
const _r2 = 'Grup Aşaması - 2. Hafta';
const _r3 = 'Grup Aşaması - 3. Hafta';

final Map<String, List<Match>> mockMatchesByGroup = {
  'A': [
    _m(1001, 'Meksika', 'Güney Afrika', _r1, hGoals: 2, aGoals: 0, finished: true),
    _m(1002, 'Güney Kore', 'Çekya', _r1, hGoals: 1, aGoals: 1, finished: true),
    _m(1003, 'Meksika', 'Güney Kore', _r2),
    _m(1004, 'Çekya', 'Güney Afrika', _r2),
    _m(1005, 'Meksika', 'Çekya', _r3),
    _m(1006, 'Güney Afrika', 'Güney Kore', _r3),
  ],
  'B': [
    _m(1011, 'Kanada', 'Bosna-Hersek', _r1, hGoals: 1, aGoals: 0, finished: true),
    _m(1012, 'Katar', 'İsviçre', _r1, hGoals: 0, aGoals: 3, finished: true),
    _m(1013, 'Kanada', 'Katar', _r2),
    _m(1014, 'İsviçre', 'Bosna-Hersek', _r2),
    _m(1015, 'Kanada', 'İsviçre', _r3),
    _m(1016, 'Bosna-Hersek', 'Katar', _r3),
  ],
  'C': [
    _m(1021, 'Brezilya', 'İskoçya', _r1, hGoals: 4, aGoals: 0, finished: true),
    _m(1022, 'Fas', 'Haiti', _r1, hGoals: 2, aGoals: 1, finished: true),
    _m(1023, 'Brezilya', 'Fas', _r2),
    _m(1024, 'İskoçya', 'Haiti', _r2),
    _m(1025, 'Brezilya', 'Haiti', _r3),
    _m(1026, 'Fas', 'İskoçya', _r3),
  ],
  'D': [
    _m(1031, 'ABD', 'Türkiye', _r1, hGoals: 1, aGoals: 2, finished: true),
    _m(1032, 'Paraguay', 'Avustralya', _r1, hGoals: 0, aGoals: 1, finished: true),
    _m(1033, 'ABD', 'Paraguay', _r2),
    _m(1034, 'Türkiye', 'Avustralya', _r2),
    _m(1035, 'ABD', 'Avustralya', _r3),
    _m(1036, 'Türkiye', 'Paraguay', _r3),
  ],
  'E': [
    _m(1041, 'Almanya', 'Curaçao', _r1, hGoals: 5, aGoals: 0, finished: true),
    _m(1042, 'Fildişi Sahili', 'Ekvador', _r1, hGoals: 1, aGoals: 1, finished: true),
    _m(1043, 'Almanya', 'Fildişi Sahili', _r2),
    _m(1044, 'Ekvador', 'Curaçao', _r2),
    _m(1045, 'Almanya', 'Ekvador', _r3),
    _m(1046, 'Curaçao', 'Fildişi Sahili', _r3),
  ],
  'F': [
    _m(1051, 'Hollanda', 'Japonya', _r1, hGoals: 2, aGoals: 1, finished: true),
    _m(1052, 'İsveç', 'Tunus', _r1, hGoals: 1, aGoals: 0, finished: true),
    _m(1053, 'Hollanda', 'İsveç', _r2),
    _m(1054, 'Japonya', 'Tunus', _r2),
    _m(1055, 'Hollanda', 'Tunus', _r3),
    _m(1056, 'Japonya', 'İsveç', _r3),
  ],
  'G': [
    _m(1061, 'Belçika', 'İran', _r1, hGoals: 2, aGoals: 0, finished: true),
    _m(1062, 'Mısır', 'Yeni Zelanda', _r1, hGoals: 3, aGoals: 1, finished: true),
    _m(1063, 'Belçika', 'Mısır', _r2),
    _m(1064, 'İran', 'Yeni Zelanda', _r2),
    _m(1065, 'Belçika', 'Yeni Zelanda', _r3),
    _m(1066, 'Mısır', 'İran', _r3),
  ],
  'H': [
    _m(1071, 'İspanya', 'S. Arabistan', _r1, hGoals: 3, aGoals: 1, finished: true),
    _m(1072, 'Uruguay', 'Yeşil Burun A.', _r1, hGoals: 2, aGoals: 0, finished: true),
    _m(1073, 'İspanya', 'Uruguay', _r2),
    _m(1074, 'S. Arabistan', 'Yeşil Burun A.', _r2),
    _m(1075, 'İspanya', 'Yeşil Burun A.', _r3),
    _m(1076, 'Uruguay', 'S. Arabistan', _r3),
  ],
  'I': [
    _m(1081, 'Fransa', 'Irak', _r1, hGoals: 4, aGoals: 1, finished: true),
    _m(1082, 'Senegal', 'Norveç', _r1, hGoals: 1, aGoals: 1, finished: true),
    _m(1083, 'Fransa', 'Senegal', _r2),
    _m(1084, 'Norveç', 'Irak', _r2),
    _m(1085, 'Fransa', 'Norveç', _r3),
    _m(1086, 'Senegal', 'Irak', _r3),
  ],
  'J': [
    _m(1091, 'Arjantin', 'Cezayir', _r1, hGoals: 2, aGoals: 0, finished: true),
    _m(1092, 'Avusturya', 'Ürdün', _r1, hGoals: 1, aGoals: 1, finished: true),
    _m(1093, 'Arjantin', 'Avusturya', _r2),
    _m(1094, 'Cezayir', 'Ürdün', _r2),
    _m(1095, 'Arjantin', 'Ürdün', _r3),
    _m(1096, 'Avusturya', 'Cezayir', _r3),
  ],
  'K': [
    _m(1101, 'Portekiz', 'Özbekistan', _r1, hGoals: 3, aGoals: 0, finished: true),
    _m(1102, 'Kolombiya', 'Kongo DC', _r1, hGoals: 2, aGoals: 1, finished: true),
    _m(1103, 'Portekiz', 'Kolombiya', _r2),
    _m(1104, 'Özbekistan', 'Kongo DC', _r2),
    _m(1105, 'Portekiz', 'Kongo DC', _r3),
    _m(1106, 'Kolombiya', 'Özbekistan', _r3),
  ],
  'L': [
    _m(1111, 'İngiltere', 'Panama', _r1, hGoals: 3, aGoals: 0, finished: true),
    _m(1112, 'Hırvatistan', 'Gana', _r1, hGoals: 1, aGoals: 1, finished: true),
    _m(1113, 'İngiltere', 'Hırvatistan', _r2),
    _m(1114, 'Panama', 'Gana', _r2),
    _m(1115, 'İngiltere', 'Gana', _r3),
    _m(1116, 'Panama', 'Hırvatistan', _r3),
  ],
};
