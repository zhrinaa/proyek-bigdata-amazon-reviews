# Analisis Kepuasan Pelanggan dan Kebermanfaatan Ulasan pada Dataset Amazon Fine Food Reviews

Repository ini memuat seluruh dokumentasi, skrip pemrosesan data, dan *query* analitik untuk proyek individu Ujian Akhir Semester (UAS) mata kuliah **Analisis Big Data**.

# Identitas Mahasiswa
- Nama: Athirah Zahrina
- NIM: 09021282429045
- Program Studi / Kelas: Teknik Informatika / L2 — Fakultas Ilmu Komputer, Universitas Sriwijaya
- Dosen Pengampu: Mukhlis Febriady, M.Kom.
- Jalur Teknologi: Jalur A (Python + Google BigQuery + Looker Studio)
- Dataset: Amazon Fine Food Reviews (568.454 baris, 10 atribut) — [Kaggle SNAP](https://www.kaggle.com/datasets/snap/amazon-fine-food-reviews)

# Pertanyaan Analisis dan KPI (Tahap 1)
| :--- | :--- | :--- | :--- |
| No | Pertanyaan Analisis | KPI / Metrik | Jenis Analisis |
| **Q1** | Bagaimana pola pertumbuhan volume ulasan, distribusi tingkat kepuasan pelanggan (rating), serta tingkat konsentrasi ulasan pada produk dan pengguna selama periode 1999-2012?| Total volume ulasan setelah proses pembersihan data, pertumbuhan jumlah ulasan setiap tahun dalam tinjauan tahun ke tahun, rata-rata skor penilaian pelanggan pada skala 1 hingga 5, perbandingan proporsi ulasan yang positif (skor 4 sampai 5) dan negatif (skor 1 sampai 2), serta persentase kontribusi produk dan pengguna yang memiliki aktivitas ulasan tertinggi berdasarkan peringkat Top-N. | Deskriptif |
| **Q2** | FApa saja faktor yang mempengaruhi rendahnya skor kepuasan pelanggan (rating 1–2) dan tingginya tingkat kebermanfaatan ulasan, serta bagaimana penilaian tersebut dilihat dari panjang teks ulasan, waktu penulisan, dan tingkat helpfulness? | Rasio Kebermanfaatan (*HelpfulnessNumerator* / *HelpfulnessDenominator*), rata-rata panjang karakter dan jumlah kata dalam ulasan (*review length*) per kategori skor, perbedaan rata-rata penilaian antar segmen ulasan berdasarkan panjangnya, serta perbandingan skor pada produk yang memiliki volume ulasan tinggi. | Diagnostik |
| **Q3** | Bagaimana dinamika pergeseran reputasi produk dari waktu ke waktu dan perilaku retensi pengulas berulang (*repeat reviewers*), serta karakteristik metadata ulasan apa yang membedakan ulasan berkualitas tinggi (*high-helpfulness*) dari ulasan biasa?| *Moving Average Rating* per periode waktu, tingkat retensi pengulas berulang (*Repeat Reviewer Rate*), indeks konsistensi skor produk (standar deviasi skor), serta proporsi klasifikasi ulasan dengan *Helpfulness Ratio* >= 75%% | Diagnostik dan Prediktif |

## Struktur Tahapan Proyek
- `docs/` : Dokumentasi identifikasi data dan perancangan skema
- `01_acquisition/` : Skrip akuisisi dan konversi dataset ke format Parquet (Tahap 3)
- `02_storage_schema/` : Dokumentasi skema tabel lapisan *Raw* pada BigQuery (Tahap 4)
- `03_cleaning/` : Skrip *profiling* dan pembersihan data menggunakan Python Pandas (Tahap 5)
- `04_analytics_sql/` : *Query* pembuatan tabel analitik dan 8+ analisis di BigQuery (Tahap 6 & 7)
