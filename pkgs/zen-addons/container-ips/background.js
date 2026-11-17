// Container IPs: every container (Auto Containers' tmp_N ones and named ones) exits
// through its own Mullvad server. Mullvad runs a SOCKS5 proxy on each relay, reachable
// only from inside the tunnel; going through one makes the traffic exit at that relay.
// The pool is the relays in the country the VPN is connected to right now, minus the
// relay the tunnel itself exits from (that IP is what the default container uses).
//
// Not on Mullvad (or its API unreachable) -> no proxying at all; if a relay's proxy is
// down, the request falls back to direct, i.e. the tunnel's own exit IP.
'use strict';

const CHECK_URL = 'https://am.i.mullvad.net/json';
const RELAYS_URL = 'https://api.mullvad.net/www/relays/wireguard/';
const REFRESH_MS = 60 * 1000;
const RELAYS_MAX_AGE_MS = 6 * 60 * 60 * 1000;
const SOCKS_PORT = 1080;

let relayList = null; // full Mullvad relay list (cached)
let relayListAt = 0;
let exitKey = null;   // "<country>|<exit relay>" the tunnel was on at the last check
let pool = [];        // socks hostnames to hand out
const assigned = new Map(); // cookieStoreId -> socks hostname

async function getJSON(url) {
  const res = await fetch(url, { cache: 'no-store', credentials: 'omit' });
  if (!res.ok) throw new Error(`${url}: HTTP ${res.status}`);
  return res.json();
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
    exitKey = null; pool = []; assigned.clear();
    return;
  }
  const exitRelay = me.mullvad_exit_ip_hostname || '';
  const key = `${me.country}|${exitRelay}`;
  if (key === exitKey && pool.length) return;

  try {
    if (!relayList || Date.now() - relayListAt > RELAYS_MAX_AGE_MS) {
      relayList = await getJSON(RELAYS_URL);
      relayListAt = Date.now();
    }
  } catch (e) {
    if (!relayList) return;
  }
  const inCountry = relayList.filter((r) => r.active && r.socks_name && r.country_name === me.country);
  const others = inCountry.filter((r) => r.hostname !== exitRelay);
  pool = (others.length ? others : inCountry).map((r) => r.socks_name);
  // a different country or exit means old assignments may point elsewhere: redo them
  if (exitKey !== null && !exitKey.startsWith(`${me.country}|`)) assigned.clear();
  for (const [id, host] of assigned) if (!pool.includes(host)) assigned.delete(id);
  exitKey = key;
  console.info(`[container-ips] ${me.country} via ${exitRelay}: ${pool.length} relays`);
}

// least-used relay first, so containers only share an IP once every relay is taken
function relayFor(cookieStoreId) {
  let host = assigned.get(cookieStoreId);
  if (host) return host;
  const uses = new Map(pool.map((h) => [h, 0]));
  for (const h of assigned.values()) if (uses.has(h)) uses.set(h, uses.get(h) + 1);
  const min = Math.min(...uses.values());
  const least = pool.filter((h) => uses.get(h) === min);
  host = least[Math.floor(Math.random() * least.length)];
  assigned.set(cookieStoreId, host);
  return host;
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
