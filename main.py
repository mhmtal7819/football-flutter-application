from fastapi import FastAPI
from pydantic import BaseModel
import pandas as pd
import joblib
import shap
import uvicorn
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(title="Advanced World Cup 2026 AI Predictor")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"], # Tüm kaynaklardan gelen isteklere izin ver
    allow_credentials=True,
    allow_methods=["*"], # OPTIONS dahil tüm HTTP metotlarına izin ver
    allow_headers=["*"], # Tüm başlıklara izin ver
)
# 1. Eğitilmiş Modeli Belleğe Yükle
print("Model ve SHAP Explainer yükleniyor...")
try:
    # NOT: Bu modelin (XGBoost) yeni özelliklerle (xG, shots, corners) eğitilmiş olması gerekir!
    model = joblib.load("worldcup_xgboost_advanced_model.pkl") 
    explainer = shap.TreeExplainer(model)
    print("Yükleme Başarılı!")
except Exception as e:
    print(f"Model yüklenirken hata oluştu: {e}")

# 2. Gelişmiş Özellik Şeması (Oyun Kimliği Metrikleri)
class AdvancedMatchFeatures(BaseModel):
    team_a_xG: float         
    team_a_shots: float      
    team_a_corners: float    
    team_a_possession: float     

    team_b_xG: float
    team_b_shots: float
    team_b_corners: float
    team_b_possession: float

@app.post("/predict_advanced")
def predict_match_advanced(features: AdvancedMatchFeatures):
    # Gelen veriyi DataFrame'e çevir
    input_df = pd.DataFrame([features.dict()])
    
    # Model Tahmini
    probabilities = model.predict_proba(input_df)[0]
    home_win_prob = float(probabilities[1])
    
    # SHAP Değerlerini Hesaplama
    shap_values = explainer.shap_values(input_df)
    
    explanations = []
    feature_names = input_df.columns
    
    # DÜZELTİLDİ: Çeviriler de yeni isimlere göre güncellendi
    feature_translations = {
        "team_a_xG": "Ev Sahibi Beklenen Gol (xG)",
        "team_a_shots": "Ev Sahibi Şut Hacmi",
        "team_a_corners": "Ev Sahibi Korner Üretkenliği",
        "team_a_possession": "Ev Sahibi Top Hakimiyeti",
        "team_b_xG": "Deplasman Beklenen Gol (xG)",
        "team_b_shots": "Deplasman Şut Hacmi",
        "team_b_corners": "Deplasman Korner Üretkenliği",
        "team_b_possession": "Deplasman Top Hakimiyeti"
    }

    for i, f_name in enumerate(feature_names):
        impact = float(shap_values[0][i])
        
        # Sadece modeli anlamlı ölçüde etkileyen özellikleri listele
        if abs(impact) > 0.01: 
            if impact > 0:
                effect_desc = "Ev sahibinin kazanma ihtimalini artırdı."
            else:
                effect_desc = "Deplasman takımına avantaj sağladı."
                
            explanations.append({
                "feature": feature_translations.get(f_name, f_name),
                "shap_value": round(impact, 3),
                "effect": effect_desc
            })

    # OYUN KİMLİĞİ VE İSTATİSTİKLERİ DE GÖNDERİYORUZ (Flutter'daki PreMatchAnalysisWidget için)
    def determine_play_style(possession, xG, shots):
        if possession > 55 and xG > 1.5:
            return "Dominant / Hücumcu"
        elif possession < 45 and shots > 10:
            return "Kontratak / Geçiş Oyunu"
        elif possession > 50 and shots < 8:
            return "Kısır / Pas Oyunu"
        elif possession < 40 and xG < 1.0:
            return "Katı Savunma"
        return "Dengeli"

    home_stats = {
        "xG": features.team_a_xG,
        "possession": features.team_a_possession,
        "shots": features.team_a_shots,
        "corners": features.team_a_corners,
        "play_style": determine_play_style(features.team_a_possession, features.team_a_xG, features.team_a_shots)
    }

    away_stats = {
        "xG": features.team_b_xG,
        "possession": features.team_b_possession,
        "shots": features.team_b_shots,
        "corners": features.team_b_corners,
        "play_style": determine_play_style(features.team_b_possession, features.team_b_xG, features.team_b_shots)
    }

    return {
        "prediction": "Ev Sahibi Kazanır" if home_win_prob > 0.5 else "Deplasman Kazanır veya Beraberlik",
        "home_win_probability_percent": round(home_win_prob * 100, 2),
        "explanations": explanations,
        "home_stats": home_stats, # Flutter'ın beklediği yeni alanlar
        "away_stats": away_stats  # Flutter'ın beklediği yeni alanlar
    }