-- =====================================================================
-- SPMB Al-Madinah Nogosari + Surat Komitmen Orang Tua - Supabase
-- Project yang dipakai: esrwgdvxzpazhvvdcwgn (form spmb sd)
-- Jalankan SELURUH file ini di: Supabase Dashboard > SQL Editor > New query
-- Aman dijalankan berulang kali (pakai IF NOT EXISTS / OR REPLACE).
-- =====================================================================

create extension if not exists pgcrypto;

-- =====================================================================
-- 1. TABEL AKUN WALI MURID (pengganti sheet akun_pengguna)
-- =====================================================================
create table if not exists public.akun_pengguna (
  id_akun          uuid primary key default gen_random_uuid(),
  nama_wali        text not null,
  username         text not null,
  password_hash    text not null,
  no_wa            text,
  nama_calon_siswa text,
  created_at       timestamptz not null default now()
);
create unique index if not exists idx_akun_username_lower on public.akun_pengguna (lower(username));

-- =====================================================================
-- 2. TABEL DATA UTAMA CALON MURID
-- =====================================================================
create table if not exists public.data_diri_calon_murid (
  id_calon_murid   uuid primary key default gen_random_uuid(),
  id_akun          uuid unique references public.akun_pengguna(id_akun) on delete cascade,
  no_pendaftaran   text unique,
  jenjang          text,
  nama_lengkap_siswa text,
  nama_panggilan   text,
  nik_siswa        text,
  no_kk            text,
  tempat_lahir_siswa text,
  tanggal_lahir_siswa date,
  jenis_kelamin    text,
  alamat           text,
  rt_rw            text,
  kelurahan        text,
  kecamatan        text,
  kabupaten        text,
  kodepos          text,
  mode_transportasi text,
  bahasa_sehari_hari text,
  golongan_darah   text,
  penyakit_yang_pernah_diderita text,
  prestasi_di_sekolah text,
  prestasi_diluar_sekolah text,
  bertempat_tinggal_pada text,
  mengetahui_sd_dari text,
  anak_ke          int,
  jumlah_saudara_kandung int,
  jarak_sekolah_km numeric,
  tinggi_badan     numeric,
  berat_badan      numeric,
  updated_at       timestamptz not null default now()
);

create table if not exists public.kesejahteraan_calon_murid (
  id_calon_murid uuid primary key references public.data_diri_calon_murid(id_calon_murid) on delete cascade,
  jenis_kesejahteraan text,
  no_kartu text
);

create table if not exists public.data_ayah (
  id_calon_murid uuid primary key references public.data_diri_calon_murid(id_calon_murid) on delete cascade,
  status_hidup text, nama_lengkap text, nik text, tempat_lahir text, tanggal_lahir date,
  pendidikan_terakhir text, pekerjaan text, instansi_pekerjaan text, jabatan text,
  alamat_instansi text, no_hp_wa text, jarak_rumah_dengan_instansi numeric,
  penghasilan_per_bulan text, status_tempat_tinggal text, bahasa_keseharian text,
  kemampuan_membaca_alquran text
);

create table if not exists public.data_ibu (
  id_calon_murid uuid primary key references public.data_diri_calon_murid(id_calon_murid) on delete cascade,
  status_hidup text, nama_lengkap text, nik text, tempat_lahir text, tanggal_lahir date,
  pendidikan_terakhir text, pekerjaan text, instansi_pekerjaan text, jabatan text,
  alamat_instansi text, no_hp_wa text, jarak_rumah_dengan_instansi numeric,
  penghasilan_per_bulan text, status_tempat_tinggal text, bahasa_keseharian text,
  kemampuan_membaca_alquran text
);

create table if not exists public.data_wali (
  id_calon_murid uuid primary key references public.data_diri_calon_murid(id_calon_murid) on delete cascade,
  nama_lengkap text, nik text, tempat_lahir text, tanggal_lahir date,
  pendidikan_terakhir text, pekerjaan text, alamat_instansi text, no_hp_wa text,
  alamat_tempat_tinggal text, kaitan_hubungan_keluarga text
);

create table if not exists public.data_saudara (
  id bigint generated always as identity primary key,
  id_calon_murid uuid references public.data_diri_calon_murid(id_calon_murid) on delete cascade,
  nama_lengkap text, jenis_kelamin text, tempat_lahir text, tanggal_lahir date,
  sekolah text, keterangan text
);
create index if not exists idx_saudara_id_calon on public.data_saudara(id_calon_murid);

create table if not exists public.asal_pendidikan_murid (
  id_calon_murid uuid primary key references public.data_diri_calon_murid(id_calon_murid) on delete cascade,
  masuk_sekolah_sebagai text, asal_anak text, nama_tk text, lama_belajar numeric,
  nama_sekolah_asal text, kecamatan text, kabupaten_kota text, tanggal_pindah date,
  dari_kelas smallint, nisn text
);

create table if not exists public.data_perkembangan_anak (
  id_calon_murid uuid primary key references public.data_diri_calon_murid(id_calon_murid) on delete cascade,
  a_umur_kandungan_bln int, a_umur_kandungan_hari int, a_jenis_kelahiran text,
  a_kelahiran_alat_bantu text, a_berat_lahir_kg numeric, a_keterangan_kelahiran text,
  b_riwayat_penyakit text, b_riwayat_penyakit_lain text, b_pernah_operasi text,
  b_penyakit_alergi text, b_bentuk_alergi text, b_makanan_alergi text,
  c_pindah_domisili_jml int, c_pindah_domisili_lok text, c_lama_ditunggu_tk text,
  c_preferensi_guru text, c_bantuan_toilet text, c_teman_tidur text,
  c_pendamping_belajar text, c_bantuan_makan text, c_kegiatan_les text,
  c_kegiatan_les_lain text, c_catatan_kemandirian text
);

create table if not exists public.latar_belakang_motivasi (
  id_calon_murid uuid primary key references public.data_diri_calon_murid(id_calon_murid) on delete cascade,
  q1_alasan_masuk text, q2_harapan_pendidikan text, q3_waktu_pendampingan text,
  q4_kebiasaan_agama text, q5_sikap_menolak_sekolah text, q6_peran_ortu text,
  q7_pengaruh_selain_ortu text, q8_kesiapan_hadir text, q9_saran_kritik text
);

create table if not exists public.kesanggupan_administrasi (
  id_calon_murid uuid primary key references public.data_diri_calon_murid(id_calon_murid) on delete cascade,
  f10_infaq_pengembangan text, f10_infaq_pengembangan_lebih numeric,
  f10_infaq_sarana numeric, f10_infaq_spp bigint, f10_infaq_spp_lebih numeric,
  f10_uang_seragam numeric
);

create table if not exists public.berkas_pendaftar (
  id_calon_murid uuid primary key references public.data_diri_calon_murid(id_calon_murid) on delete cascade,
  bukti_pembayaran_path text,
  updated_at timestamptz not null default now()
);

create table if not exists public.nomor_pendaftaran_counter (
  jenjang text not null,
  tahun   text not null,
  counter int not null default 0,
  primary key (jenjang, tahun)
);

-- =====================================================================
-- 3. SURAT KOMITMEN ORANG TUA/WALI (fitur baru)
-- =====================================================================
create table if not exists public.komitmen_orang_tua (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  no_pendaftaran text,
  nama_ortu text not null,
  alamat text,
  no_hp text,
  hubungan text,
  nama_siswa text not null,
  tempat_lahir_siswa text,
  tanggal_lahir_siswa date,
  kota text,
  tanggal_ttd date,
  signature_base64 text not null
);
create index if not exists idx_komitmen_no_daftar on public.komitmen_orang_tua(no_pendaftaran);

-- =====================================================================
-- 3b. HASIL OBSERVASI (form penilaian penguji — kolom skor_* / ket_* sesuai observasi.html)
-- =====================================================================
create table if not exists public.hasil_observasi (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  penguji text not null,
  no_pendaftaran text not null,
  nama_siswa text,
  ttl text,
  usia text,
  jenis_kelamin text,
  skor_abjad smallint,
  ket_abjad text,
  skor_bilangan smallint,
  ket_bilangan text,
  skor_motorik_kasar smallint,
  ket_motorik_kasar text,
  skor_motorik_halus smallint,
  ket_motorik_halus text,
  skor_baca_arab smallint,
  ket_baca_arab text,
  skor_hafalan smallint,
  ket_hafalan text
);
create index if not exists idx_hasil_observasi_no_daftar on public.hasil_observasi(no_pendaftaran);

-- =====================================================================
-- 4. ROW LEVEL SECURITY
--    anon TIDAK diberi akses langsung ke tabel sama sekali.
--    Semua baca/tulis dari form publik lewat RPC (SECURITY DEFINER) di bawah.
--    Admin (login Supabase Auth, role "authenticated") boleh SELECT langsung.
-- =====================================================================
do $$
declare t text;
begin
  for t in select unnest(array[
    'akun_pengguna','data_diri_calon_murid','kesejahteraan_calon_murid','data_ayah','data_ibu',
    'data_wali','data_saudara','asal_pendidikan_murid','data_perkembangan_anak',
    'latar_belakang_motivasi','kesanggupan_administrasi','berkas_pendaftar',
    'nomor_pendaftaran_counter','komitmen_orang_tua','hasil_observasi'
  ]) loop
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists "admin_select" on public.%I', t);
    execute format('create policy "admin_select" on public.%I for select to authenticated using (true)', t);
  end loop;
end $$;

grant usage on schema public to anon, authenticated;

-- =====================================================================
-- 5. RPC FUNCTIONS (jalan sebagai pemilik tabel -> boleh lewati RLS)
-- =====================================================================

-- 5.1 Daftar akun wali murid
create or replace function public.rpc_signup(
  p_nama_wali text, p_username text, p_password text, p_no_wa text, p_nama_siswa text
) returns jsonb language plpgsql security definer set search_path = public as $$
declare v_id uuid;
begin
  if p_username is null or trim(p_username) = '' or p_password is null or p_password = '' then
    return jsonb_build_object('success', false, 'message', 'Username dan Password wajib diisi!');
  end if;
  if lower(trim(p_username)) = 'admin' then
    return jsonb_build_object('success', false, 'message', 'Username tidak tersedia. Silakan gunakan username lain.');
  end if;
  if exists (select 1 from public.akun_pengguna where lower(username) = lower(trim(p_username))) then
    return jsonb_build_object('success', false, 'message', 'Username "' || p_username || '" sudah terdaftar! Gunakan username lain.');
  end if;
  insert into public.akun_pengguna (nama_wali, username, password_hash, no_wa, nama_calon_siswa)
  values (p_nama_wali, trim(p_username), crypt(p_password, gen_salt('bf')), p_no_wa, p_nama_siswa)
  returning id_akun into v_id;
  return jsonb_build_object('success', true, 'message', 'Pendaftaran akun berhasil! Silakan login.', 'idAkun', v_id);
exception when others then
  return jsonb_build_object('success', false, 'message', 'Error Server: ' || sqlerrm);
end; $$;

-- 5.2 Login wali murid (bukan admin)
create or replace function public.rpc_login(p_username text, p_password text)
returns jsonb language plpgsql security definer set search_path = public as $$
declare r public.akun_pengguna%rowtype;
begin
  if lower(trim(p_username)) = 'admin' then
    return jsonb_build_object('success', false, 'message', 'Gunakan Login Admin.');
  end if;
  select * into r from public.akun_pengguna where lower(username) = lower(trim(p_username));
  if not found or r.password_hash <> crypt(p_password, r.password_hash) then
    return jsonb_build_object('success', false, 'message', 'Username atau Password salah!');
  end if;
  return jsonb_build_object('success', true, 'idAkun', r.id_akun, 'namaWali', r.nama_wali,
                             'username', r.username, 'namaSiswa', r.nama_calon_siswa);
end; $$;

-- 5.3 Simpan / perbarui Data Diri (tahap 1) + penomoran otomatis
create or replace function public.rpc_simpan_data_diri(p_id_akun uuid, p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_no text; v_id uuid; v_counter int;
  v_jenjang text := 'SD'; v_tahun text := '2027';
begin
  if p_id_akun is null then
    return jsonb_build_object('success', false, 'message', 'ID Akun tidak valid, silakan login ulang.');
  end if;

  select no_pendaftaran into v_no from public.data_diri_calon_murid where id_akun = p_id_akun;

  if v_no is null then
    insert into public.nomor_pendaftaran_counter(jenjang, tahun, counter)
      values (v_jenjang, v_tahun, 1)
    on conflict (jenjang, tahun) do update set counter = public.nomor_pendaftaran_counter.counter + 1
    returning counter into v_counter;
    v_no := v_jenjang || '-' || v_tahun || '-' || lpad(v_counter::text, 3, '0');
  end if;

  insert into public.data_diri_calon_murid (
    id_akun, no_pendaftaran, jenjang, nama_lengkap_siswa, nama_panggilan, nik_siswa, no_kk,
    tempat_lahir_siswa, tanggal_lahir_siswa, jenis_kelamin, alamat, rt_rw, kelurahan, kecamatan,
    kabupaten, kodepos, mode_transportasi, bahasa_sehari_hari, golongan_darah,
    penyakit_yang_pernah_diderita, prestasi_di_sekolah, prestasi_diluar_sekolah,
    bertempat_tinggal_pada, mengetahui_sd_dari, anak_ke, jumlah_saudara_kandung,
    jarak_sekolah_km, tinggi_badan, berat_badan, updated_at
  ) values (
    p_id_akun, v_no, v_jenjang,
    p_payload->>'namaLengkap', p_payload->>'namaPanggilan', p_payload->>'nik', p_payload->>'noKk',
    p_payload->>'tempatLahir', nullif(p_payload->>'tanggalLahir','')::date, p_payload->>'jenisKelamin',
    p_payload->>'alamat', p_payload->>'rtRw', p_payload->>'kelurahan', p_payload->>'kecamatan',
    p_payload->>'kabupaten', p_payload->>'kodepos', p_payload->>'modeTransportasi',
    p_payload->>'bahasaSehariHari', p_payload->>'golonganDarah', p_payload->>'penyakit',
    p_payload->>'prestasiSekolah', p_payload->>'prestasiLuar', p_payload->>'bertempatTinggalPada',
    p_payload->>'mengetahuiSdDari',
    nullif(p_payload->>'anakKe','')::int, nullif(p_payload->>'jumlahSaudara','')::int,
    nullif(p_payload->>'jarakSekolah','')::numeric, nullif(p_payload->>'tinggiBadan','')::numeric,
    nullif(p_payload->>'beratBadan','')::numeric, now()
  )
  on conflict (id_akun) do update set
    nama_lengkap_siswa = excluded.nama_lengkap_siswa, nama_panggilan = excluded.nama_panggilan,
    nik_siswa = excluded.nik_siswa, no_kk = excluded.no_kk,
    tempat_lahir_siswa = excluded.tempat_lahir_siswa, tanggal_lahir_siswa = excluded.tanggal_lahir_siswa,
    jenis_kelamin = excluded.jenis_kelamin, alamat = excluded.alamat, rt_rw = excluded.rt_rw,
    kelurahan = excluded.kelurahan, kecamatan = excluded.kecamatan, kabupaten = excluded.kabupaten,
    kodepos = excluded.kodepos, mode_transportasi = excluded.mode_transportasi,
    bahasa_sehari_hari = excluded.bahasa_sehari_hari, golongan_darah = excluded.golongan_darah,
    penyakit_yang_pernah_diderita = excluded.penyakit_yang_pernah_diderita,
    prestasi_di_sekolah = excluded.prestasi_di_sekolah, prestasi_diluar_sekolah = excluded.prestasi_diluar_sekolah,
    bertempat_tinggal_pada = excluded.bertempat_tinggal_pada, mengetahui_sd_dari = excluded.mengetahui_sd_dari,
    anak_ke = excluded.anak_ke, jumlah_saudara_kandung = excluded.jumlah_saudara_kandung,
    jarak_sekolah_km = excluded.jarak_sekolah_km, tinggi_badan = excluded.tinggi_badan,
    berat_badan = excluded.berat_badan, updated_at = now()
  returning id_calon_murid into v_id;

  return jsonb_build_object('success', true, 'idCalonMurid', v_id, 'nomorPendaftaran', v_no);
exception when others then
  return jsonb_build_object('success', false, 'message', 'Error Server: ' || sqlerrm);
end; $$;

-- 5.4 Simpan Data Ayah / Ibu (struktur sama, nama tabel di-whitelist)
create or replace function public.rpc_simpan_ortu(p_tabel text, p_id_calon_murid uuid, p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
begin
  if p_tabel not in ('data_ayah', 'data_ibu') then
    return jsonb_build_object('success', false, 'message', 'Tabel tidak valid');
  end if;
  if p_id_calon_murid is null then
    return jsonb_build_object('success', false, 'message', 'ID Calon Murid tidak valid');
  end if;

  execute format($f$
    insert into %I (
      id_calon_murid, status_hidup, nama_lengkap, nik, tempat_lahir, tanggal_lahir,
      pendidikan_terakhir, pekerjaan, instansi_pekerjaan, jabatan, alamat_instansi,
      no_hp_wa, jarak_rumah_dengan_instansi, penghasilan_per_bulan, status_tempat_tinggal,
      bahasa_keseharian, kemampuan_membaca_alquran
    ) values ($1,$2,$3,$4,$5, nullif($6,'')::date, $7,$8,$9,$10,$11,$12, nullif($13,'')::numeric,$14,$15,$16,$17)
    on conflict (id_calon_murid) do update set
      status_hidup = excluded.status_hidup, nama_lengkap = excluded.nama_lengkap,
      nik = excluded.nik, tempat_lahir = excluded.tempat_lahir, tanggal_lahir = excluded.tanggal_lahir,
      pendidikan_terakhir = excluded.pendidikan_terakhir, pekerjaan = excluded.pekerjaan,
      instansi_pekerjaan = excluded.instansi_pekerjaan, jabatan = excluded.jabatan,
      alamat_instansi = excluded.alamat_instansi, no_hp_wa = excluded.no_hp_wa,
      jarak_rumah_dengan_instansi = excluded.jarak_rumah_dengan_instansi,
      penghasilan_per_bulan = excluded.penghasilan_per_bulan,
      status_tempat_tinggal = excluded.status_tempat_tinggal,
      bahasa_keseharian = excluded.bahasa_keseharian,
      kemampuan_membaca_alquran = excluded.kemampuan_membaca_alquran
  $f$, p_tabel)
  using p_id_calon_murid, p_payload->>'statusHidup', p_payload->>'namaLengkap', p_payload->>'nik',
        p_payload->>'tempatLahir', p_payload->>'tanggalLahir', p_payload->>'pendidikan', p_payload->>'pekerjaan',
        p_payload->>'instansi', p_payload->>'jabatan', p_payload->>'alamatInstansi', p_payload->>'noHp',
        p_payload->>'jarakInstansi', p_payload->>'penghasilan', p_payload->>'statusTinggal',
        p_payload->>'bahasa', p_payload->>'bacaQuran';

  return jsonb_build_object('success', true);
exception when others then
  return jsonb_build_object('success', false, 'message', sqlerrm);
end; $$;

-- 5.5 Simpan Data Wali
create or replace function public.rpc_simpan_wali(p_id_calon_murid uuid, p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
begin
  insert into public.data_wali (id_calon_murid, nama_lengkap, nik, tempat_lahir, tanggal_lahir,
    pendidikan_terakhir, pekerjaan, alamat_instansi, no_hp_wa, alamat_tempat_tinggal, kaitan_hubungan_keluarga)
  values (p_id_calon_murid, p_payload->>'namaLengkap', p_payload->>'nik', p_payload->>'tempatLahir',
    nullif(p_payload->>'tanggalLahir','')::date, p_payload->>'pendidikan', p_payload->>'pekerjaan',
    p_payload->>'alamatInstansi', p_payload->>'noHp', p_payload->>'alamatTinggal', p_payload->>'hubungan')
  on conflict (id_calon_murid) do update set
    nama_lengkap = excluded.nama_lengkap, nik = excluded.nik, tempat_lahir = excluded.tempat_lahir,
    tanggal_lahir = excluded.tanggal_lahir, pendidikan_terakhir = excluded.pendidikan_terakhir,
    pekerjaan = excluded.pekerjaan, alamat_instansi = excluded.alamat_instansi, no_hp_wa = excluded.no_hp_wa,
    alamat_tempat_tinggal = excluded.alamat_tempat_tinggal, kaitan_hubungan_keluarga = excluded.kaitan_hubungan_keluarga;
  return jsonb_build_object('success', true);
exception when others then
  return jsonb_build_object('success', false, 'message', sqlerrm);
end; $$;

-- 5.6 Simpan Kesejahteraan
create or replace function public.rpc_simpan_kesejahteraan(p_id_calon_murid uuid, p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
begin
  insert into public.kesejahteraan_calon_murid (id_calon_murid, jenis_kesejahteraan, no_kartu)
  values (p_id_calon_murid, p_payload->>'jenis', p_payload->>'noKartu')
  on conflict (id_calon_murid) do update set
    jenis_kesejahteraan = excluded.jenis_kesejahteraan, no_kartu = excluded.no_kartu;
  return jsonb_build_object('success', true);
exception when others then
  return jsonb_build_object('success', false, 'message', sqlerrm);
end; $$;

-- 5.7 Simpan Data Saudara (hapus semua baris lama lalu masukkan ulang)
create or replace function public.rpc_simpan_saudara(p_id_calon_murid uuid, p_list jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare item jsonb;
begin
  delete from public.data_saudara where id_calon_murid = p_id_calon_murid;
  if p_list is not null then
    for item in select * from jsonb_array_elements(p_list) loop
      insert into public.data_saudara (id_calon_murid, nama_lengkap, jenis_kelamin, tempat_lahir, tanggal_lahir, sekolah, keterangan)
      values (p_id_calon_murid, item->>'namaLengkap', item->>'jenisKelamin', item->>'tempatLahir',
              nullif(item->>'tanggalLahir','')::date, item->>'sekolah', item->>'keterangan');
    end loop;
  end if;
  return jsonb_build_object('success', true);
exception when others then
  return jsonb_build_object('success', false, 'message', sqlerrm);
end; $$;

-- 5.8 Simpan Asal Pendidikan
create or replace function public.rpc_simpan_asal_pendidikan(p_id_calon_murid uuid, p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
begin
  insert into public.asal_pendidikan_murid (id_calon_murid, masuk_sekolah_sebagai, asal_anak, nama_tk,
    lama_belajar, nama_sekolah_asal, kecamatan, kabupaten_kota, tanggal_pindah, dari_kelas, nisn)
  values (p_id_calon_murid, p_payload->>'masukSebagai', p_payload->>'asalAnak', p_payload->>'namaTk',
    nullif(p_payload->>'lamaBelajar','')::numeric, p_payload->>'sekolahAsal', p_payload->>'kecamatan',
    p_payload->>'kabupaten', nullif(p_payload->>'tanggalPindah','')::date,
    nullif(p_payload->>'dariKelas','')::smallint, p_payload->>'nisn')
  on conflict (id_calon_murid) do update set
    masuk_sekolah_sebagai = excluded.masuk_sekolah_sebagai, asal_anak = excluded.asal_anak,
    nama_tk = excluded.nama_tk, lama_belajar = excluded.lama_belajar,
    nama_sekolah_asal = excluded.nama_sekolah_asal, kecamatan = excluded.kecamatan,
    kabupaten_kota = excluded.kabupaten_kota, tanggal_pindah = excluded.tanggal_pindah,
    dari_kelas = excluded.dari_kelas, nisn = excluded.nisn;
  return jsonb_build_object('success', true);
exception when others then
  return jsonb_build_object('success', false, 'message', sqlerrm);
end; $$;

-- 5.9 Simpan Perkembangan Anak
create or replace function public.rpc_simpan_perkembangan(p_id_calon_murid uuid, p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
begin
  insert into public.data_perkembangan_anak (id_calon_murid,
    a_umur_kandungan_bln, a_umur_kandungan_hari, a_jenis_kelahiran, a_kelahiran_alat_bantu,
    a_berat_lahir_kg, a_keterangan_kelahiran, b_riwayat_penyakit, b_riwayat_penyakit_lain,
    b_pernah_operasi, b_penyakit_alergi, b_bentuk_alergi, b_makanan_alergi,
    c_pindah_domisili_jml, c_pindah_domisili_lok, c_lama_ditunggu_tk, c_preferensi_guru,
    c_bantuan_toilet, c_teman_tidur, c_pendamping_belajar, c_bantuan_makan,
    c_kegiatan_les, c_kegiatan_les_lain, c_catatan_kemandirian
  ) values (p_id_calon_murid,
    nullif(p_payload->>'umurKandunganBln','')::int, nullif(p_payload->>'umurKandunganHari','')::int,
    p_payload->>'jenisKelahiran', p_payload->>'alatBantuKelahiran',
    nullif(p_payload->>'beratLahir','')::numeric, p_payload->>'ketKelahiran',
    p_payload->>'riwayatPenyakit', p_payload->>'riwayatPenyakitLain',
    p_payload->>'pernahOperasi', p_payload->>'alergi', p_payload->>'bentukAlergi', p_payload->>'makananAlergi',
    nullif(p_payload->>'jumlahPindah','')::int, p_payload->>'lokasiPindah', p_payload->>'lamaDitunggu',
    p_payload->>'preferensiGuru', p_payload->>'bantuanToilet', p_payload->>'temanTidur',
    p_payload->>'pendampingBelajar', p_payload->>'bantuanMakan',
    p_payload->>'kegiatanLes', p_payload->>'kegiatanLesLain', p_payload->>'catatanKemandirian'
  )
  on conflict (id_calon_murid) do update set
    a_umur_kandungan_bln = excluded.a_umur_kandungan_bln, a_umur_kandungan_hari = excluded.a_umur_kandungan_hari,
    a_jenis_kelahiran = excluded.a_jenis_kelahiran, a_kelahiran_alat_bantu = excluded.a_kelahiran_alat_bantu,
    a_berat_lahir_kg = excluded.a_berat_lahir_kg, a_keterangan_kelahiran = excluded.a_keterangan_kelahiran,
    b_riwayat_penyakit = excluded.b_riwayat_penyakit, b_riwayat_penyakit_lain = excluded.b_riwayat_penyakit_lain,
    b_pernah_operasi = excluded.b_pernah_operasi, b_penyakit_alergi = excluded.b_penyakit_alergi,
    b_bentuk_alergi = excluded.b_bentuk_alergi, b_makanan_alergi = excluded.b_makanan_alergi,
    c_pindah_domisili_jml = excluded.c_pindah_domisili_jml, c_pindah_domisili_lok = excluded.c_pindah_domisili_lok,
    c_lama_ditunggu_tk = excluded.c_lama_ditunggu_tk, c_preferensi_guru = excluded.c_preferensi_guru,
    c_bantuan_toilet = excluded.c_bantuan_toilet, c_teman_tidur = excluded.c_teman_tidur,
    c_pendamping_belajar = excluded.c_pendamping_belajar, c_bantuan_makan = excluded.c_bantuan_makan,
    c_kegiatan_les = excluded.c_kegiatan_les, c_kegiatan_les_lain = excluded.c_kegiatan_les_lain,
    c_catatan_kemandirian = excluded.c_catatan_kemandirian;
  return jsonb_build_object('success', true);
exception when others then
  return jsonb_build_object('success', false, 'message', sqlerrm);
end; $$;

-- 5.10 Simpan Latar Belakang / Motivasi
create or replace function public.rpc_simpan_motivasi(p_id_calon_murid uuid, p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
begin
  insert into public.latar_belakang_motivasi (id_calon_murid, q1_alasan_masuk, q2_harapan_pendidikan,
    q3_waktu_pendampingan, q4_kebiasaan_agama, q5_sikap_menolak_sekolah, q6_peran_ortu,
    q7_pengaruh_selain_ortu, q8_kesiapan_hadir, q9_saran_kritik)
  values (p_id_calon_murid, p_payload->>'alasanMasuk', p_payload->>'harapanPendidikan',
    p_payload->>'waktuPendampingan', p_payload->>'kebiasaanAgama', p_payload->>'sikapMenolak',
    p_payload->>'peranOrtu', p_payload->>'pengaruhSelainOrtu', p_payload->>'kesiapanHadir', p_payload->>'saranKritik')
  on conflict (id_calon_murid) do update set
    q1_alasan_masuk = excluded.q1_alasan_masuk, q2_harapan_pendidikan = excluded.q2_harapan_pendidikan,
    q3_waktu_pendampingan = excluded.q3_waktu_pendampingan, q4_kebiasaan_agama = excluded.q4_kebiasaan_agama,
    q5_sikap_menolak_sekolah = excluded.q5_sikap_menolak_sekolah, q6_peran_ortu = excluded.q6_peran_ortu,
    q7_pengaruh_selain_ortu = excluded.q7_pengaruh_selain_ortu, q8_kesiapan_hadir = excluded.q8_kesiapan_hadir,
    q9_saran_kritik = excluded.q9_saran_kritik;
  return jsonb_build_object('success', true);
exception when others then
  return jsonb_build_object('success', false, 'message', sqlerrm);
end; $$;

-- 5.11 Simpan Kesanggupan Administrasi
create or replace function public.rpc_simpan_administrasi(p_id_calon_murid uuid, p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
begin
  insert into public.kesanggupan_administrasi (id_calon_murid, f10_infaq_pengembangan,
    f10_infaq_pengembangan_lebih, f10_infaq_sarana, f10_infaq_spp, f10_infaq_spp_lebih, f10_uang_seragam)
  values (p_id_calon_murid, p_payload->>'infaqPengembangan',
    nullif(p_payload->>'infaqPengembanganLebih','')::numeric,
    nullif(p_payload->>'infaqSarana','')::numeric,
    case when p_payload->>'infaqSpp' = 'lebih' or p_payload->>'infaqSpp' = '' or p_payload->>'infaqSpp' is null
         then null else (p_payload->>'infaqSpp')::bigint end,
    nullif(p_payload->>'infaqSppLebih','')::numeric,
    nullif(p_payload->>'uangSeragam','')::numeric)
  on conflict (id_calon_murid) do update set
    f10_infaq_pengembangan = excluded.f10_infaq_pengembangan,
    f10_infaq_pengembangan_lebih = excluded.f10_infaq_pengembangan_lebih,
    f10_infaq_sarana = excluded.f10_infaq_sarana, f10_infaq_spp = excluded.f10_infaq_spp,
    f10_infaq_spp_lebih = excluded.f10_infaq_spp_lebih, f10_uang_seragam = excluded.f10_uang_seragam;
  return jsonb_build_object('success', true);
exception when others then
  return jsonb_build_object('success', false, 'message', sqlerrm);
end; $$;

-- 5.12 Catat path berkas bukti pembayaran (file diunggah via Supabase Storage)
create or replace function public.rpc_simpan_berkas(p_id_calon_murid uuid, p_path text)
returns jsonb language plpgsql security definer set search_path = public as $$
begin
  insert into public.berkas_pendaftar (id_calon_murid, bukti_pembayaran_path, updated_at)
  values (p_id_calon_murid, p_path, now())
  on conflict (id_calon_murid) do update set
    bukti_pembayaran_path = excluded.bukti_pembayaran_path, updated_at = now();
  return jsonb_build_object('success', true);
exception when others then
  return jsonb_build_object('success', false, 'message', sqlerrm);
end; $$;

-- 5.13 Helper internal: rangkum seluruh data satu calon murid (dipakai 2 RPC di bawah)
create or replace function public.rpc_bangun_data_lengkap(p_id_calon_murid uuid)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_diri public.data_diri_calon_murid%rowtype;
  v_kes public.kesejahteraan_calon_murid%rowtype;
  v_ayah public.data_ayah%rowtype;
  v_ibu public.data_ibu%rowtype;
  v_wali public.data_wali%rowtype;
  v_asal public.asal_pendidikan_murid%rowtype;
  v_perk public.data_perkembangan_anak%rowtype;
  v_mot public.latar_belakang_motivasi%rowtype;
  v_adm public.kesanggupan_administrasi%rowtype;
  v_saudara jsonb;
begin
  select * into v_diri from public.data_diri_calon_murid where id_calon_murid = p_id_calon_murid;
  select * into v_kes  from public.kesejahteraan_calon_murid where id_calon_murid = p_id_calon_murid;
  select * into v_ayah from public.data_ayah where id_calon_murid = p_id_calon_murid;
  select * into v_ibu  from public.data_ibu where id_calon_murid = p_id_calon_murid;
  select * into v_wali from public.data_wali where id_calon_murid = p_id_calon_murid;
  select * into v_asal from public.asal_pendidikan_murid where id_calon_murid = p_id_calon_murid;
  select * into v_perk from public.data_perkembangan_anak where id_calon_murid = p_id_calon_murid;
  select * into v_mot  from public.latar_belakang_motivasi where id_calon_murid = p_id_calon_murid;
  select * into v_adm  from public.kesanggupan_administrasi where id_calon_murid = p_id_calon_murid;

  select coalesce(jsonb_agg(jsonb_build_object(
      'namaLengkap', s.nama_lengkap, 'jenisKelamin', s.jenis_kelamin,
      'tempatLahir', s.tempat_lahir, 'tanggalLahir', s.tanggal_lahir,
      'sekolah', s.sekolah, 'keterangan', s.keterangan)), '[]'::jsonb) into v_saudara
  from public.data_saudara s where s.id_calon_murid = p_id_calon_murid;

  return jsonb_build_object(
    'idCalonMurid', v_diri.id_calon_murid, 'noPendaftaran', v_diri.no_pendaftaran,
    'nomorPendaftaran', v_diri.no_pendaftaran, 'jenjang', v_diri.jenjang,
    'namaLengkap', v_diri.nama_lengkap_siswa, 'namaPanggilan', v_diri.nama_panggilan,
    'nik', v_diri.nik_siswa, 'noKk', v_diri.no_kk, 'jenisKelamin', v_diri.jenis_kelamin,
    'tempatLahir', v_diri.tempat_lahir_siswa, 'tanggalLahir', v_diri.tanggal_lahir_siswa,
    'anakKe', v_diri.anak_ke, 'jumlahSaudara', v_diri.jumlah_saudara_kandung,
    'alamat', v_diri.alamat, 'rtRw', v_diri.rt_rw, 'kelurahan', v_diri.kelurahan,
    'kecamatan', v_diri.kecamatan, 'kabupaten', v_diri.kabupaten, 'kodepos', v_diri.kodepos,
    'alamatLengkap', trim(both ', ' from concat_ws(', ', v_diri.alamat,
        nullif('RT/RW ' || coalesce(v_diri.rt_rw,''), 'RT/RW '),
        nullif('Kel. ' || coalesce(v_diri.kelurahan,''), 'Kel. '),
        nullif('Kec. ' || coalesce(v_diri.kecamatan,''), 'Kec. '),
        v_diri.kabupaten, v_diri.kodepos)),
    'jarakSekolah', v_diri.jarak_sekolah_km, 'modeTransportasi', v_diri.mode_transportasi,
    'tinggiBadan', v_diri.tinggi_badan, 'beratBadan', v_diri.berat_badan,
    'bahasaSehariHari', v_diri.bahasa_sehari_hari, 'golonganDarah', v_diri.golongan_darah,
    'penyakit', v_diri.penyakit_yang_pernah_diderita,
    'prestasiSekolah', v_diri.prestasi_di_sekolah, 'prestasiLuar', v_diri.prestasi_diluar_sekolah,
    'bertempatTinggalPada', v_diri.bertempat_tinggal_pada, 'mengetahuiSdDari', v_diri.mengetahui_sd_dari,
    'kesejahteraan', jsonb_build_object('jenis', v_kes.jenis_kesejahteraan, 'noKartu', v_kes.no_kartu),
    'ayah', jsonb_build_object('statusHidup', v_ayah.status_hidup, 'namaLengkap', v_ayah.nama_lengkap,
      'nik', v_ayah.nik, 'tempatLahir', v_ayah.tempat_lahir, 'tanggalLahir', v_ayah.tanggal_lahir,
      'pendidikan', v_ayah.pendidikan_terakhir, 'pekerjaan', v_ayah.pekerjaan,
      'instansi', v_ayah.instansi_pekerjaan, 'jabatan', v_ayah.jabatan,
      'alamatInstansi', v_ayah.alamat_instansi, 'noHp', v_ayah.no_hp_wa,
      'jarakInstansi', v_ayah.jarak_rumah_dengan_instansi, 'penghasilan', v_ayah.penghasilan_per_bulan,
      'statusTinggal', v_ayah.status_tempat_tinggal, 'bahasa', v_ayah.bahasa_keseharian,
      'bacaQuran', v_ayah.kemampuan_membaca_alquran),
    'ibu', jsonb_build_object('statusHidup', v_ibu.status_hidup, 'namaLengkap', v_ibu.nama_lengkap,
      'nik', v_ibu.nik, 'tempatLahir', v_ibu.tempat_lahir, 'tanggalLahir', v_ibu.tanggal_lahir,
      'pendidikan', v_ibu.pendidikan_terakhir, 'pekerjaan', v_ibu.pekerjaan,
      'instansi', v_ibu.instansi_pekerjaan, 'jabatan', v_ibu.jabatan,
      'alamatInstansi', v_ibu.alamat_instansi, 'noHp', v_ibu.no_hp_wa,
      'jarakInstansi', v_ibu.jarak_rumah_dengan_instansi, 'penghasilan', v_ibu.penghasilan_per_bulan,
      'statusTinggal', v_ibu.status_tempat_tinggal, 'bahasa', v_ibu.bahasa_keseharian,
      'bacaQuran', v_ibu.kemampuan_membaca_alquran),
    'wali', jsonb_build_object('namaLengkap', v_wali.nama_lengkap, 'nik', v_wali.nik,
      'tempatLahir', v_wali.tempat_lahir, 'tanggalLahir', v_wali.tanggal_lahir,
      'pendidikan', v_wali.pendidikan_terakhir, 'pekerjaan', v_wali.pekerjaan,
      'alamatInstansi', v_wali.alamat_instansi, 'noHp', v_wali.no_hp_wa,
      'alamatTinggal', v_wali.alamat_tempat_tinggal, 'hubungan', v_wali.kaitan_hubungan_keluarga),
    'saudara', v_saudara,
    'asalPendidikan', jsonb_build_object('masukSebagai', v_asal.masuk_sekolah_sebagai,
      'asalAnak', v_asal.asal_anak, 'namaTk', v_asal.nama_tk, 'lamaBelajar', v_asal.lama_belajar,
      'sekolahAsal', v_asal.nama_sekolah_asal, 'kecamatan', v_asal.kecamatan,
      'kabupaten', v_asal.kabupaten_kota, 'tanggalPindah', v_asal.tanggal_pindah,
      'dariKelas', v_asal.dari_kelas, 'nisn', v_asal.nisn),
    'perkembanganAnak', jsonb_build_object(
      'umurKandunganBln', v_perk.a_umur_kandungan_bln, 'umurKandunganHari', v_perk.a_umur_kandungan_hari,
      'jenisKelahiran', v_perk.a_jenis_kelahiran, 'alatBantuKelahiran', v_perk.a_kelahiran_alat_bantu,
      'beratLahir', v_perk.a_berat_lahir_kg, 'ketKelahiran', v_perk.a_keterangan_kelahiran,
      'riwayatPenyakit', v_perk.b_riwayat_penyakit, 'riwayatPenyakitLain', v_perk.b_riwayat_penyakit_lain,
      'pernahOperasi', v_perk.b_pernah_operasi, 'alergi', v_perk.b_penyakit_alergi,
      'bentukAlergi', v_perk.b_bentuk_alergi, 'makananAlergi', v_perk.b_makanan_alergi,
      'jumlahPindah', v_perk.c_pindah_domisili_jml, 'lokasiPindah', v_perk.c_pindah_domisili_lok,
      'lamaDitunggu', v_perk.c_lama_ditunggu_tk, 'preferensiGuru', v_perk.c_preferensi_guru,
      'bantuanToilet', v_perk.c_bantuan_toilet, 'temanTidur', v_perk.c_teman_tidur,
      'pendampingBelajar', v_perk.c_pendamping_belajar, 'bantuanMakan', v_perk.c_bantuan_makan,
      'kegiatanLes', v_perk.c_kegiatan_les, 'kegiatanLesLain', v_perk.c_kegiatan_les_lain,
      'catatanKemandirian', v_perk.c_catatan_kemandirian),
    'motivasi', jsonb_build_object('alasanMasuk', v_mot.q1_alasan_masuk,
      'harapanPendidikan', v_mot.q2_harapan_pendidikan, 'waktuPendampingan', v_mot.q3_waktu_pendampingan,
      'kebiasaanAgama', v_mot.q4_kebiasaan_agama, 'sikapMenolak', v_mot.q5_sikap_menolak_sekolah,
      'peranOrtu', v_mot.q6_peran_ortu, 'pengaruhSelainOrtu', v_mot.q7_pengaruh_selain_ortu,
      'kesiapanHadir', v_mot.q8_kesiapan_hadir, 'saranKritik', v_mot.q9_saran_kritik),
    'infaqPengembangan', v_adm.f10_infaq_pengembangan,
    'infaqPengembanganLebih', v_adm.f10_infaq_pengembangan_lebih,
    'infaqSarana', v_adm.f10_infaq_sarana, 'infaqSpp', v_adm.f10_infaq_spp,
    'infaqSppLebih', v_adm.f10_infaq_spp_lebih, 'uangSeragam', v_adm.f10_uang_seragam
  );
end; $$;

-- 5.14 Wali murid: ambil data lengkap miliknya sendiri (mode edit/resume)
create or replace function public.rpc_get_data_lengkap_by_akun(p_id_akun uuid)
returns jsonb language plpgsql security definer set search_path = public as $$
declare v_id uuid;
begin
  select id_calon_murid into v_id from public.data_diri_calon_murid where id_akun = p_id_akun;
  if not found then
    return jsonb_build_object('success', false, 'message', 'Belum ada data pendaftaran.');
  end if;
  return jsonb_build_object('success', true, 'data', public.rpc_bangun_data_lengkap(v_id));
end; $$;

-- 5.15 Admin saja: ambil data lengkap siapa pun (untuk cetak formulir)
create or replace function public.rpc_get_data_lengkap_admin(p_id_calon_murid uuid, p_no_pendaftaran text)
returns jsonb language plpgsql security definer set search_path = public as $$
declare v_id uuid;
begin
  if auth.role() <> 'authenticated' then
    return jsonb_build_object('success', false, 'message', 'Akses ditolak. Silakan login sebagai admin.');
  end if;
  v_id := p_id_calon_murid;
  if v_id is null and p_no_pendaftaran is not null then
    select id_calon_murid into v_id from public.data_diri_calon_murid where no_pendaftaran = p_no_pendaftaran;
  end if;
  if v_id is null then
    return jsonb_build_object('success', false, 'message', 'Data pendaftar tidak ditemukan.');
  end if;
  return jsonb_build_object('success', true, 'data', public.rpc_bangun_data_lengkap(v_id));
end; $$;

-- 5.16 Surat Komitmen Orang Tua (simpan + tanda tangan base64)
-- Pemetaan payload form komitmen.html (camelCase) → kolom komitmen_orang_tua:
--   noPendaftaran → no_pendaftaran (opsional)
--   namaOrtu → nama_ortu (wajib; dari Bapak/Ibu/Wali + auto-fill data_ayah/ibu/wali)
--   alamat → alamat | noHp → no_hp | hubungan → hubungan (Ayah|Ibu|Wali)
--   namaSiswa → nama_siswa (wajib) | tempatLahirSiswa → tempat_lahir_siswa
--   tanggalLahirSiswa → tanggal_lahir_siswa (opsional, YYYY-MM-DD)
--   kota → kota | tanggalTtd → tanggal_ttd (opsional) | signatureBase64 → signature_base64 (wajib)
create or replace function public.rpc_simpan_komitmen(p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_id bigint;
  v_tgl_lahir date;
  v_tgl_ttd date;
begin
  if coalesce(trim(p_payload->>'namaOrtu'), '') = ''
     or coalesce(trim(p_payload->>'namaSiswa'), '') = ''
     or coalesce(trim(p_payload->>'signatureBase64'), '') = '' then
    return jsonb_build_object('success', false, 'message', 'Nama orang tua, nama siswa, dan tanda tangan wajib diisi.');
  end if;

  begin
  v_tgl_lahir := null;
  if coalesce(trim(p_payload->>'tanggalLahirSiswa'), '') <> '' then
    v_tgl_lahir := (p_payload->>'tanggalLahirSiswa')::date;
  end if;
  v_tgl_ttd := null;
  if coalesce(trim(p_payload->>'tanggalTtd'), '') <> '' then
    v_tgl_ttd := (p_payload->>'tanggalTtd')::date;
  end if;
  exception when others then
    return jsonb_build_object('success', false, 'message', 'Format tanggal tidak valid. Gunakan YYYY-MM-DD.');
  end;

  insert into public.komitmen_orang_tua (
    no_pendaftaran, nama_ortu, alamat, no_hp, hubungan, nama_siswa,
    tempat_lahir_siswa, tanggal_lahir_siswa, kota, tanggal_ttd, signature_base64
  ) values (
    nullif(trim(p_payload->>'noPendaftaran'), ''),
    trim(p_payload->>'namaOrtu'),
    nullif(trim(p_payload->>'alamat'), ''),
    nullif(trim(p_payload->>'noHp'), ''),
    nullif(trim(p_payload->>'hubungan'), ''),
    trim(p_payload->>'namaSiswa'),
    nullif(trim(p_payload->>'tempatLahirSiswa'), ''),
    v_tgl_lahir,
    nullif(trim(p_payload->>'kota'), ''),
    v_tgl_ttd,
    p_payload->>'signatureBase64'
  ) returning id into v_id;

  return jsonb_build_object('success', true, 'id', v_id);
exception when others then
  return jsonb_build_object('success', false, 'message', sqlerrm);
end; $$;

-- 5.17 Daftar calon murid untuk form observasi (tanpa akses langsung ke tabel untuk anon)
create or replace function public.rpc_list_calon_untuk_observasi()
returns jsonb language plpgsql security definer set search_path = public as $$
begin
  return jsonb_build_object(
    'success', true,
    'data', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id_calon_murid', d.id_calon_murid,
        'no_pendaftaran', d.no_pendaftaran,
        'nama_lengkap_siswa', d.nama_lengkap_siswa,
        'tempat_lahir_siswa', d.tempat_lahir_siswa,
        'tanggal_lahir_siswa', d.tanggal_lahir_siswa,
        'jenis_kelamin', d.jenis_kelamin
      ) order by d.no_pendaftaran)
      from public.data_diri_calon_murid d
      where d.no_pendaftaran is not null and trim(d.no_pendaftaran) <> ''
    ), '[]'::jsonb)
  );
end; $$;

-- 5.17b Detail calon murid + ortu untuk form komitmen (auto-fill)
create or replace function public.rpc_get_calon_komitmen_by_no(p_no_pendaftaran text)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_id uuid;
  v_diri public.data_diri_calon_murid%rowtype;
  v_ayah public.data_ayah%rowtype;
  v_ibu public.data_ibu%rowtype;
  v_wali public.data_wali%rowtype;
begin
  if coalesce(trim(p_no_pendaftaran), '') = '' then
    return jsonb_build_object('success', false, 'message', 'No. pendaftaran wajib diisi.');
  end if;
  select * into v_diri from public.data_diri_calon_murid
    where no_pendaftaran = trim(p_no_pendaftaran);
  if not found then
    return jsonb_build_object('success', false, 'message', 'No. pendaftaran tidak ditemukan.');
  end if;
  v_id := v_diri.id_calon_murid;
  select * into v_ayah from public.data_ayah where id_calon_murid = v_id;
  select * into v_ibu from public.data_ibu where id_calon_murid = v_id;
  select * into v_wali from public.data_wali where id_calon_murid = v_id;
  return jsonb_build_object(
    'success', true,
    'data', jsonb_build_object(
      'id_calon_murid', v_diri.id_calon_murid,
      'no_pendaftaran', v_diri.no_pendaftaran,
      'nama_lengkap_siswa', v_diri.nama_lengkap_siswa,
      'tempat_lahir_siswa', v_diri.tempat_lahir_siswa,
      'tanggal_lahir_siswa', v_diri.tanggal_lahir_siswa,
      'jenis_kelamin', v_diri.jenis_kelamin,
      'alamat', v_diri.alamat,
      'rt_rw', v_diri.rt_rw,
      'kelurahan', v_diri.kelurahan,
      'kecamatan', v_diri.kecamatan,
      'kabupaten', v_diri.kabupaten,
      'kodepos', v_diri.kodepos,
      'ayah', case when v_ayah.id_calon_murid is null then null else jsonb_build_object(
        'nama_lengkap', v_ayah.nama_lengkap,
        'no_hp_wa', v_ayah.no_hp_wa
      ) end,
      'ibu', case when v_ibu.id_calon_murid is null then null else jsonb_build_object(
        'nama_lengkap', v_ibu.nama_lengkap,
        'no_hp_wa', v_ibu.no_hp_wa
      ) end,
      'wali', case when v_wali.id_calon_murid is null then null else jsonb_build_object(
        'nama_lengkap', v_wali.nama_lengkap,
        'no_hp_wa', v_wali.no_hp_wa
      ) end
    )
  );
end; $$;

-- 5.18 Simpan satu baris penilaian observasi
create or replace function public.rpc_simpan_hasil_observasi(p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare v_id bigint;
begin
  if coalesce(p_payload->>'no_pendaftaran','') = '' or coalesce(p_payload->>'penguji','') = '' then
    return jsonb_build_object('success', false, 'message', 'No. pendaftaran dan nama penguji wajib diisi.');
  end if;
  if not exists (
    select 1 from public.data_diri_calon_murid where no_pendaftaran = p_payload->>'no_pendaftaran'
  ) then
    return jsonb_build_object('success', false, 'message', 'No. pendaftaran tidak ditemukan di data SPMB.');
  end if;
  insert into public.hasil_observasi (
    penguji, no_pendaftaran, nama_siswa, ttl, usia, jenis_kelamin,
    skor_abjad, ket_abjad, skor_bilangan, ket_bilangan,
    skor_motorik_kasar, ket_motorik_kasar, skor_motorik_halus, ket_motorik_halus,
    skor_baca_arab, ket_baca_arab, skor_hafalan, ket_hafalan
  ) values (
    p_payload->>'penguji', p_payload->>'no_pendaftaran',
    p_payload->>'nama_siswa', p_payload->>'ttl', p_payload->>'usia', p_payload->>'jenis_kelamin',
    nullif(p_payload->>'skor_abjad','')::smallint, nullif(p_payload->>'ket_abjad',''),
    nullif(p_payload->>'skor_bilangan','')::smallint, nullif(p_payload->>'ket_bilangan',''),
    nullif(p_payload->>'skor_motorik_kasar','')::smallint, nullif(p_payload->>'ket_motorik_kasar',''),
    nullif(p_payload->>'skor_motorik_halus','')::smallint, nullif(p_payload->>'ket_motorik_halus',''),
    nullif(p_payload->>'skor_baca_arab','')::smallint, nullif(p_payload->>'ket_baca_arab',''),
    nullif(p_payload->>'skor_hafalan','')::smallint, nullif(p_payload->>'ket_hafalan','')
  ) returning id into v_id;
  return jsonb_build_object('success', true, 'id', v_id);
exception when others then
  return jsonb_build_object('success', false, 'message', sqlerrm);
end; $$;

-- =====================================================================
-- 6. GRANT EXECUTE (hanya ini yang boleh dipanggil anon dari form publik)
-- =====================================================================
grant execute on function public.rpc_signup(text,text,text,text,text) to anon, authenticated;
grant execute on function public.rpc_login(text,text) to anon, authenticated;
grant execute on function public.rpc_simpan_data_diri(uuid,jsonb) to anon, authenticated;
grant execute on function public.rpc_simpan_ortu(text,uuid,jsonb) to anon, authenticated;
grant execute on function public.rpc_simpan_wali(uuid,jsonb) to anon, authenticated;
grant execute on function public.rpc_simpan_kesejahteraan(uuid,jsonb) to anon, authenticated;
grant execute on function public.rpc_simpan_saudara(uuid,jsonb) to anon, authenticated;
grant execute on function public.rpc_simpan_asal_pendidikan(uuid,jsonb) to anon, authenticated;
grant execute on function public.rpc_simpan_perkembangan(uuid,jsonb) to anon, authenticated;
grant execute on function public.rpc_simpan_motivasi(uuid,jsonb) to anon, authenticated;
grant execute on function public.rpc_simpan_administrasi(uuid,jsonb) to anon, authenticated;
grant execute on function public.rpc_simpan_berkas(uuid,text) to anon, authenticated;
grant execute on function public.rpc_get_data_lengkap_by_akun(uuid) to anon, authenticated;
grant execute on function public.rpc_get_data_lengkap_admin(uuid,text) to authenticated;
grant execute on function public.rpc_simpan_komitmen(jsonb) to anon, authenticated;
grant execute on function public.rpc_list_calon_untuk_observasi() to anon, authenticated;
grant execute on function public.rpc_get_calon_komitmen_by_no(text) to anon, authenticated;
grant execute on function public.rpc_simpan_hasil_observasi(jsonb) to anon, authenticated;

-- =====================================================================
-- 7. STORAGE: bucket untuk bukti pembayaran
--    Jika INSERT ke storage.buckets gagal karena hak akses, buat bucket
--    "berkas-ppdb" (private) lewat Dashboard > Storage > New bucket,
--    lalu jalankan HANYA bagian "create policy" di bawah ini.
-- =====================================================================
insert into storage.buckets (id, name, public)
values ('berkas-ppdb', 'berkas-ppdb', false)
on conflict (id) do nothing;

drop policy if exists "anon_upload_berkas" on storage.objects;
create policy "anon_upload_berkas" on storage.objects for insert to anon
  with check (bucket_id = 'berkas-ppdb');

drop policy if exists "admin_read_berkas" on storage.objects;
create policy "admin_read_berkas" on storage.objects for select to authenticated
  using (bucket_id = 'berkas-ppdb');

-- =====================================================================
-- 8. OPSIONAL — fallback REST di browser bila RPC belum di-deploy
--    (Jalur utama tetap RPC SECURITY DEFINER. Bagian ini hanya cadangan.)
-- =====================================================================
drop policy if exists "anon_select_calon_list" on public.data_diri_calon_murid;
create policy "anon_select_calon_list" on public.data_diri_calon_murid
  for select to anon
  using (no_pendaftaran is not null and trim(no_pendaftaran) <> '');

drop policy if exists "anon_select_ayah_komitmen" on public.data_ayah;
create policy "anon_select_ayah_komitmen" on public.data_ayah
  for select to anon using (true);

drop policy if exists "anon_select_ibu_komitmen" on public.data_ibu;
create policy "anon_select_ibu_komitmen" on public.data_ibu
  for select to anon using (true);

drop policy if exists "anon_select_wali_komitmen" on public.data_wali;
create policy "anon_select_wali_komitmen" on public.data_wali
  for select to anon using (true);

drop policy if exists "anon_insert_hasil_observasi" on public.hasil_observasi;
create policy "anon_insert_hasil_observasi" on public.hasil_observasi
  for insert to anon with check (true);

-- =====================================================================
-- SELESAI. Langkah manual yang masih harus dilakukan di Dashboard:
-- 1. Authentication > Users > Add user → buat 1 akun admin (email + password).
--    Email ini harus sama persis dengan ADMIN_EMAIL di spmb.html.
-- 2. Pastikan bucket "berkas-ppdb" ada di menu Storage (lihat bagian 7 di atas).
-- =====================================================================
