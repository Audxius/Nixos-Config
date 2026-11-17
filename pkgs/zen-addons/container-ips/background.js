// Container IPs: every container (Auto Containers' tmp_N ones and named ones) exits
// through its own Mullvad server. Mullvad runs a SOCKS5 proxy on each relay, reachable
// only from inside the tunnel; going through one makes the traffic exit at that relay.
//
// Pool = every active Mullvad relay, ordered nearest-first from where the tunnel exits:
// relays in the same country first, then the closest other countries, out to the whole
// network. Each new container gets the nearest relay no other container is using, so
// containers only share an IP once every relay in the world is taken. The relay the
// tunnel itself exits from (= the default container's IP) is handed out last.
//
// Not on Mullvad (or its API unreachable) -> no proxying at all; if a relay's proxy is
// down, the request falls back to direct, i.e. the tunnel's own exit IP.
'use strict';

const CHECK_URL = 'https://am.i.mullvad.net/json';
const RELAYS_URL = 'https://api.mullvad.net/www/relays/wireguard/'; // socks hostnames
const LOCATIONS_URL = 'https://api.mullvad.net/app/v1/relays'; // city coordinates
const REFRESH_MS = 60 * 1000;
const RELAYS_MAX_AGE_MS = 6 * 60 * 60 * 1000;
const SOCKS_PORT = 1080;

let relays = null; // [{ socks, hostname, country, lat, lon }]
let relaysAt = 0;
let exitKey = null; // relay the tunnel exited from at the last check
let exitCountry = null;
let pool = []; // socks hostnames, nearest first
const assigned = new Map(); // cookieStoreId -> socks hostname

async function getJSON(url) {
  const res = await fetch(url, { cache: 'no-store', credentials: 'omit' });
  if (!res.ok) throw new Error(`${url}: HTTP ${res.status}`);
  return res.json();
}

async function loadRelays() {
  const [list, app] = await Promise.all([getJSON(RELAYS_URL), getJSON(LOCATIONS_URL)]);
  const loc = app.locations || {};
  return list
    .filter((r) => r.active && r.socks_name)
    .map((r) => {
      const l = loc[`${r.country_code}-${r.city_code}`] || {};
      return { socks: r.socks_name, hostname: r.hostname, country: r.country_name, lat: l.latitude, lon: l.longitude };
    });
}

function distanceKm(lat1, lon1, lat2, lon2) {
  if ([lat1, lon1, lat2, lon2].some((v) => typeof v !== 'number')) return 1e9; // unknown: last
  const rad = Math.PI / 180;
  const a =
    Math.sin(((lat2 - lat1) * rad) / 2) ** 2 +
    Math.cos(lat1 * rad) * Math.cos(lat2 * rad) * Math.sin(((lon2 - lon1) * rad) / 2) ** 2;
  return 12742 * Math.asin(Math.sqrt(a));
}

async function refresh() {
  let me;
  try {
    me = await getJSON(CHECK_URL);
  } catch (e) {
    return; // offline / blocked: keep the last known state
  }
  if (!me.mullvad_exit_ip) {
    if (exitKey !== null) console.info('[container-ips] not on Mullvad, proxying off');
    exitKey = null;
    pool = [];
    assigned.clear();
    return;
  }
  const exitRelay = me.mullvad_exit_ip_hostname || me.ip;
  const stale = !relays || Date.now() - relaysAt > RELAYS_MAX_AGE_MS;
  if (exitRelay === exitKey && pool.length && !stale) return;

  if (stale) {
    try {
      relays = await loadRelays();
      relaysAt = Date.now();
    } catch (e) {
      if (!relays) return;
    }
  }
  const ranked = relays
    .map((r) => ({
      socks: r.socks,
      key: [
        r.hostname === exitRelay ? 2 : r.country === me.country ? 0 : 1, // own exit last, own country first
        distanceKm(me.latitude, me.longitude, r.lat, r.lon),
        Math.random(), // spread containers over same-city relays
      ],
    }))
    .sort((a, b) => a.key[0] - b.key[0] || a.key[1] - b.key[1] || a.key[2] - b.key[2]);
  pool = ranked.map((r) => r.socks);

  // moved to another country -> containers follow to relays near the new exit
  if (exitKey !== null && me.country !== exitCountry) assigned.clear();
  for (const [id, host] of assigned) if (!pool.includes(host)) assigned.delete(id);
  exitCountry = me.country;
  exitKey = exitRelay;
  console.info(`[container-ips] ${me.country} via ${exitRelay}: ${pool.length} relays, nearest first`);
}

// nearest relay among the least-used ones
function relayFor(cookieStoreId) {
  let host = assigned.get(cookieStoreId);
  if (host) return host;
  const uses = new Map();
  for (const h of assigned.values()) uses.set(h, (uses.get(h) || 0) + 1);
  let best = null;
  let bestUses = Infinity;
  for (const h of pool) {
    const u = uses.get(h) || 0;
    if (u < bestUses) {
      best = h;
      bestUses = u;
      if (u === 0) break; // pool is nearest-first: first unused relay wins
    }
  }
  assigned.set(cookieStoreId, best);
  return best;
}

browser.proxy.onRequest.addListener(
  (req) => {
    const id = req.cookieStoreId;
    if (!pool.length || !id || id === 'firefox-default' || id === 'firefox-private') {
      return { type: 'direct' };
    }
    return [
      { type: 'socks', host: relayFor(id), port: SOCKS_PORT, proxyDNS: true, failoverTimeout: 5 },
      { type: 'direct' },
    ];
  },
  { urls: ['<all_urls>'] },
);

browser.proxy.onError.addListener((e) => console.warn('[container-ips] proxy error:', e.message));
browser.contextualIdentities.onRemoved.addListener(({ contextualIdentity }) =>
  assigned.delete(contextualIdentity.cookieStoreId),
);

refresh();
setInterval(refresh, REFRESH_MS);
