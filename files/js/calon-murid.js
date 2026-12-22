/**
 * Muat daftar & detail calon murid dari public.data_diri_calon_murid (RPC utama, REST fallback).
 */
(function (global) {
  function bersih(v) {
    if (v === null || v === undefined) return '';
    const t = String(v).trim();
    return (t === '' || t === '-' || t.toUpperCase() === 'EMPTY') ? '' : t;
  }

  function formatDateInput(v) {
    const t = bersih(v);
    const m = t.match(/^(\d{4})-(\d{1,2})-(\d{1,2})/);
    return m ? m[1] + '-' + String(m[2]).padStart(2, '0') + '-' + String(m[3]).padStart(2, '0') : '';
  }

  function gabungAlamat(d) {
    if (!d) return '';
    const parts = [
      d.alamat,
      d.rt_rw ? 'RT/RW ' + d.rt_rw : '',
      d.kelurahan,
      d.kecamatan,
      d.kabupaten,
      d.kodepos ? 'Kode Pos ' + d.kodepos : '',
    ].map(bersih).filter(Boolean);
    return parts.join(', ');
  }

  function fillIfEmpty(inputId, value) {
    const el = document.getElementById(inputId);
    if (!el || bersih(value) === '') return;
    if (bersih(el.value) !== '') return;
    if (el.tagName === 'SELECT') {
      const found = Array.from(el.options).some(function (o) { return o.value === value; });
      if (found) el.value = value;
    } else {
      el.value = value;
    }
  }

  function labelPendaftaran(row) {
    const no = bersih(row.no_pendaftaran);
    const nama = bersih(row.nama_lengkap_siswa) || '(tanpa nama)';
    return no + ' — ' + nama;
  }

  function filterCalonList(list, query) {
    const q = bersih(query).toLowerCase();
    if (!q) return list;
    return list.filter(function (row) {
      const no = bersih(row.no_pendaftaran).toLowerCase();
      const nama = bersih(row.nama_lengkap_siswa).toLowerCase();
      return no.includes(q) || nama.includes(q) || labelPendaftaran(row).toLowerCase().includes(q);
    });
  }

  function findByNo(list, no) {
    const target = bersih(no);
    return list.find(function (row) { return bersih(row.no_pendaftaran) === target; });
  }

  function normalizeListFromRpc(data) {
    return (data && data.data) ? data.data : [];
  }

  async function loadCalonMuridList(sb, statusEl) {
    const { data, error } = await global.SupabaseRpc.callRpc(sb, 'rpc_list_calon_untuk_observasi', {});
    if (!error) {
      const parsed = global.SupabaseUi.describeResult(null, data);
      if (parsed.ok) {
        const list = normalizeListFromRpc(data);
        return { ok: true, list: list, message: '', via: 'rpc' };
      }
    }

    const useFallback = error && (error.rpcUnavailable || global.SupabaseRpc.isRpcUnavailableError(error.details));
    if (error && !useFallback) {
      const msg = error.message;
      if (statusEl) global.SupabaseUi.setInlineStatus(statusEl, msg, 'error');
      return { ok: false, list: [], message: msg };
    }

    let fb = await global.SupabaseRpc.fetchCalonMuridFromTable(sb);
    if (!fb.ok) {
      fb = await global.SupabaseRpc.fetchCalonMuridFromRestRaw();
    }

    if (!fb.ok) {
      const msg =
        (error ? error.message + ' | ' : '') +
        'Fallback REST gagal: ' + (fb.error && fb.error.message ? fb.error.message : 'unknown') +
        ' — Jalankan supabase_setup_spmb_komitmen.sql (RPC) atau kebijakan anon_select_calon_list.';
      if (statusEl) global.SupabaseUi.setInlineStatus(statusEl, msg, 'error');
      return { ok: false, list: [], message: msg };
    }

    const note =
      (fb.list.length ? fb.list.length + ' calon murid dimuat via ' + fb.via + ' (fallback). ' : 'Daftar kosong. ') +
      (useFallback ? 'RPC belum tersedia; disarankan deploy fungsi RPC.' : '');
    if (statusEl) global.SupabaseUi.setInlineStatus(statusEl, note, fb.list.length ? 'info' : 'info');
    return { ok: true, list: fb.list, message: note, via: fb.via };
  }

  async function loadKomitmenDetail(sb, noPendaftaran) {
    const no = bersih(noPendaftaran);
    if (!no) return { ok: false, data: null, message: 'No. pendaftaran kosong.' };

    const { data, error } = await global.SupabaseRpc.callRpc(sb, 'rpc_get_calon_komitmen_by_no', {
      p_no_pendaftaran: no,
    });
    if (!error) {
      const parsed = global.SupabaseUi.describeResult(null, data);
      if (parsed.ok) return { ok: true, data: data.data || null, message: '', via: 'rpc' };
    }

    const useFallback = error && (error.rpcUnavailable || global.SupabaseRpc.isRpcUnavailableError(error.details));
    if (error && !useFallback) {
      return { ok: false, data: null, message: error.message };
    }

    const fb = await global.SupabaseRpc.fetchCalonMuridByNo(sb, no);
    if (!fb.ok) {
      return {
        ok: false,
        data: null,
        message:
          (error ? error.message + ' | ' : '') +
          (fb.error && fb.error.message ? fb.error.message : 'Fallback gagal') +
          ' — Deploy rpc_get_calon_komitmen_by_no atau kebijakan RLS SELECT untuk form komitmen.',
      };
    }

    const d = fb.data;
    const mapped = {
      id_calon_murid: d.id_calon_murid,
      no_pendaftaran: d.no_pendaftaran,
      nama_lengkap_siswa: d.nama_lengkap_siswa,
      tempat_lahir_siswa: d.tempat_lahir_siswa,
      tanggal_lahir_siswa: d.tanggal_lahir_siswa,
      alamat: d.alamat,
      rt_rw: d.rt_rw,
      kelurahan: d.kelurahan,
      kecamatan: d.kecamatan,
      kabupaten: d.kabupaten,
      kodepos: d.kodepos,
      ayah: d.ayah,
      ibu: d.ibu,
      wali: d.wali,
    };
    return { ok: true, data: mapped, message: 'Data dimuat via REST (fallback).', via: fb.via };
  }

  function applyKomitmenAutofill(detail, options) {
    options = options || {};
    const onlyEmpty = options.onlyEmpty !== false;
    const set = onlyEmpty ? fillIfEmpty : function (id, val) {
      const el = document.getElementById(id);
      if (el && bersih(val) !== '') el.value = val;
    };

    if (!detail) return;
    set('k_no_pendaftaran', detail.no_pendaftaran);
    set('k_nama_siswa', detail.nama_lengkap_siswa);
    set('k_tempat_lahir', detail.tempat_lahir_siswa);
    set('k_tanggal_lahir', formatDateInput(detail.tanggal_lahir_siswa));

    const alamat = gabungAlamat(detail);
    set('k_alamat', alamat);
    if (bersih(detail.kabupaten)) set('k_kota', detail.kabupaten);

    if (options.penandatangan === 'Bapak' && detail.ayah) {
      set('k_hubungan', 'Ayah');
      set('k_nama_ortu', detail.ayah.nama_lengkap);
      set('k_no_hp', detail.ayah.no_hp_wa);
    } else if (options.penandatangan === 'Ibu' && detail.ibu) {
      set('k_hubungan', 'Ibu');
      set('k_nama_ortu', detail.ibu.nama_lengkap);
      set('k_no_hp', detail.ibu.no_hp_wa);
    } else if (options.penandatangan === 'Wali' && detail.wali) {
      set('k_hubungan', 'Wali');
      set('k_nama_ortu', detail.wali.nama_lengkap);
      set('k_no_hp', detail.wali.no_hp_wa);
    }
  }

  global.CalonMurid = {
    bersih,
    formatDateInput,
    gabungAlamat,
    fillIfEmpty,
    labelPendaftaran,
    filterCalonList,
    findByNo,
    loadCalonMuridList,
    loadKomitmenDetail,
    applyKomitmenAutofill,
  };
})(window);