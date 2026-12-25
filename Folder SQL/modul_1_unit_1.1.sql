
--1. Verifikasi Environment PostgreSQL
--1.1 Memeriksa versi PostgreSQL
SELECT version();


--1.2 Memeriksa database dan user aktif
SELECT
    current_database() AS database_aktif,
    current_user AS user_aktif;

--1.3 Memeriksa keberadaan schema `src`
SELECT schema_name
FROM information_schema.schemata
WHERE schema_name = 'src';

--3.Mengimpor/Mengakses Raw Source
--verifikasi isi tabel
SELECT COUNT(*) AS jumlah_baris
FROM src.mahasiswa;

SELECT COUNT(*) AS jumlah_baris
FROM src.dosen;

SELECT COUNT(*) AS jumlah_baris
FROM src.mata_kuliah;

SELECT COUNT(*) AS jumlah_baris
FROM src.nilai;

SELECT COUNT(*) AS jumlah_baris
FROM src.pembayaran;

SELECT COUNT(*) AS jumlah_baris
FROM src.program_studi;

SELECT COUNT(*) AS jumlah_baris
FROM src.semester;

SELECT COUNT(*) AS jumlah_baris
FROM src.krs;


SELECT COUNT(*) AS jumlah_baris
FROM src.aktivitas_lms;

SELECT COUNT(*) AS jumlah_baris
FROM src.kelulusan;


--4. Menginventarisasi Tabel pada Schema `src`
SELECT
    table_schema,
    table_name
FROM information_schema.tables
WHERE table_schema = 'src'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;

--5. Verifikasi Jumlah Baris Lima Source Awal
SELECT 'program_studi' AS tabel, COUNT(*) AS jumlah_baris
FROM src.program_studi
UNION ALL
SELECT 'semester', COUNT(*) FROM src.semester
UNION ALL
SELECT 'mahasiswa', COUNT(*) FROM src.mahasiswa
UNION ALL
SELECT 'dosen', COUNT(*) FROM src.dosen
UNION ALL
SELECT 'mata_kuliah', COUNT(*) FROM src.mata_kuliah
ORDER BY tabel;

--6. Verifikasi Jumlah Baris Seluruh Sepuluh Source
SELECT 'program_studi' AS tabel, COUNT(*) AS jumlah_baris FROM src.program_studi
UNION ALL SELECT 'semester', COUNT(*) FROM src.semester
UNION ALL SELECT 'mahasiswa', COUNT(*) FROM src.mahasiswa
UNION ALL SELECT 'dosen', COUNT(*) FROM src.dosen
UNION ALL SELECT 'mata_kuliah', COUNT(*) FROM src.mata_kuliah
UNION ALL SELECT 'krs', COUNT(*) FROM src.krs
UNION ALL SELECT 'nilai', COUNT(*) FROM src.nilai
UNION ALL SELECT 'aktivitas_lms', COUNT(*) FROM src.aktivitas_lms
UNION ALL SELECT 'pembayaran', COUNT(*) FROM src.pembayaran
UNION ALL SELECT 'kelulusan', COUNT(*) FROM src.kelulusan
ORDER BY tabel;

--7. Verifikasi Jumlah Kolom Seluruh Source

SELECT
    table_name,
    COUNT(*) AS jumlah_kolom
FROM information_schema.columns
WHERE table_schema = 'src'
GROUP BY table_name
ORDER BY table_name;

--8. Verifikasi Struktur Kolom Tabel Mahasiswa

SELECT
    ordinal_position,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'src'
  AND table_name = 'mahasiswa'
ORDER BY ordinal_position;

--9. Verifikasi Candidate Key Mahasiswa

SELECT
    COUNT(*) AS raw_rows,
    COUNT(DISTINCT nim) AS distinct_nim,
    COUNT(*) - COUNT(DISTINCT nim) AS excess_duplicate_rows
FROM src.mahasiswa;

--10. Mengetahui Rentang Angkatan Mahasiswa
SELECT
    MIN(CAST(angkatan AS INTEGER)) AS angkatan_min,
    MAX(CAST(angkatan AS INTEGER)) AS angkatan_max
FROM src.mahasiswa;

--11. Memeriksa Data Kota Asal yang Kosong

SELECT COUNT(*) AS missing_kota
FROM src.mahasiswa
WHERE TRIM(COALESCE(kota_asal_raw, '')) = '';

--12. Menghitung Variasi Label Program Studi pada Mahasiswa

SELECT COUNT(DISTINCT prodi_raw) AS distinct_prodi_raw
FROM src.mahasiswa;

--13. Menghitung Jumlah Program Studi pada Tabel Referensi

SELECT COUNT(*) AS canonical_programs
FROM src.program_studi;

SELECT COUNT(DISTINCT prodi_raw) AS variasi_label
FROM src.mahasiswa;

SELECT DISTINCT prodi_raw
FROM src.mahasiswa
ORDER BY prodi_raw;


--14. Menampilkan Distribusi Label Program Studi Mentah

SELECT
    prodi_raw,
    COUNT(*) AS jumlah
FROM src.mahasiswa
GROUP BY prodi_raw
ORDER BY prodi_raw;

--15. Menampilkan Variasi Label Jenis Kelamin

SELECT
    jk_raw,
    COUNT(*) AS jumlah
FROM src.mahasiswa
GROUP BY jk_raw
ORDER BY jk_raw;


--16. Menampilkan Sampel Record Tabel Mahasiswa

SELECT *
FROM src.mahasiswa
LIMIT 5;

--17. Mengidentifikasi Source dengan Jumlah Baris Terbesar

SELECT 'program_studi' AS source, COUNT(*) AS rows FROM src.program_studi
UNION ALL SELECT 'semester', COUNT(*) FROM src.semester
UNION ALL SELECT 'mahasiswa', COUNT(*) FROM src.mahasiswa
UNION ALL SELECT 'dosen', COUNT(*) FROM src.dosen
UNION ALL SELECT 'mata_kuliah', COUNT(*) FROM src.mata_kuliah
UNION ALL SELECT 'krs', COUNT(*) FROM src.krs
UNION ALL SELECT 'nilai', COUNT(*) FROM src.nilai
UNION ALL SELECT 'aktivitas_lms', COUNT(*) FROM src.aktivitas_lms
UNION ALL SELECT 'pembayaran', COUNT(*) FROM src.pembayaran
UNION ALL SELECT 'kelulusan', COUNT(*) FROM src.kelulusan
ORDER BY rows DESC;

--Mengidentifikasi Indikasi Relasi Mahasiswa dengan Tabel Transaksi

SELECT 'krs' AS source,
       COUNT(DISTINCT nim) AS distinct_nim
FROM src.krs
UNION ALL
SELECT 'nilai', COUNT(DISTINCT nim) FROM src.nilai
UNION ALL
SELECT 'aktivitas_lms', COUNT(DISTINCT nim) FROM src.aktivitas_lms
UNION ALL
SELECT 'pembayaran', COUNT(DISTINCT nim) FROM src.pembayaran
UNION ALL
SELECT 'kelulusan', COUNT(DISTINCT nim) FROM src.kelulusan;



