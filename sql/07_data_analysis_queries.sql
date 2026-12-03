-- =============================================================================
-- TAHAP 7: ANALISIS DATA & BIGQUERY ML
-- Proyek : Analisis Sentimen & Pola Ulasan Amazon Fine Food Reviews
-- Dataset: projekuasbigdata.amazon_reviews
-- =============================================================================

-- A1 (Deskriptif): distribusi kategori sentimen & skor ulasan 
SELECT
  sentiment_category,
  COUNT(*) AS jumlah_ulasan,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS persentase_ulasan,
  ROUND(AVG(Score), 3) AS rata_rata_skor
FROM `projekuasbigdata.amazon_reviews.reviews_analytics`
GROUP BY sentiment_category
ORDER BY jumlah_ulasan DESC;

-- A2 (Deskriptif): tren Pertumbuhan volume ulasan & avg skor per tahun
SELECT
  review_year,
  SUM(total_reviews) AS total_ulasan,
  SUM(active_products) AS akumulasi_produk_bulanan,
  ROUND(SUM(avg_score * total_reviews) / SUM(total_reviews), 3) AS rata_rata_skor
FROM `projekuasbigdata.amazon_reviews.agg_monthly_trends`
GROUP BY review_year
ORDER BY review_year ASC;

-- A3 (Deskriptif): 10 produk dengan volume ulasan terbanyak
SELECT
  ProductId,
  total_reviews,
  avg_score,
  positive_rate_pct,
  total_helpful_votes
FROM `projekuasbigdata.amazon_reviews.agg_product_summary`
ORDER BY total_reviews DESC
LIMIT 10;

-- A4 (Deskriptif): sebaran aktivitas ulasan berdasarkan tipe hari (Weekday vs Weekend)
SELECT
  day_type,
  COUNT(*) AS jumlah_ulasan,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS persentase,
  ROUND(AVG(Score), 3) AS rata_rata_skor,
  ROUND(AVG(text_word_count), 1) AS rata_rata_kata
FROM `projekuasbigdata.amazon_reviews.reviews_analytics`
GROUP BY day_type
ORDER BY jumlah_ulasan DESC;

-- A5 (Diagnostik): hubungan panjang ulasan dengan kategori sentimen & skor
SELECT
  review_length_category,
  COUNT(*) AS jumlah_ulasan,
  ROUND(AVG(Score), 3) AS rata_rata_skor,
  ROUND(SUM(CASE WHEN sentiment_category = 'Negatif' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS persen_negatif,
  ROUND(AVG(helpfulness_ratio), 4) AS rata_rata_helpfulness
FROM `projekuasbigdata.amazon_reviews.reviews_analytics`
GROUP BY review_length_category
ORDER BY rata_rata_skor DESC;

-- A6 (Diagnostik): perbandingan rasio kebermanfaatan (Helpfulness) per sentimen
SELECT
  sentiment_category,
  COUNT(*) AS ulasan_dinilai,
  ROUND(AVG(helpfulness_ratio), 4) AS rata_rata_helpfulness_ratio,
  ROUND(AVG(HelpfulnessNumerator), 2) AS rata_rata_vote_bermanfaat,
  ROUND(AVG(HelpfulnessDenominator), 2) AS rata_rata_total_vote
FROM `projekuasbigdata.amazon_reviews.reviews_analytics`
WHERE vote_status = 'Dinilai Pengguna'
GROUP BY sentiment_category
ORDER BY rata_rata_helpfulness_ratio DESC;

-- A7 (Diagnostik): perbedaan konsistensi rating produk populer (>=100 ulasan) vs kurang populer (<100 ulasan)
SELECT
  CASE
    WHEN total_reviews >= 100 THEN 'Populer (>= 100 ulasan)'
    WHEN total_reviews >= 10 THEN 'Menengah (10 - 99 ulasan)'
    ELSE 'Niche (< 10 ulasan)'
  END AS segmen_popularitas,
  COUNT(*) AS jumlah_produk,
  SUM(total_reviews) AS total_ulasan,
  ROUND(AVG(avg_score), 3) AS rata_rata_skor,
  ROUND(AVG(positive_rate_pct), 2) AS rata_rata_persen_positif
FROM `projekuasbigdata.amazon_reviews.agg_product_summary`
GROUP BY segmen_popularitas
ORDER BY total_ulasan DESC;

-- A8 (Window Function): pertumbuhan ulasan tahunan (YoY Growth %) & moving avg 3 Tahun
WITH yearly_stats AS (
  SELECT
    review_year,
    COUNT(*) AS total_ulasan,
    ROUND(AVG(Score), 3) AS rata_rata_skor
  FROM `projekuasbigdata.amazon_reviews.reviews_analytics`
  GROUP BY review_year
)
SELECT
  review_year,
  total_ulasan,
  LAG(total_ulasan) OVER (ORDER BY review_year) AS ulasan_tahun_lalu,
  ROUND(
    SAFE_DIVIDE(total_ulasan - LAG(total_ulasan) OVER (ORDER BY review_year),
    LAG(total_ulasan) OVER (ORDER BY review_year)) * 100, 2
  ) AS pertumbuhan_yoy_persen,
  ROUND(AVG(rata_rata_skor) OVER (ORDER BY review_year ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 3) AS moving_avg_skor_3thn
FROM yearly_stats
ORDER BY review_year ASC;
