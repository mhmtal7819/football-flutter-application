import pandas as pd
import xgboost as xgb
from sklearn.model_selection import train_test_split
from sklearn.metrics import accuracy_score, classification_report
import joblib

# 1. Gelişmiş Veri Setini Yükleme
print("Gelişmiş veri seti yükleniyor...")
df = pd.read_csv("worldcup_advanced_dataset.csv")

# 2. Özellikler (X) ve Hedef Değişken (y) Ayırımı
# Artık golleri değil, oyun kimliğini belirleyen istatistikleri kullanıyoruz!
features = [
    "team_a_xG", "team_a_shots", "team_a_corners", "team_a_possession",
    "team_b_xG", "team_b_shots", "team_b_corners", "team_b_possession"
]

X = df[features]
y = df['target_home_win']

# 3. Train/Test Bölünmesi (%80 Eğitim, %20 Test)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

print(f"Eğitim verisi: {len(X_train)} maç, Test verisi: {len(X_test)} maç.")

# 4. XGBoost Modelini Tanımlama ve Eğitme
# Veri setimiz (64 maç) makine öğrenimi için oldukça küçük olduğundan, 
# modeli ezberlemekten (overfitting) korumak için hiperparametreleri sıkılaştırıyoruz.
model = xgb.XGBClassifier(
    use_label_encoder=False,
    eval_metric='logloss',
    learning_rate=0.05,   # Daha yavaş ve sindirerek öğrenme
    max_depth=4,          # Ağaç derinliğini biraz artırdık çünkü özellik sayımız arttı
    n_estimators=100,
    subsample=0.8         # Her ağaçta verinin %80'ini kullanarak genelleme yeteneğini artırma
)

print("Gelişmiş XGBoost modeli eğitiliyor...")
model.fit(X_train, y_train)

# 5. Tahmin ve Değerlendirme
predictions = model.predict(X_test)
accuracy = accuracy_score(y_test, predictions)

print(f"\n✅ Model Başarısı (Accuracy): %{accuracy * 100:.2f}")
print("\n📊 Detaylı Sınıflandırma Raporu:")
print(classification_report(y_test, predictions))

# 6. Modeli FastAPI İçin Kaydetme
model_filename = "worldcup_xgboost_advanced_model.pkl"
joblib.dump(model, model_filename)
print(f"\nModel '{model_filename}' adıyla başarıyla kaydedildi!")