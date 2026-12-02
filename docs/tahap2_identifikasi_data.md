# Tahap 2: Identifikasi Data

## 1. Profil Sumber Data
- **Nama Dataset:** Amazon Fine Food Reviews
- **Penyedia:** Stanford Network Analysis Project (SNAP) — Kaggle
- **Lisensi:** CC0: Public Domain
- **Rentang Waktu & Cakupan:** Oktober 1999 – Oktober 2012 (568.454 reviews, 256.059 users, 74.258 products dan 260 users dengan > 50 reviews).
- **Format:** CCSV (`Reviews.csv`) dan SQLite (`database.sqlite`) pada sumber asli
- **Format & Struktur:**  Campuran data terstruktur (skema 10 kolom) dan teks narasi tidak terstruktur (`Summary`, `Text`)

## 2. Bukti Karakteristik 5V
- **Volume:** Jumlah baris: 568.454 ; ukuran: 300.9 mb., memenuhi syarat minimal 500.000 baris.
- **Velocity:** Dataset bersifat historis (*batch*) selama 13 tahun (1999–2012), namun merepresentasikan aliran umpan balik transaksi *e-commerce* yang bertambah secara berkelanjutan setiap hari.
- **Variety:** 10 atribut dengan berbagai jenis data, yaitu bilangan bulat (INTEGER), kode pengenal (STRING), penanda waktu berupa Unix (*timestamp*), serta teks narasi yang dapat mencakup karakter khusus dan tag HTML.
- **Veracity:** Ditemukan potensi ketidakakuratan data mentah berupa ulasan ganda pada varian produk yang sama, nilai kosong (NULL) pada ProfileName dan Summary, sisa tag HTML (<br />), serta anomali logis (*HelpfulnessNumerator* > *HelpfulnessDenominator*).
- **Value:** Menghasilkan wawasan untuk mengawasi tingkat kepuasan pelanggan, mendeteksi penurunan kualitas produk secara awal, serta menentukan ulasan yang paling bermanfaat bagi calon pembeli.

## 3. Data Dictionary Awal

| Nama Kolom | Tipe Data | Deskripsi |
| :--- | :--- | :--- |
| `Id` | INTEGER | Nomor urut identifikasi unik untuk tiap rekaman ulasan pada dataset |
| `ProductId` | STRING | Kode unik produk Amazon (ASIN) yang menjadi objek ulasan |
| `UserId` | STRING | Kode unik identitas akun pelanggan (*user*) yang menulis ulasan |
| `ProfileName` | STRING | Nama tampilan publik akun pengguna (*user*) saat ulasan dipublikasikan |
| `HelpfulnessNumerator` | INTEGER | Jumlah pengguna lain yang memberikan suara bahwa ulasan tersebut bermanfaat |
| `HelpfulnessDenominator` | INTEGER | Jumlah total pengguna lain yang memberikan penilaian |
| `Score` | INTEGER | Penilaian kepuasan pelanggan dalam skala bintang 1 (sangat tidak puas) sampai 5 (sangat puas) |
| `Time` | INTEGER | Waktu penulisan ulasan dalam format *Unix timestamp* (jumlah detik sejak 1 Januari 1970 UTC) |
| `Summary` | STRING | Judul atau ringkasan singkat dari keseluruhan isi ulasan pelanggan |
| `Text` | STRING | Isi lengkap narasi ulasan yang ditulis oleh pelanggan mengenai produk |
