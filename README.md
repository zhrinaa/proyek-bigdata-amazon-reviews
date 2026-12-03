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
