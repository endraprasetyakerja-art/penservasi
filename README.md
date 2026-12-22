# Portal SPMB & Observasi — SDIT Al-Madinah Nogosari

Aplikasi berupa **file HTML statis** di folder `files/` (tanpa framework). Backend: **Supabase** (PostgreSQL + Auth + Storage + RPC).

**Project ref:** `esrwgdvxzpazhvvdcwgn` → `https://esrwgdvxzpazhvvdcwgn.supabase.co`  
(Konfigurasi aktif hanya di `files/js/supabase-config.js` — jangan typo `...hvvdwcwgn`.)

## Menjalankan di `http://localhost:3000`

Dari folder `D:\penservasi`:

```bat
start-3000.bat
```

atau:

```bat
run-local.cmd
```

atau:

```bash
npm run dev
```

Perintah di atas menjalankan `npx serve` yang melayani folder **`files`** di port **3000**.

Buka di browser:

- Beranda: [http://localhost:3000/](http://localhost:3000/) (`index.html`)
- SPMB: [http://localhost:3000/spmb](http://localhost:3000/spmb) atau `/spmb.html`
- Komitmen: [http://localhost:3000/komitmen](http://localhost:3000/komitmen)
- Observasi: [http://localhost:3000/observasi](http://localhost:3000/observasi)

**Jangan** membuka file lewat `file://` — Supabase dan path script relatif (`js/...`) membutuhkan server HTTP.

## Konfigurasi Supabase (satu sumber)

| File | Isi |
|------|-----|
| `files/js/supabase-config.js` | `SUPABASE_URL`, publishable key, `getSupabaseClient()` |
| `files/js/supabase-errors.js` | `SupabaseUi.formatSupabaseError`, `describeResult`, `setInlineStatus` |
| `files/js/supabase-rpc.js` | `SupabaseRpc.callRpc` + diagnosa `Failed to fetch` |
| `files/js/calon-murid.js` | Muat daftar/detail `data_diri_calon_murid` via RPC |
| `files/serve.json` | Rewrite `/observasi` & `/komitmen`, header MIME untuk `.js` |

Halaman yang memuat modul ini: `spmb.html`, `komitmen.html`, `observasi.html`.  
`index.html` tidak memanggil Supabase (hanya navigasi).

**Keamanan:** Hanya **publishable (anon) key** yang ada di repo. Jangan commit **service_role** key.

## SQL & RLS — cek manual di Supabase Dashboard

1. **SQL Editor** — jalankan seluruh `files/supabase_setup_spmb_komitmen.sql` (aman dijalankan ulang).
2. **Authentication → Users** — buat user admin; email harus sama dengan `ADMIN_EMAIL` di `spmb.html` (login UI dengan username `admin`).
3. **Storage** — pastikan bucket `berkas-ppdb` ada (private); policy upload anon & baca admin ada di skrip SQL.
4. **RLS** — role `anon` **tidak** boleh `SELECT`/`INSERT` langsung ke tabel `public`; form wali/penguji memakai **RPC** `SECURITY DEFINER`. Admin yang sudah login Supabase Auth (`authenticated`) boleh `SELECT` via policy `admin_select`.
5. **Observasi** — butuh RPC baru:
   - `rpc_list_calon_untuk_observasi()`
   - `rpc_simpan_hasil_observasi(jsonb)`
   - Tabel `hasil_observasi` (lihat bagian 3b di skrip SQL).

Jika form gagal dengan pesan RLS / fungsi tidak ditemukan, jalankan ulang bagian GRANT dan definisi RPC di SQL Editor.

**Khusus surat komitmen:** jalankan `files/sql_komitmen_orang_tua_setup.sql` untuk membuat tabel `komitmen_orang_tua`, RPC `rpc_simpan_komitmen`, dan grant (termasuk kolom `signature_base64` untuk tanda tangan PNG).

## Audit akses data (ringkas)

| Halaman | Akses ke Supabase |
|---------|-------------------|
| SPMB wali | RPC: signup, login, simpan data, get by akun; Storage upload `berkas-ppdb` |
| Komitmen | RPC: `rpc_simpan_komitmen` |
| Observasi | RPC: list calon, simpan hasil (bukan `.from()` langsung untuk anon) |
| Admin SPMB | Auth `signInWithPassword` + `.from(...)` select (role authenticated) + RPC `rpc_get_data_lengkap_admin` |

Nama tabel mengikuti skema SQL (snake_case, huruf kecil): `data_diri_calon_murid`, `hasil_observasi`, dll.

## File yang ditambah / diubah (sesi konfigurasi)

| File | Perubahan |
|------|-----------|
| `package.json` | Skrip `npm run dev` → serve port 3000 |
| `start-3000.bat`, `run-local.cmd` | Pintasan Windows (jangan pakai nama `serve.cmd` — bentrok dengan paket npm `serve`) |
| `files/js/supabase-config.js` | **Baru** — URL & key terpusat |
| `files/js/supabase-errors.js` | **Baru** — helper pesan error |
| `files/observasi.html` | Modul JS bersama + RPC observasi + status UI |
| `files/komitmen.html` | Modul JS bersama + error helper |
| `files/spmb.html` | Modul JS bersama + `rpcCall` + pesan error lebih jelas |
| `files/supabase_setup_spmb_komitmen.sql` | Tabel `hasil_observasi` + 2 RPC observasi |
| `README.md` | Dokumentasi ini |

`index.html` tidak diubah (layout beranda tetap).