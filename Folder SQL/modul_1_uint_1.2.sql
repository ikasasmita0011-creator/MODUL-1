-- 1.1 Memeriksa versi PostgreSQL

select version();

--1.2 Memeriksa database dan user aktif

select
    current_database() as database_aktif,
    current_user as user_aktif;

--1.3 Memastikan schema `src` tersedia

select schema_name
from information_schema.schemata
where schema_name = 'src';

--2. Profiling Struktur dan Ukuran Dataset

--2.1 Soal 1 — Menghitung jumlah record setiap tabel

SELECT 'program_studi' AS dataset,
       COUNT(*) AS jumlah_record
FROM src.program_studi

UNION ALL

SELECT 'semester', COUNT(*)
FROM src.semester

UNION ALL

SELECT 'mahasiswa', COUNT(*)
FROM src.mahasiswa

UNION ALL

SELECT 'dosen', COUNT(*)
FROM src.dosen

UNION ALL

SELECT 'mata_kuliah', COUNT(*)
FROM src.mata_kuliah

UNION ALL

SELECT 'krs', COUNT(*)
FROM src.krs

UNION ALL

SELECT 'nilai', COUNT(*)
FROM src.nilai

UNION ALL

SELECT 'aktivitas_lms', COUNT(*)
FROM src.aktivitas_lms

UNION ALL

SELECT 'pembayaran', COUNT(*)
FROM src.pembayaran

UNION ALL

SELECT 'kelulusan', COUNT(*)
FROM src.kelulusan;

--Soal 2 — Menghitung jumlah kolom setiap tabe

SELECT
    table_name AS nama_tabel,
    COUNT(*) AS jumlah_kolom
FROM information_schema.columns
WHERE table_schema = 'src'
GROUP BY table_name
ORDER BY table_name;

--3. Profiling Tabel Mahasiswa
--3.1 Soal 3 — Mengukur keunikan NIM

SELECT
    COUNT(*) AS raw_rows,
    COUNT(DISTINCT nim) AS distinct_nim,
    COUNT(*) - COUNT(DISTINCT nim) AS excess_duplicate_rows
FROM src.mahasiswa;

--3.2 Soal 4 — Mengidentifikasi kelompok NIM duplikat

SELECT
    nim,
    COUNT(*) AS jumlah_kemunculan
FROM src.mahasiswa
GROUP BY nim
HAVING COUNT(*) > 1
ORDER BY jumlah_kemunculan DESC;

--3.3 Soal 5 — Memeriksa kelengkapan kota asal mahasiswa

SELECT
    COUNT(*) AS missing_kota
FROM src.mahasiswa
WHERE kota_asal_raw IS NULL
   OR TRIM(kota_asal_raw) = '';

--3.4 Soal 6 — Distribusi mahasiswa berdasarkan program studi mentah

SELECT
    prodi_raw,
    COUNT(*) AS jumlah_mahasiswa
FROM src.mahasiswa
GROUP BY prodi_raw
ORDER BY jumlah_mahasiswa DESC;

--3.5 Soal 7 — Menghitung variasi nama program studi

SELECT
    COUNT(DISTINCT prodi_raw) AS distinct_raw_prodi
FROM src.mahasiswa;

--3.6 Soal 8 — Distribusi jenis kelamin mahasiswa

SELECT
    jk_raw,
    COUNT(*) AS jumlah_mahasiswa
FROM src.mahasiswa
GROUP BY jk_raw
ORDER BY jumlah_mahasiswa DESC;

--3.7 Soal 9 — Distribusi status mahasiswa

SELECT
    status_raw,
    COUNT(*) AS jumlah_mahasiswa
FROM src.mahasiswa
GROUP BY status_raw
ORDER BY jumlah_mahasiswa DESC;

--3.8 Soal 10 — Distribusi kode program studi

SELECT
    kode_prodi_raw,
    COUNT(*) AS jumlah_mahasiswa
FROM src.mahasiswa
GROUP BY kode_prodi_raw
ORDER BY jumlah_mahasiswa DESC;

--3.9 Soal 11 — Mengidentifikasi nama program studi yang tidak sesuai standar

SELECT
    COUNT(*) AS non_standard_prodi_rows
FROM src.mahasiswa m
LEFT JOIN src.program_studi p
    ON m.prodi_raw = p.nama_prodi
WHERE p.nama_prodi IS NULL;

--3.10 Soal 12 — Mengidentifikasi variasi format tanggal masuk

SELECT
    CASE
        WHEN tanggal_masuk_raw ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
            THEN 'YYYY-MM-DD'
        WHEN tanggal_masuk_raw ~ '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
            THEN 'DD/MM/YYYY'
        WHEN tanggal_masuk_raw ~ '^[0-9]{2}-[A-Za-z]{3}-[0-9]{4}$'
            THEN 'DD-Mon-YYYY'
        ELSE 'OTHER'
    END AS format_tanggal,
    COUNT(*) AS jumlah_record
FROM src.mahasiswa
GROUP BY format_tanggal
ORDER BY jumlah_record DESC;


--4. Profiling Tabel KRS
--4.1 Soal 13 — Membandingkan jumlah record KRS dengan KRS unik

SELECT
    COUNT(*) AS raw_rows,
    COUNT(DISTINCT krs_id) AS distinct_krs_id
FROM src.krs;

--4.2 Soal 14 — Mengidentifikasi duplikasi pengambilan mata kuliah

SELECT
    nim,
    kode_mk,
    semester_id,
    COUNT(*) AS jumlah_kemunculan
FROM src.krs
GROUP BY
    nim,
    kode_mk,
    semester_id
HAVING COUNT(*) > 1
ORDER BY jumlah_kemunculan DESC;


--4.3 Soal 15 — Menghitung kelebihan record KRS akibat duplikasi

SELECT
    COALESCE(SUM(jumlah_kemunculan - 1), 0)
        AS excess_duplicate_krs
FROM (
    SELECT
        nim,
        kode_mk,
        semester_id,
        COUNT(*) AS jumlah_kemunculan
    FROM src.krs
    GROUP BY nim, kode_mk, semester_id
    HAVING COUNT(*) > 1
) AS duplikasi;

--5. Profiling Tabel Nilai

--5.1 Soal 16 — Menghitung nilai angka yang kosong

SELECT
    COUNT(*) AS missing_nilai_angka
FROM src.nilai
WHERE nilai_angka IS NULL;

--5.2 Soal 17 — Mengidentifikasi nilai angka di luar rentang valid

SELECT
    COUNT(*) FILTER (
        WHERE nilai_angka < 0
           OR nilai_angka > 100
    ) AS invalid_nilai_angka
FROM src.nilai;


--5.3 Soal 18 — Menghitung statistik deskriptif nilai mahasiswa

SELECT
    COUNT(nilai_angka) FILTER (
        WHERE nilai_angka BETWEEN 0 AND 100
    ) AS jumlah_nilai_valid,

    MIN(nilai_angka) FILTER (
        WHERE nilai_angka BETWEEN 0 AND 100
    ) AS nilai_minimum,

    MAX(nilai_angka) FILTER (
        WHERE nilai_angka BETWEEN 0 AND 100
    ) AS nilai_maksimum,

    ROUND(
        AVG(nilai_angka) FILTER (
            WHERE nilai_angka BETWEEN 0 AND 100
        )::NUMERIC, 2
    ) AS rata_rata

FROM src.nilai;

--5.4 Soal 19 — Memeriksa konsistensi nilai angka dengan nilai huruf

SELECT
    COUNT(*) AS letter_mismatch
FROM src.nilai
WHERE nilai_angka BETWEEN 0 AND 100
AND nilai_huruf IS NOT NULL
AND nilai_huruf <>
    CASE
        WHEN nilai_angka >= 85 THEN 'A'
        WHEN nilai_angka >= 80 THEN 'AB'
        WHEN nilai_angka >= 75 THEN 'B'
        WHEN nilai_angka >= 70 THEN 'BC'
        WHEN nilai_angka >= 60 THEN 'C'
        WHEN nilai_angka >= 50 THEN 'D'
        ELSE 'E'
    END;

--5.5 Soal 20 — Memeriksa konsistensi nilai angka dengan status kelulusan

SELECT
    COUNT(*) AS status_mismatch
FROM src.nilai
WHERE nilai_angka BETWEEN 0 AND 100
AND status_lulus IS NOT NULL
AND status_lulus <>
    CASE
        WHEN nilai_angka >= 60 THEN 'Lulus'
        ELSE 'Tidak Lulus'
    END;

--5.6 Soal 21 — Mengidentifikasi duplikasi record nilai

SELECT
    nim,
    kode_mk,
    semester_id,
    COUNT(*) AS jumlah_record
FROM src.nilai
GROUP BY
    nim,
    kode_mk,
    semester_id
HAVING COUNT(*) > 1
ORDER BY jumlah_record DESC;



--6. Pemeriksaan Referential Integrity pada KRS dan Nilai

--6.1 Soal 22 — Memeriksa NIM KRS yang tidak terdaftar sebagai mahasiswa

SELECT
    COUNT(*) AS krs_nim_tidak_terdaftar
FROM src.krs k
WHERE k.nim IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM src.mahasiswa m
    WHERE m.nim = k.nim
);

--6.2 Soal 23 — Memeriksa NIM pada tabel nilai yang tidak terdaftar sebagai mahasiswa

SELECT
    COUNT(*) AS nim_tidak_terdaftar
FROM src.nilai n
WHERE n.nim IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM src.mahasiswa m
    WHERE m.nim = n.nim
);

--6.3 Soal 24 — Memeriksa kode mata kuliah yang tidak memiliki referensi

SELECT
    COUNT(*) AS orphan_nilai_mk
FROM src.nilai n
WHERE n.kode_mk IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM src.mata_kuliah mk
    WHERE mk.kode_mk = n.kode_mk
);

--6.4 Soal 25 — Memeriksa semester nilai yang tidak memiliki referensi

SELECT
    COUNT(*) AS orphan_nilai_semester
FROM src.nilai n
WHERE n.semester_id IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM src.semester s
    WHERE s.semester_id = n.semester_id
);


--7. Profiling Aktivitas LMS

--7.1 Soal 26 — Mengukur duplikasi aktivitas LMS

SELECT
    COUNT(*) AS raw_rows,
    COUNT(DISTINCT lms_event_id) AS distinct_event_id,
    COUNT(*) - COUNT(DISTINCT lms_event_id) AS duplicate_excess
FROM src.aktivitas_lms;

--7.2 Soal 27 — Menganalisis distribusi tipe aktivitas LMS

SELECT
    tipe_event,
    COUNT(*) AS jumlah_aktivitas
FROM src.aktivitas_lms
GROUP BY tipe_event
ORDER BY jumlah_aktivitas DESC;

--7.3 Soal 28 — Memeriksa kelengkapan skor kuis

SELECT
    COUNT(*) AS quiz_missing_score
FROM src.aktivitas_lms
WHERE tipe_event = 'quiz_attempt'
AND skor_kuis IS NULL;

--7.4 Soal 29 — Mengidentifikasi skor pada aktivitas selain kuis

SELECT
    COUNT(*) AS nonquiz_with_score
FROM src.aktivitas_lms
WHERE tipe_event <> 'quiz_attempt'
AND skor_kuis IS NOT NULL;

--8. Profiling Tabel Pembayaran

--8.1 Soal 30 — Mengidentifikasi nominal pembayaran negatif

SELECT
    COUNT(*) AS negative_payment
FROM src.pembayaran
WHERE nominal_bayar < 0;

--8.2 Soal 31 — Memeriksa tanggal pembayaran yang kosong

SELECT
    COUNT(*) AS positive_payment_missing_date
FROM src.pembayaran
WHERE nominal_bayar > 0
  AND (
      tanggal_bayar_raw IS NULL
      OR TRIM(tanggal_bayar_raw) = ''
  );

--8.3 Soal 32 — Menganalisis distribusi status pembayaran

SELECT
    status_pembayaran,
    COUNT(*) AS jumlah_record
FROM src.pembayaran
GROUP BY status_pembayaran
ORDER BY jumlah_record DESC;

--9. Profiling Tabel Kelulusan

--9.1 Soal 33 — Memeriksa duplikasi data kelulusan

SELECT
    COUNT(*) AS raw_rows,
    COUNT(DISTINCT nim) AS distinct_graduate_nim,
    COUNT(*) - COUNT(DISTINCT nim) AS duplicate_excess
FROM src.kelulusan;

--9.2 Soal 34 — Menganalisis status kelulusan tepat waktu

SELECT
    status_tepat_waktu,
    COUNT(*) AS jumlah_record
FROM src.kelulusan
GROUP BY status_tepat_waktu
ORDER BY jumlah_record DESC;

--10. Pemeriksaan Relasi Antar-Tabel

--10.1 Soal 35 — Memeriksa aktivitas LMS dengan NIM yang tidak terdaftar

SELECT
    COUNT(*) AS orphan_lms_student
FROM src.aktivitas_lms AS l
WHERE l.nim IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM src.mahasiswa AS m
      WHERE m.nim = l.nim
  );


--10.2 Soal 36 — Memeriksa aktivitas LMS dengan mata kuliah yang tidak terdaftar

SELECT
    COUNT(*) AS orphan_lms_course
FROM src.aktivitas_lms AS l
WHERE l.kode_mk IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM src.mata_kuliah AS m
      WHERE m.kode_mk = l.kode_mk
  );

--10.3 Soal 37 — Memeriksa pembayaran dengan NIM yang tidak terdaftar

SELECT
    COUNT(*) AS orphan_payment_student
FROM src.pembayaran AS p
WHERE p.nim IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM src.mahasiswa AS m
      WHERE m.nim = p.nim
  );

--10.4 Soal 38 — Memeriksa data kelulusan dengan NIM yang tidak terdaftar

SELECT
    COUNT(*) AS orphan_graduation_student
FROM src.kelulusan AS k
WHERE k.nim IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM src.mahasiswa AS m
      WHERE m.nim = k.nim
  );



























