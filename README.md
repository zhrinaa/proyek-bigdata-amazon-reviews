# Analisis Kepuasan Pelanggan dan Kebermanfaatan Ulasan pada Dataset Amazon Fine Food Reviews

Repository ini memuat seluruh dokumentasi, skrip pemrosesan data, dan *query* analitik untuk proyek individu Ujian Akhir Semester (UAS) mata kuliah **Analisis Big Data**.

# Identitas Mahasiswa
- Nama: Athirah Zahrina
- NIM: 09021282429045
- Program Studi / Kelas: Teknik Informatika / L2 — Fakultas Ilmu Komputer, Universitas Sriwijaya
- Dosen Pengampu: Mukhlis Febriady, M.Kom.
- Jalur Teknologi: Jalur A (Python + Google BigQuery + Looker Studio)
- Dataset: Amazon Fine Food Reviews (568.454 baris, 10 atribut) — [Kaggle SNAP](https://www.kaggle.com/datasets/snap/amazon-fine-food-reviews)

# Tahap 1: Pertanyaan Analisis dan KPI 
| No | Pertanyaan Analisis | KPI / Metrik | Jenis Analisis |
| :--- | :--- | :--- | :--- |
| **Q1** | Bagaimana pola pertumbuhan volume ulasan, distribusi tingkat kepuasan pelanggan (rating), serta tingkat konsentrasi ulasan pada produk dan pengguna selama periode 1999-2012?| Total volume ulasan setelah proses pembersihan data, pertumbuhan jumlah ulasan setiap tahun dalam tinjauan tahun ke tahun, rata-rata skor penilaian pelanggan pada skala 1 hingga 5, perbandingan proporsi ulasan yang positif (skor 4 sampai 5) dan negatif (skor 1 sampai 2), serta persentase kontribusi produk dan pengguna yang memiliki aktivitas ulasan tertinggi berdasarkan peringkat Top-N. | Deskriptif |
| **Q2** | FApa saja faktor yang mempengaruhi rendahnya skor kepuasan pelanggan (rating 1–2) dan tingginya tingkat kebermanfaatan ulasan, serta bagaimana penilaian tersebut dilihat dari panjang teks ulasan, waktu penulisan, dan tingkat helpfulness? | Rasio Kebermanfaatan (*HelpfulnessNumerator* / *HelpfulnessDenominator*), rata-rata panjang karakter dan jumlah kata dalam ulasan (*review length*) per kategori skor, perbedaan rata-rata penilaian antar segmen ulasan berdasarkan panjangnya, serta perbandingan skor pada produk yang memiliki volume ulasan tinggi. | Diagnostik |
| **Q3** | Bagaimana dinamika pergeseran reputasi produk dari waktu ke waktu dan perilaku retensi pengulas berulang (*repeat reviewers*), serta karakteristik metadata ulasan apa yang membedakan ulasan berkualitas tinggi (*high-helpfulness*) dari ulasan biasa?| *Moving Average Rating* per periode waktu, tingkat retensi pengulas berulang (*Repeat Reviewer Rate*), indeks konsistensi skor produk (standar deviasi skor), serta proporsi klasifikasi ulasan dengan *Helpfulness Ratio* >= 75%% | Diagnostik dan Prediktif |

# Struktur Tahapan Proyek
- `docs/` : Dokumentasi identifikasi data dan perancangan skema
- `01_acquisition/` : Skrip akuisisi dan konversi dataset ke format Parquet (Tahap 3)
- `02_storage_schema/` : Dokumentasi skema tabel lapisan *Raw* pada BigQuery (Tahap 4)
- `03_cleaning/` : Skrip *profiling* dan pembersihan data menggunakan Python Pandas (Tahap 5)
- `04_analytics_sql/` : *Query* pembuatan tabel analitik dan 8+ analisis di BigQuery (Tahap 6 & 7)

# Tahap 2: Identifikasi Data
- **Sumber Dataset:** *Amazon Fine Food Reviews* (`snap/amazon-fine-food-reviews`) dari platform Kaggle (format CSV, 10 atribut dengan campuran tipe data numerik, teks, dan *timestamp*).
- **Karakteristik 5V:** Memenuhi kriteria *Volume* dengan **568.454 baris** (**286,97 MB**), mencakup teks ulasan tidak terstruktur (*Variety*), serta memerlukan pemeriksaan kualitas pada nilai kosong, duplikasi, dan rasio *helpfulness* (*Veracity*).
- **Artefak:** Dokumentasi profil sumber data, bukti 5V, dan *data dictionary* awal tersimpan pada direktori [`docs/`](docs/).

# Tahap 3: Akuisisi dan Penyaringan Data
- **Metode & Waktu Akuisisi:** Diunduh secara terprogram menggunakan pustaka Python `kagglehub` pada **02 Desember 2026, pukul 23:19 WIB**.
- **Tata Kelola Data Mentah:** Berkas asli `Reviews.csv` (**286,97 MB**; 568.454 baris, 10 kolom) disimpan utuh di Google Drive dengan izin *read-only* (`chmod 444`) serta diverifikasi integritasnya menggunakan *checksum* SHA-256 (`a88348c20ed3f85d...`).
- **Penyaringan Awal:** Menghapus kolom identitas yang berada di luar cakupan analisis (`Id` dan `ProfileName`), menghasilkan `Reviews_filtered.csv` berukuran **274,66 MB** (**568.454 baris, 8 kolom**).
- **Artefak:** [`notebooks/01_tahap3_akuisisi_penyaringan.ipynb`](notebooks/01_tahap3_akuisisi_penyaringan.ipynb) dan [`logs/acquisition_log_bab3.csv`](logs/acquisition_log_bab3.csv).

# Tahap 4: Ekstraksi dan Penyimpanan Data
- **Notebook:** `notebooks/02_tahap4_ekstraksi_penyimpanan.ipynb`
- **Transformasi Format:** Konversi `Reviews_filtered.csv` (274,66 MB; waktu baca 7,109 detik) menjadi format kolumnar Apache Parquet dengan kompresi Snappy `Reviews_filtered.parquet` (158,78 MB; waktu baca 3,342 detik), menghasilkan penghematan ruang penyimpanan sebesar **42,19%** dan percepatan baca **2,13x**.
- **Penyimpanan Analitik:** Pemuatan ke Google BigQuery (`projekuasbigdata.amazon_reviews.reviews_filtered`) sejumlah **568.454 baris** (8 kolom, ukuran logis 283,75 MB).

# Tahap 5: Validasi dan Pembersihan Data
- **Notebook:** `notebooks/03_tahap5_validasi_cleaning.ipynb`
- **Aturan Validasi & Cleaning:** Pemeriksaan 5 dimensi kualitas data (kelengkapan, keunikan, validitas, konsistensi, dan ketepatan waktu), mencakup imputasi 54 nilai `Summary` kosong menjadi `'No Summary'`, penghapusan **1.205 baris duplikat** kombinasi `(ProductId, UserId, Time, Text)`, serta penghapusan **2 baris anomali** rasio *helpfulness* (`HelpfulnessNumerator > HelpfulnessDenominator`).
- **Hasil Bersih:** Dataset menyusut dari **568.454 baris** menjadi **567.247 baris bersih** (99,79% data dipertahankan) dan dimuat ke Google BigQuery (`projekuasbigdata.amazon_reviews.reviews_clean`, ukuran 282,08 MB) serta `Reviews_clean.parquet` (158,49 MB).
- **Artefak & Log:** `logs/cleaning_log_bab5.csv`

# Arsitektur & Struktur Tabel BigQuery

Seluruh proses *extract, load, transform* (ELT) dan pemodelan analitik dijalankan secara penuh di lingkungan Google BigQuery:

| Nama Tabel | Peran & Tahap | Jumlah Baris | Kolom | Konfigurasi Optimasi |
| :--- | :--- | :---: | :---: | :--- |
| `reviews_filtered` | Data mentah hasil pemuatan awal | 568.454 | 10 | Tabel dasar (*raw staging*) |
| `reviews_clean` | Data bersih hasil deduplikasi & validasi kualitas | 567.247 | 10 | Tanpa partisi & tanpa *clustering* |
| `dim_calendar` | Tabel dimensi kalender harian (1999–2013) | 5.479 | 9 | Tabel referensi waktu (*lookup*) |
| `reviews_analytics` | Tabel fakta analitik utama (Tahap 6) | 567.247 | 23 | **Partition:** `RANGE_BUCKET(review_year, 1999..2014, 1)`<br>**Cluster:** `ProductId`, `sentiment_category` |
| `agg_monthly_trends` | Tabel pra-agregasi tren bulanan & sentimen | 356 | 13 | Terurut berdasarkan `year_month` |
| `agg_product_summary` | Tabel pra-agregasi metrik performa per produk | 74.258 | 13 | Agregasi per entitas `ProductId` |

---

# Tahap 6: Transformasi Analitik & Optimasi Query

# 1. Rekayasa Fitur (*Feature Engineering*) & Integrasi Data
Tabel `reviews_clean` (567.247 baris) digabungkan (`LEFT JOIN`) dengan `dim_calendar` (5.479 baris) menggunakan kunci tanggal hasil konversi *Unix timestamp* (`DATE(TIMESTAMP_SECONDS(Time)) = review_date`) untuk membentuk **`reviews_analytics`**:
* **Atribut Temporal:** `review_date`, `review_year`, `review_quarter`, `quarter_label`, `review_month`, `month_name`, `year_month`, `day_of_week`, dan `day_type` (`Hari Kerja (Weekday)` / `Akhir Pekan (Weekend)`).
* **Klasifikasi Sentimen (`sentiment_category`):** `Positif` ($\text{Score} \ge 4$), `Netral` ($\text{Score} = 3$), dan `Negatif` ($\text{Score} \le 2$).
* **Metrik Kegunaan (`helpfulness_ratio` & `vote_status`):** Rasio `SAFE_DIVIDE(HelpfulnessNumerator, HelpfulnessDenominator)` serta status penilaian (`Dinilai Pengguna` / `Belum Dinilai`).
* **Metrik Panjang Ulasan (`text_char_length`, `text_word_count`, `review_length_category`):** Klasifikasi panjang ulasan menjadi `Pendek (<30 kata)`, `Sedang (30-100 kata)`, dan `Panjang (>100 kata)`.

# 2. Evaluasi Efisiensi Pemindaian (*Query Benchmarking*)
Pengujian dijalankan dengan menonaktifkan *cached results* pada BigQuery untuk menghitung volume ulasan dan rata-rata skor tahun **2012** (`198.505` ulasan, rata-rata skor `4,118`):

| Skenario Uji | Tabel Target | Strategi Optimasi | Data Dipindai (*Bytes Processed*) | Efisiensi |
| :--- | :--- | :--- | :---: | :---: |
| **Uji A (Baseline)** | `reviews_clean` | Tanpa partisi (*full scan* + fungsi ekstraksi tahun) | **8,66 MB** | — |
| **Uji B (Teroptimasi)** | `reviews_analytics` | *Integer Range Partitioning* (`WHERE review_year = 2012`) | **3,03 MB** | **Hemat 65,01%** (5,63 MB) |

---

## Struktur Repositori

---

# Tahap 7: Analisis Data di BigQuery (A1–A8)

Tahap analisis dilakukan langsung pada lapisan analitik di **Google BigQuery** (`projekuasbigdata.amazon_food_reviews`) menggunakan tabel utama `reviews_analytics` dan tabel agregasi `agg_product_summary` untuk menjawab delapan pertanyaan bisnis utama.

- **Kueri SQL Analisis:** Tersimpan pada folder [`sql/`](sql/)

| Kode | Fokus Analisis | Tabel Sumber | Metrik Utama |
| :--- | :--- | :--- | :--- |
| A1 | Distribusi kategori sentimen (Positif, Negatif, Netral) | `reviews_analytics` | Jumlah ulasan & persentase proporsi |
| A2 | Tren tahunan volume ulasan dan rata-rata skor (1999–2012) | `reviews_analytics` | Total ulasan & rata-rata `Score` per tahun |
| A3 | Pemeringkatan 10 produk dengan volume ulasan terbanyak | `agg_product_summary` | Total ulasan & rata-rata skor per `ProductId` |
| A4 | Perbandingan aktivitas dan sentimen Weekday vs Weekend | `reviews_analytics` | Volume ulasan & proporsi sentimen per `day_type` |
| A5 | Hubungan panjang teks ulasan terhadap skor dan kebermanfaatan | `reviews_analytics` | Rata-rata `Score` & `helpfulness_ratio` per kategori panjang |
| A6 | Rasio kebermanfaatan ulasan berdasarkan kategori sentimen | `reviews_analytics` | Rata-rata `helpfulness_ratio` & `HelpfulnessDenominator` |
| A7 | Pola musiman (*seasonality*) volume ulasan per kuartal | `reviews_analytics` | Total ulasan & rata-rata `Score` pada Q1–Q4 |
| A8 | Sebaran aktivitas ulasan berdasarkan hari dalam seminggu | `reviews_analytics` | Total ulasan per hari (`Monday`–`Sunday`) |

---

# Tahap 8: Visualisasi Data dan Dashboard Interaktif

Dashboard dibangun menggunakan **Google Looker Studio/Data Studio** yang terhubung langsung ke tabel analitik di **Google BigQuery** (`projekuasbigdata.amazon_food_reviews`).

- **Tautan Dashboard:** [Dashboard Analisis Sentimen Amazon Fine Food Reviews (1999–2012)]( https://datastudio.google.com/reporting/4aac3ae3-3553-43d9-8248-47dab02bf81e)
- **Detail Visualisasi:** [`docs/tahap-8-visualisasi-dashboard.md`](docs/tahap-8-visualisasi-dashboard.md)

# Daftar Visualisasi (V1–V8)

| Kode | Judul Visualisasi | Sumber Tabel | Jenis Grafik |
| :--- | :--- | :--- | :--- |
| V1 | Proporsi Kategori Sentimen | `reviews_analytics` | Donut Chart |
| V2 | Tren Volume Ulasan & Rata-rata Skor (1999–2012) | `reviews_analytics` | Combo Chart |
| V3 | Top 10 Produk dengan Ulasan Terbanyak | `agg_product_summary` | Table with Bars |
| V4 | Distribusi Ulasan Weekday vs Weekend | `reviews_analytics` | Stacked Column Chart |
| V5 | Rata-rata Skor & Helpfulness per Panjang Ulasan | `reviews_analytics` | Grouped Column Chart |
| V6 | Rasio Kebermanfaatan Ulasan per Sentimen | `reviews_analytics` | Dual-Axis Column Chart |
| V7 | Distribusi Volume Ulasan per Kuartal | `reviews_analytics` | Column Chart |
| V8 | Sebaran Volume Ulasan per Hari | `reviews_analytics` | Column Chart |

# Filter Interaktif
- **Kategori Sentimen (`sentiment_category`):** Menyaring grafik berdasarkan kelas ulasan Positif, Negatif, atau Netral.
- **Jenis Hari (`day_type`):** Membandingkan pola ulasan antara hari kerja (*Weekday*) dan akhir pekan (*Weekend*).
- **Cross-Filtering:** Elemen pada grafik dapat diklik langsung untuk menyaring komponen visualisasi lainnya secara dinamis.

---

# Tahap 9: Pemanfaatan Hasil & Rekomendasi

# Ringkasan Insight Utama (Berbasis Bukti)
1. **Dominasi Sentimen Positif & Stabilitas Skor:** Dari **567.247** ulasan bersih (`N = 567.247`), **78,09%** (**442.966**) bersentimen Positif, **14,41%** (**81.723**) Negatif, dan **7,50%** (**42.558**) Netral (`A1/V1`). Volume ulasan melonjak hingga **198.505** ulasan pada 2012, namun rata-rata skor tahunan tetap stabil di kisaran **4,12–4,38** (`A2/V2`).
2. **Konsentrasi Varian Produk:** Dari **74.258** produk unik, `B007JFMH8M` menempati peringkat teratas (**913** ulasan), disusul empat varian produk dengan volume identik (**630** ulasan) akibat penggabungan katalog induk (*parent product*) (`A3/V3`).
3. **Paradoks Panjang Ulasan vs Kebermanfaatan:** Ulasan kategori **Panjang (>100 kata)** memiliki rata-rata skor terendah (**4,021**; keluhan negatif **16,47%**) dibanding ulasan Pendek (**4,373**), tetapi meraih `helpfulness_ratio` tertinggi sebesar **0,4961** (`A5/V5`).
4. **Interaksi Tinggi pada Ulasan Negatif:** Pada **297.604** ulasan yang dinilai pengguna, ulasan Negatif menarik rata-rata total suara terbanyak (**5,84 suara/ulasan**) dibanding Positif (**3,79 suara**), meski rasio persetujuannya lebih rendah (**0,5482** vs **0,8571**) (`A6/V6`).
5. **Pola Aktivitas Hari Kerja:** Sebanyak **74,61%** (**423.250**) ulasan dipublikasikan pada **Hari Kerja (*Weekday*)** dengan puncak pada hari **Kamis** (~**88.000** ulasan) dan terendah **Sabtu** (~**71.000** ulasan) (`A4, A8 / V4, V8`).

# Rekomendasi Tindakan
- **Tim Quality Assurance & Vendor:** Melakukan pemantauan berkala terhadap produk dengan proporsi ulasan negatif tinggi serta memprioritaskan evaluasi ulasan panjang (>100 kata) dengan skor 1–2 untuk mengidentifikasi permasalahan terkait kemasan, kesegaran, dan kesesuaian produk.
- **Tim Marketing & Customer Support:** Mengoptimalkan jadwal promosi produk dan alokasi staf untuk menangani keluhan pelanggan, khususnya pada hari Selasa hingga Kamis, sesuai dengan pola aktivitas ulasan pelanggan.**.
- **Tim Business Intelligence:** Memanfaatkan filter sentiment_category = Negatif pada dashboard Looker Studio untuk pemantauan rutin serta memprioritaskan tindak lanjut terhadap ulasan negatif dengan jumlah penilai (HelpfulnessDenominator) yang tinggi.

# Keterbatasan & Pengembangan
- Penelitian ini memiliki keterbatasan pada cakupan data historis (1999–2012), tidak tersedianya metadata kategori produk dan status pembelian terverifikasi, serta ketidakseimbangan sentimen yang didominasi kelas positif (78,1%). Selain itu, terdapat keterbatasan kuota pada Google BigQuery Sandbox dan integrasi tabel pada Looker Studio.
- Pengembangan selanjutnya dapat dilakukan dengan menambahkan metadata produk, menerapkan metode NLP seperti topic modeling atau Transformer, serta mengembangkan analisis sentimen berbasis aspek, seperti rasa, kemasan, dan pengiriman produk.

# Refleksi Etika & Tata Kelola Data
- Aspek etika dan keamanan diterapkan dengan menjaga privasi pengguna melalui anonimisasi data, mempertimbangkan potensi bias dalam distribusi ulasan, serta membatasi akses BigQuery dan dashboard Looker Studio. Selain itu, repositori GitHub hanya memuat kode dan dokumentasi tanpa menyertakan data mentah secara terbuka.

```text
proyek-bigdata-amazon-reviews/
├── sql/
│   └── 06_analytic_transformation_and_optimization.sql   # Skrip DDL/DML Tahap 6 & benchmarking BigQuery
└── README.md                                             # Dokumentasi arsitektur proyek & hasil eksperimen
