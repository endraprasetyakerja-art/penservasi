-- =====================================================================
-- SETUP TABEL & RPC SURAT KOMITMEN ORANG TUA
-- Jalankan di Supabase Dashboard → SQL Editor (project: esrwgdvxzpazhvvdcwgn)
-- Aman dijalankan ulang (IF NOT EXISTS / OR REPLACE).
-- =====================================================================

create extension if not exists pgcrypto;

-- Tabel utama (sesuai form komitmen.html + rpc_simpan_komitmen)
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

comment on column public.komitmen_orang_tua.signature_base64 is
  'Data URL PNG base64 dari canvas tanda tangan (contoh: data:image/png;base64,...)';

create index if not exists idx_komitmen_no_daftar on public.komitmen_orang_tua(no_pendaftaran);
create index if not exists idx_komitmen_created on public.komitmen_orang_tua(created_at desc);

-- RLS: anon tidak insert langsung; hanya lewat RPC SECURITY DEFINER
alter table public.komitmen_orang_tua enable row level security;

drop policy if exists "admin_select_komitmen" on public.komitmen_orang_tua;
create policy "admin_select_komitmen" on public.komitmen_orang_tua
  for select to authenticated using (true);

-- RPC simpan (termasuk tanda tangan base64)
create or replace function public.rpc_simpan_komitmen(p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_id bigint;
  v_tgl_lahir date;
  v_tgl_ttd date;
  v_sig text;
begin
  v_sig := coalesce(trim(p_payload->>'signatureBase64'), '');
  if coalesce(trim(p_payload->>'namaOrtu'), '') = ''
     or coalesce(trim(p_payload->>'namaSiswa'), '') = ''
     or v_sig = '' then
    return jsonb_build_object('success', false, 'message', 'Nama orang tua, nama siswa, dan tanda tangan wajib diisi.');
  end if;
  if length(v_sig) < 50 then
    return jsonb_build_object('success', false, 'message', 'Data tanda tangan tidak valid atau terlalu pendek.');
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
    v_sig
  ) returning id into v_id;

  return jsonb_build_object('success', true, 'id', v_id);
exception when others then
  return jsonb_build_object('success', false, 'message', sqlerrm);
end; $$;

grant usage on schema public to anon, authenticated;
grant execute on function public.rpc_simpan_komitmen(jsonb) to anon, authenticated;

-- Verifikasi cepat (opsional, bisa di-comment):
-- select column_name, data_type from information_schema.columns
-- where table_schema = 'public' and table_name = 'komitmen_orang_tua' order by ordinal_position;