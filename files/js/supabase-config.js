/**
 * Konfigurasi Supabase terpusat — SPMB & Observasi SDIT Al-Madinah Nogosari.
 * Publishable key aman untuk dipakai di browser; jangan taruh service_role di sini.
 */
(function (global) {
  const SUPABASE_URL = 'https://esrwgdvxzpazhvvdcwgn.supabase.co';
  const SUPABASE_PUBLISHABLE_KEY = 'sb_publishable_9KpF5rSYL5W21ZSQnLhaQw_QR6fcJJ8';

  global.SPMB_SUPABASE = Object.freeze({
    url: SUPABASE_URL,
    publishableKey: SUPABASE_PUBLISHABLE_KEY,
  });

  global.getSupabaseRestHeaders = function getSupabaseRestHeaders() {
    return {
      apikey: SUPABASE_PUBLISHABLE_KEY,
      Authorization: 'Bearer ' + SUPABASE_PUBLISHABLE_KEY,
      'Content-Type': 'application/json',
      Accept: 'application/json',
    };
  };

  global.getSupabaseClient = function getSupabaseClient() {
    if (!global.supabase || typeof global.supabase.createClient !== 'function') {
      throw new Error('Library @supabase/supabase-js belum dimuat. Sertakan script CDN sebelum supabase-config.js.');
    }
    if (global._spmbSupabaseClientUrl && global._spmbSupabaseClientUrl !== SUPABASE_URL) {
      global._spmbSupabaseClient = null;
    }
    if (!global._spmbSupabaseClient) {
      global._spmbSupabaseClient = global.supabase.createClient(
        SPMB_SUPABASE.url,
        SPMB_SUPABASE.publishableKey,
        {
          auth: { persistSession: false, autoRefreshToken: false },
          global: {
            headers: { 'X-Client-Info': 'spmb-portal-static' },
          },
        }
      );
      global._spmbSupabaseClientUrl = SUPABASE_URL;
    }
    return global._spmbSupabaseClient;
  };
})(window);