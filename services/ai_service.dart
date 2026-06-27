import 'dart:convert';
import 'package:http/http.dart' as http;

// SHAP açıklaması modeli
class ShapExplanation {
  final String feature;
  final double shapValue;
  final String effect;

  ShapExplanation({
    required this.feature,
    required this.shapValue,
    required this.effect,
  });

  factory ShapExplanation.fromJson(Map<String, dynamic> json) {
    return ShapExplanation(
      feature: json['feature'] ?? 'Bilinmiyor',
      shapValue: (json['shap_value'] as num?)?.toDouble() ?? 0.0,
      effect: json['effect'] ?? 'Nötr',
    );
  }
}

// Takım istatistikleri modeli — backend'in home_stats / away_stats alanlarına karşılık gelir
class TeamMatchStats {
  final double xG;
  final double possession;
  final double shots;
  final double corners;
  final String playStyle;

  TeamMatchStats({
    required this.xG,
    required this.possession,
    required this.shots,
    required this.corners,
    required this.playStyle,
  });

  factory TeamMatchStats.fromJson(Map<String, dynamic> json) {
    return TeamMatchStats(
      xG: (json['xG'] as num?)?.toDouble() ?? 0.0,
      possession: (json['possession'] as num?)?.toDouble() ?? 0.0,
      shots: (json['shots'] as num?)?.toDouble() ?? 0.0,
      corners: (json['corners'] as num?)?.toDouble() ?? 0.0,
      playStyle: json['play_style'] ?? 'Dengeli',
    );
  }
}

// Gelişmiş tahmin sonucu modeli — /predict_advanced endpoint yanıtına tam uyumlu
class AdvancedPredictionResult {
  final String prediction;
  final double homeWinProbabilityPercent;
  final List<ShapExplanation> explanations;
  final TeamMatchStats? homeStats;
  final TeamMatchStats? awayStats;

  AdvancedPredictionResult({
    required this.prediction,
    required this.homeWinProbabilityPercent,
    required this.explanations,
    this.homeStats,
    this.awayStats,
  });

  factory AdvancedPredictionResult.fromJson(Map<String, dynamic> json) {
    final list = json['explanations'] as List? ?? [];
    return AdvancedPredictionResult(
      prediction: json['prediction'] ?? 'Belirsiz',
      homeWinProbabilityPercent:
          (json['home_win_probability_percent'] as num?)?.toDouble() ?? 0.0,
      explanations: list.map((i) => ShapExplanation.fromJson(i)).toList(),
      homeStats: json['home_stats'] != null
          ? TeamMatchStats.fromJson(json['home_stats'])
          : null,
      awayStats: json['away_stats'] != null
          ? TeamMatchStats.fromJson(json['away_stats'])
          : null,
    );
  }
}

// FastAPI tahmin servisi
class AiService {
  // Web (Chrome): 'http://127.0.0.1:8000'
  // Android Emülatör: 'http://10.0.2.2:8000'
  static const String baseUrl = 'http://127.0.0.1:8000';

  Future<AdvancedPredictionResult?> getAdvancedPrediction({
    required String homeTeam,
    required String awayTeam,
  }) async {
    try {
      // 2026 verileri henüz oluşmadığından takım güçlerine göre gerçekçi
      // ortalama xG/şut/korner/topla oynama değerleri kullanılıyor (Mock Features).
      // Gerçek senaryoda bu veriler API-Football'dan çekilip buraya verilecek.
      final Map<String, dynamic> advancedFeatures = {
        "team_a_xG": 1.8,
        "team_a_shots": 14.5,
        "team_a_corners": 6.2,
        "team_a_possession": 58.0,
        "team_b_xG": 1.2,
        "team_b_shots": 9.0,
        "team_b_corners": 4.1,
        "team_b_possession": 42.0,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/predict_advanced'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(advancedFeatures),
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return AdvancedPredictionResult.fromJson(data);
      }
      return null;
    } catch (e) {
      print('AI Servis Hatası: $e');
      return null;
    }
  }
}
