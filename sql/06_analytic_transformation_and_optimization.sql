-- ============================================================================
-- TAHAP 6: TRANSFORMASI ANALITIK, AGREGASI, DAN OPTIMASI QUERY (BIGQUERY)
-- Dataset: projekuasbigdata.amazon_reviews
-- ============================================================================
--  tabel referensi kalender (dim_calendar)
CREATE OR REPLACE TABLE `projekuasbigdata.amazon_reviews.dim_calendar` AS
SELECT
  tgl AS review_date,
  EXTRACT(YEAR FROM tgl) AS review_year,
  EXTRACT(QUARTER FROM tgl) AS review_quarter,
  CONCAT('Q', CAST(EXTRACT(QUARTER FROM tgl) AS STRING)) AS quarter_label,
  EXTRACT(MONTH FROM tgl) AS review_month,
  FORMAT_DATE('%B', tgl) AS month_name,
  FORMAT_DATE('%Y-%m', tgl) AS year_month,
  FORMAT_DATE('%A', tgl) AS day_of_week,
  CASE
    WHEN EXTRACT(DAYOFWEEK FROM tgl) IN (1, 7) THEN 'Akhir Pekan (Weekend)'
    ELSE 'Hari Kerja (Weekday)'
  END AS day_type
FROM UNNEST(GENERATE_DATE_ARRAY('1999-01-01', '2013-12-31', INTERVAL 1 DAY)) AS tgl;

-- tabel analitik utama (reviews_analytics) dengan Integer Range Partitioning & Clustering
CREATE TABLE `projekuasbigdata.amazon_reviews.reviews_analytics`
PARTITION BY RANGE_BUCKET(review_year, GENERATE_ARRAY(1999, 2014, 1))
CLUSTER BY ProductId, sentiment_category AS
SELECT
  c.ProductId,
  c.UserId,
  c.Score,
  c.HelpfulnessNumerator,
  c.HelpfulnessDenominator,
  c.Summary,
  c.Text,
  c.Time AS unix_timestamp,
  DATE(TIMESTAMP_SECONDS(c.Time)) AS review_date,
  EXTRACT(YEAR FROM TIMESTAMP_SECONDS(c.Time)) AS review_year,
  cal.review_quarter,
  cal.quarter_label,
  cal.review_month,
  cal.month_name,
  cal.year_month,
  cal.day_of_week,
  cal.day_type,
  CASE
    WHEN c.Score >= 4 THEN 'Positif'
    WHEN c.Score = 3 THEN 'Netral'
    ELSE 'Negatif'
  END AS sentiment_category,
  CASE
    WHEN c.HelpfulnessDenominator > 0
      THEN ROUND(SAFE_DIVIDE(c.HelpfulnessNumerator, c.HelpfulnessDenominator), 4)
    ELSE 0.0
  END AS helpfulness_ratio,
  CASE
    WHEN c.HelpfulnessDenominator > 0 THEN 'Dinilai Pengguna'
    ELSE 'Belum Dinilai'
  END AS vote_status,
  CHAR_LENGTH(c.Text) AS text_char_length,
  ARRAY_LENGTH(SPLIT(TRIM(c.Text), ' ')) AS text_word_count,
  CASE
    WHEN ARRAY_LENGTH(SPLIT(TRIM(c.Text), ' ')) < 30 THEN 'Pendek (<30 kata)'
    WHEN ARRAY_LENGTH(SPLIT(TRIM(c.Text), ' ')) <= 100 THEN 'Sedang (30-100 kata)'
    ELSE 'Panjang (>100 kata)'
  END AS review_length_category
FROM `projekuasbigdata.amazon_reviews.reviews_clean` AS c
LEFT JOIN `projekuasbigdata.amazon_reviews.dim_calendar` AS cal
  ON DATE(TIMESTAMP_SECONDS(c.Time)) = cal.review_date;

-- tabel agregasi tren bulanan (agg_monthly_trends)
CREATE OR REPLACE TABLE `projekuasbigdata.amazon_reviews.agg_monthly_trends` AS
SELECT
  review_year,
  review_quarter,
  quarter_label,
  review_month,
  month_name,
  year_month,
  sentiment_category,
  COUNT(*) AS total_reviews,
  COUNT(DISTINCT ProductId) AS active_products,
  COUNT(DISTINCT UserId) AS active_reviewers,
  ROUND(AVG(Score), 3) AS avg_score,
  ROUND(AVG(helpfulness_ratio), 4) AS avg_helpfulness_ratio,
  ROUND(AVG(text_word_count), 1) AS avg_word_count
FROM `projekuasbigdata.amazon_reviews.reviews_analytics`
GROUP BY 1, 2, 3, 4, 5, 6, 7
ORDER BY year_month, sentiment_category;

-- tabel agregasi performa produk (agg_product_summary)
CREATE TABLE `projekuasbigdata.amazon_reviews.agg_product_summary` AS
SELECT
  ProductId,
  COUNT(*) AS total_reviews,
  ROUND(AVG(Score), 3) AS avg_score,
  SUM(CASE WHEN sentiment_category = 'Positif' THEN 1 ELSE 0 END) AS positive_reviews,
  SUM(CASE WHEN sentiment_category = 'Netral' THEN 1 ELSE 0 END) AS neutral_reviews,
  SUM(CASE WHEN sentiment_category = 'Negatif' THEN 1 ELSE 0 END) AS negative_reviews,
  ROUND(SUM(CASE WHEN sentiment_category = 'Positif' THEN 1 ELSE 0 END) / COUNT(*) * 100, 2) AS positive_rate_pct,
  ROUND(AVG(helpfulness_ratio), 4) AS avg_helpfulness_ratio,
  SUM(HelpfulnessNumerator) AS total_helpful_votes,
  SUM(HelpfulnessDenominator) AS total_votes,
  ROUND(AVG(text_word_count), 1) AS avg_word_count,
  MIN(review_date) AS first_review_date,
  MAX(review_date) AS last_review_date
FROM `projekuasbigdata.amazon_reviews.reviews_analytics`
GROUP BY ProductId;

-- pengujian efisiensi pemindaian query (Benchmarking 2012)
-- uji A: tanpa partisi (reviews_clean)
SELECT COUNT(*) AS jml, ROUND(AVG(Score), 3) AS rerata
FROM `projekuasbigdata.amazon_reviews.reviews_clean`
WHERE EXTRACT(YEAR FROM TIMESTAMP_SECONDS(Time)) = 2012;

-- uji B: dengan partisi integer tahun (reviews_analytics)
SELECT COUNT(*) AS jml, ROUND(AVG(Score), 3) AS rerata
FROM `projekuasbigdata.amazon_reviews.reviews_analytics`
WHERE review_year = 2012;
