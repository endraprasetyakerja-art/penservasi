/**
 * Helper pesan error Supabase / PostgREST untuk ditampilkan di UI.
 */
(function (global) {
  function formatSupabaseError(error, rpcPayload) {
    if (rpcPayload && rpcPayload.success === false && rpcPayload.message) {
      return String(rpcPayload.message);
    }
    if (!error) {
      return 'Terjadi kesalahan. Silakan coba lagi.';
    }
    const msg = error.message || String(error);
    const code = error.code || '';

    if (code === '42501' || /row-level security|violates row-level security|policy/i.test(msg)) {
      return (
        'Akses ditolak (Row Level Security). ' +
        'Untuk form publik, pastikan operasi memakai RPC (SECURITY DEFINER) dan GRANT EXECUTE ke role anon sudah dijalankan di SQL Editor.'
      );
    }
    if (/JWT|Invalid API key|api key/i.test(msg)) {
      return 'Kunci API tidak valid. Periksa URL dan Publishable Key di files/js/supabase-config.js.';
    }
    if (/Could not find the table|relation .* does not exist|PGRST205/i.test(msg)) {
      return 'Tabel tidak ditemukan. Jalankan files/supabase_setup_spmb_komitmen.sql di Supabase SQL Editor.';
    }
    if (/Could not find the function|PGRST202/i.test(msg)) {
      return 'Fungsi RPC belum terpasang. Jalankan ulang skrip SQL terbaru di Supabase.';
    }
    if (/failed to fetch|networkerror|load failed|err_name_not_resolved/i.test(msg)) {
      return (
        'TypeError: Failed to fetch / ERR_NAME_NOT_RESOLVED — host Supabase tidak ditemukan atau diblokir. ' +
        'Pastikan URL: https://esrwgdvxzpazhvvdcwgn.supabase.co (bukan ...hvvdwcwgn). ' +
        'Cek juga internet, VPN/firewall, dan AdBlock.'
      );
    }
    return msg;
  }

  function describeResult(error, data) {
    if (error) {
      return { ok: false, message: formatSupabaseError(error, null) };
    }
    if (data && typeof data === 'object' && data.success === false) {
      return { ok: false, message: formatSupabaseError(null, data) };
    }
    return { ok: true, data: data };
  }

  function setInlineStatus(el, message, type) {
    if (!el) return;
    if (!message) {
      el.style.display = 'none';
      el.textContent = '';
      return;
    }
    el.style.display = 'block';
    const map = {
      error: 'alert alert-danger',
      success: 'alert alert-success',
      info: 'alert alert-info',
    };
    el.className = (map[type] || map.info) + ' mt-2';
    el.textContent = message;
  }

  global.SupabaseUi = {
    formatSupabaseError,
    describeResult,
    setInlineStatus,
  };
})(window);