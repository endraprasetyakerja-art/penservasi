/**
 * Pemanggilan RPC + fallback REST + diagnosa error jaringan / PostgREST.
 */
(function (global) {
  const CALON_MURID_SELECT =
    'id_calon_murid,no_pendaftaran,nama_lengkap_siswa,nama_panggilan,nik_siswa,' +
    'tempat_lahir_siswa,tanggal_lahir_siswa,jenis_kelamin,alamat,rt_rw,kelurahan,kecamatan,kabupaten,kodepos';

  function isNetworkFetchError(err) {
    if (!err) return false;
    const msg = (err.message || String(err)).toLowerCase();
    return err instanceof TypeError || msg.includes('failed to fetch') || msg.includes('networkerror');
  }

  function isRpcUnavailableError(error) {
    if (!error) return false;
    const code = String(error.code || error.details?.code || '').toUpperCase();
    const msg = String(error.message || '').toLowerCase();
    const status = error.status || error.details?.status || error.details?.statusCode;
    return (
      code === 'PGRST202' ||
      status === 404 ||
      /could not find the function|function.*not found|404/.test(msg)
    );
  }

  function diagnoseNetworkError(err, requestUrl) {
    const hints = [];
    if (typeof navigator !== 'undefined' && navigator.onLine === false) {
      hints.push('Perangkat terdeteksi offline.');
    }
    hints.push('Periksa URL proyek (form spmb sd: esrwgdvxzpazhvvdcwgn).');
    hints.push('Periksa koneksi internet, firewall, VPN, atau AdBlock.');
    if (requestUrl) hints.push('Endpoint: ' + requestUrl);
    const base = global.SupabaseUi && global.SupabaseUi.formatSupabaseError
      ? global.SupabaseUi.formatSupabaseError(err, null)
      : (err && err.message) || 'Failed to fetch';
    return {
      message: base + (hints.length ? ' | Petunjuk: ' + hints.join(' ') : ''),
      code: 'NETWORK_ERROR',
      details: { original: err && err.message, requestUrl: requestUrl || null },
    };
  }

  async function probeRestReachable() {
    const cfg = global.SPMB_SUPABASE;
    if (!cfg) return null;
    const url = cfg.url.replace(/\/$/, '') + '/rest/v1/';
    try {
      const res = await fetch(url, {
        method: 'HEAD',
        headers: global.getSupabaseRestHeaders(),
      });
      return { ok: res.ok || res.status === 401 || res.status === 404, status: res.status, url: url };
    } catch (e) {
      return { ok: false, status: 0, url: url, error: e.message };
    }
  }

  async function enrichPostgrestError(error, requestUrl) {
    if (!error) return error;
    if (isNetworkFetchError(error)) {
      const probe = await probeRestReachable();
      const net = diagnoseNetworkError(error, requestUrl);
      if (probe && !probe.ok) {
        net.message += ' | Probe REST gagal (status ' + probe.status + '). Cek typo URL Supabase.';
      } else if (probe && probe.ok) {
        net.message += ' | Host Supabase terjangkau (HTTP ' + probe.status + ').';
      }
      return net;
    }
    const status = error.status || error.statusCode;
    const code = error.code || '';
    let msg = global.SupabaseUi.formatSupabaseError(error, null);
    if (status) msg = '[' + status + '] ' + msg;
    if (code) msg = '(' + code + ') ' + msg;
    if (requestUrl) msg += ' | ' + requestUrl;
    return { message: msg, code: code || 'POSTGREST_ERROR', details: error };
  }

  async function callRpc(sb, functionName, params) {
    const cfg = global.SPMB_SUPABASE || {};
    const requestUrl = (cfg.url || '').replace(/\/$/, '') + '/rest/v1/rpc/' + functionName;
    try {
      const { data, error } = await sb.rpc(functionName, params || {});
      if (error) {
        const enriched = await enrichPostgrestError(error, requestUrl);
        enriched.rpcUnavailable = isRpcUnavailableError(enriched.details || error);
        return { data: null, error: enriched };
      }
      return { data: data, error: null };
    } catch (err) {
      const enriched = await enrichPostgrestError(err, requestUrl);
      enriched.rpcUnavailable = isRpcUnavailableError(err);
      return { data: null, error: enriched };
    }
  }

  /**
   * Fallback: SELECT langsung ke public.data_diri_calon_murid (butuh RPC atau kebijakan RLS anon_select_calon_list).
   */
  async function fetchCalonMuridFromTable(sb) {
    const { data, error } = await sb
      .from('data_diri_calon_murid')
      .select(CALON_MURID_SELECT)
      .not('no_pendaftaran', 'is', null)
      .neq('no_pendaftaran', '')
      .order('no_pendaftaran', { ascending: true });

    if (error) {
      const enriched = await enrichPostgrestError(
        error,
        (global.SPMB_SUPABASE.url || '') + '/rest/v1/data_diri_calon_murid'
      );
      return { ok: false, list: [], error: enriched };
    }
    return { ok: true, list: data || [], error: null, via: 'rest_table' };
  }

  async function fetchCalonMuridFromRestRaw(limit) {
    const cfg = global.SPMB_SUPABASE;
    if (!cfg) return { ok: false, list: [], error: { message: 'Konfigurasi Supabase belum ada.' } };
    const select = encodeURIComponent(CALON_MURID_SELECT);
    const url =
      cfg.url.replace(/\/$/, '') +
      '/rest/v1/data_diri_calon_murid?select=' + select +
      '&no_pendaftaran=not.is.null&order=no_pendaftaran.asc' +
      (limit ? '&limit=' + limit : '');
    try {
      const res = await fetch(url, { headers: global.getSupabaseRestHeaders() });
      const text = await res.text();
      let body;
      try { body = JSON.parse(text); } catch (_) { body = text; }
      if (!res.ok) {
        return {
          ok: false,
          list: [],
          error: {
            message: '[' + res.status + '] ' + (body.message || body.hint || text),
            status: res.status,
            body: body,
          },
          via: 'rest_raw',
        };
      }
      return { ok: true, list: Array.isArray(body) ? body : [], error: null, via: 'rest_raw' };
    } catch (e) {
      return { ok: false, list: [], error: diagnoseNetworkError(e, url), via: 'rest_raw' };
    }
  }

  async function fetchCalonMuridByNo(sb, noPendaftaran) {
    const no = String(noPendaftaran || '').trim();
    if (!no) return { ok: false, data: null, error: { message: 'No. pendaftaran kosong.' } };
    const { data, error } = await sb
      .from('data_diri_calon_murid')
      .select(CALON_MURID_SELECT)
      .eq('no_pendaftaran', no)
      .maybeSingle();
    if (error) {
      return { ok: false, data: null, error: await enrichPostgrestError(error, null) };
    }
    if (!data) return { ok: false, data: null, error: { message: 'No. pendaftaran tidak ditemukan.' } };

    const id = data.id_calon_murid;
    const ortu = { ayah: null, ibu: null, wali: null };
    const [{ data: ayah }, { data: ibu }, { data: wali }] = await Promise.all([
      sb.from('data_ayah').select('nama_lengkap,no_hp_wa').eq('id_calon_murid', id).maybeSingle(),
      sb.from('data_ibu').select('nama_lengkap,no_hp_wa').eq('id_calon_murid', id).maybeSingle(),
      sb.from('data_wali').select('nama_lengkap,no_hp_wa').eq('id_calon_murid', id).maybeSingle(),
    ]);
    if (ayah) ortu.ayah = ayah;
    if (ibu) ortu.ibu = ibu;
    if (wali) ortu.wali = wali;

    return {
      ok: true,
      data: Object.assign({}, data, ortu),
      error: null,
      via: 'rest_table',
    };
  }

  async function saveHasilObservasi(sb, row) {
    const rpcPayload = {
      penguji: row.penguji,
      no_pendaftaran: row.no_pendaftaran,
      nama_siswa: row.nama_siswa,
      ttl: row.ttl,
      usia: row.usia,
      jenis_kelamin: row.jenis_kelamin,
      skor_abjad: row.skor_abjad != null ? String(row.skor_abjad) : '',
      ket_abjad: row.ket_abjad || '',
      skor_bilangan: row.skor_bilangan != null ? String(row.skor_bilangan) : '',
      ket_bilangan: row.ket_bilangan || '',
      skor_motorik_kasar: row.skor_motorik_kasar != null ? String(row.skor_motorik_kasar) : '',
      ket_motorik_kasar: row.ket_motorik_kasar || '',
      skor_motorik_halus: row.skor_motorik_halus != null ? String(row.skor_motorik_halus) : '',
      ket_motorik_halus: row.ket_motorik_halus || '',
      skor_baca_arab: row.skor_baca_arab != null ? String(row.skor_baca_arab) : '',
      ket_baca_arab: row.ket_baca_arab || '',
      skor_hafalan: row.skor_hafalan != null ? String(row.skor_hafalan) : '',
      ket_hafalan: row.ket_hafalan || '',
    };

    const rpcRes = await callRpc(sb, 'rpc_simpan_hasil_observasi', { p_payload: rpcPayload });
    if (!rpcRes.error) {
      const parsed = global.SupabaseUi.describeResult(null, rpcRes.data);
      if (parsed.ok) return { ok: true, data: rpcRes.data, via: 'rpc' };
    }
    const rpcMissing = rpcRes.error && rpcRes.error.rpcUnavailable;
    if (!rpcMissing && rpcRes.error) {
      return { ok: false, error: rpcRes.error, via: 'rpc' };
    }

    const insertRow = {
      penguji: row.penguji,
      no_pendaftaran: row.no_pendaftaran,
      nama_siswa: row.nama_siswa,
      ttl: row.ttl,
      usia: row.usia,
      jenis_kelamin: row.jenis_kelamin,
      skor_abjad: row.skor_abjad,
      ket_abjad: row.ket_abjad || null,
      skor_bilangan: row.skor_bilangan,
      ket_bilangan: row.ket_bilangan || null,
      skor_motorik_kasar: row.skor_motorik_kasar,
      ket_motorik_kasar: row.ket_motorik_kasar || null,
      skor_motorik_halus: row.skor_motorik_halus,
      ket_motorik_halus: row.ket_motorik_halus || null,
      skor_baca_arab: row.skor_baca_arab,
      ket_baca_arab: row.ket_baca_arab || null,
      skor_hafalan: row.skor_hafalan,
      ket_hafalan: row.ket_hafalan || null,
    };

    const { data, error } = await sb.from('hasil_observasi').insert(insertRow).select('id').single();
    if (error) {
      return {
        ok: false,
        error: await enrichPostgrestError(error, null),
        via: 'rest_insert',
        hint: 'Jalankan RPC rpc_simpan_hasil_observasi di SQL atau kebijakan RLS insert pada hasil_observasi.',
      };
    }
    return { ok: true, data: { success: true, id: data && data.id }, via: 'rest_insert' };
  }

  async function fetchRestTableDiagnostic(table, select) {
    const cfg = global.SPMB_SUPABASE;
    const q = encodeURIComponent(select || 'no_pendaftaran,nama_lengkap_siswa');
    const url = cfg.url.replace(/\/$/, '') + '/rest/v1/' + table + '?select=' + q + '&limit=1';
    try {
      const res = await fetch(url, { headers: global.getSupabaseRestHeaders() });
      const text = await res.text();
      let body;
      try { body = JSON.parse(text); } catch (_) { body = text; }
      return {
        ok: res.ok,
        status: res.status,
        url: url,
        body: body,
        hint: res.ok
          ? 'REST SELECT berhasil.'
          : 'REST ditolak — aktifkan RPC atau kebijakan anon_select_calon_list di SQL.',
      };
    } catch (e) {
      return { ok: false, status: 0, url: url, error: e.message, hint: diagnoseNetworkError(e, url).message };
    }
  }

  global.SupabaseRpc = {
    CALON_MURID_SELECT,
    callRpc,
    probeRestReachable,
    fetchRestTableDiagnostic,
    fetchCalonMuridFromTable,
    fetchCalonMuridFromRestRaw,
    fetchCalonMuridByNo,
    saveHasilObservasi,
    isNetworkFetchError,
    isRpcUnavailableError,
    diagnoseNetworkError,
  };
})(window);