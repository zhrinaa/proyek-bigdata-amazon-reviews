-- ============================================================================
--  TAHAP 7: IN-DATABASE MACHINE LEARNING (BIGQUERY ML - LOGISTIC REGRESSION)
-- Proyek : Analisis Sentimen & Pola Ulasan Amazon Fine Food Reviews
-- Dataset: projekuasbigdata.amazon_reviews
-- ============================================================================
-- train model Logistic Regression di BigQuery ML
CREATE OR REPLACE MODEL `projekuasbigdata.amazon_reviews.model_sentiment_logreg`
OPTIONS(
  model_type = 'LOGISTIC_REG',
  input_label_cols = ['is_positive'],
  data_split_method = 'RANDOM',
  data_split_eval_fraction = 0.2
) AS
SELECT
  IF(sentiment_category = 'Positif', 1, 0) AS is_positive,
  text_word_count,
  helpfulness_ratio,
  HelpfulnessNumerator,
  HelpfulnessDenominator,
  day_type
FROM `projekuasbigdata.amazon_reviews.reviews_analytics`
WHERE review_year = 2012;

-- evaluasi performa model pada data uji (20%)
SELECT
  ROUND(precision, 4) AS precision,
  ROUND(recall, 4) AS recall,
  ROUND(accuracy, 4) AS accuracy,
  ROUND(f1_score, 4) AS f1_score,
  ROUND(roc_auc, 4) AS roc_auc
FROM ML.EVALUATE(MODEL `projekuasbigdata.amazon_reviews.model_sentiment_logreg`);

-- melihat bobot pengaruh fitur (Feature Weights)
SELECT
  processed_input AS fitur,
  ROUND(weight, 4) AS bobot
FROM ML.WEIGHTS(MODEL `projekuasbigdata.amazon_reviews.model_sentiment_logreg`)
ORDER BY ABS(weight) DESC;
