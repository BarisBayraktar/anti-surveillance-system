// SPDX-License-Identifier: GPL-3.0-or-later
const api = globalThis.browser ?? globalThis.chrome;
const isFirefox = typeof globalThis.browser !== "undefined" && !!api.dns;

const RULESETS = {
  trackers: "Ads, trackers, pixels, brokers, fingerprinting",
  privacy: "Strip tracking params, block ping, drop X-Client-Data",
  cookies: "Cookie blocker: strip third-party cookies (logins in frames still work)",
  anticheat: "Anti-cheat vendors (breaks those games online)",
  drm: "DRM / streaming services (breaks streaming)",
};
const FEATURES = {
  webrtc: "Stop WebRTC IP leaks",
  unwrap: "Unwrap bounce-tracking redirects (google.com/url, l.facebook.com …)",
  cname: "Block CNAME-cloaked trackers",
};
const DEFAULTS = { webrtc: true, unwrap: true, cname: true };

function checkbox(label, checked, onChange, disabled = false) {
  const li = document.createElement("li");
  const l = document.createElement("label");
  const b = document.createElement("input");
  b.type = "checkbox";
  b.checked = checked;
  b.disabled = disabled;
  b.addEventListener("change", () => onChange(b.checked));
  l.append(b, " ", label);
  li.append(l);
  return li;
}

function fillTable(table, counts, empty) {
  table.replaceChildren();
  const rows = Object.entries(counts).sort((a, b) => b[1] - a[1]);
  if (!rows.length) { table.textContent = empty; return; }
  for (const [name, n] of rows) {
    const tr = table.insertRow();
    tr.insertCell().textContent = name;
    const c = tr.insertCell();
    c.textContent = n.toLocaleString();
    c.className = "n";
  }
}

async function renderRulesets() {
  const all = api.runtime.getManifest().declarative_net_request.rule_resources;
  const on = new Set(await api.declarativeNetRequest.getEnabledRulesets());
  const ul = document.getElementById("rulesets");
  ul.replaceChildren(...all.map(({ id }) => checkbox(RULESETS[id] ?? id, on.has(id), async (v) => {
    await api.declarativeNetRequest.updateEnabledRulesets(
      v ? { enableRulesetIds: [id] } : { disableRulesetIds: [id] });
    await api.storage.local.set({ enabled: await api.declarativeNetRequest.getEnabledRulesets() });
  })));
}

async function renderFeatures() {
  const { settings: s = {} } = await api.storage.local.get("settings");
  const cur = { ...DEFAULTS, ...s };
  const ul = document.getElementById("features");
  ul.replaceChildren(...Object.entries(FEATURES).map(([k, label]) => {
    const unsupported = k === "cname" && !isFirefox;
    return checkbox(unsupported ? `${label} (Firefox only)` : label, cur[k] && !unsupported,
      async (v) => { cur[k] = v; await api.storage.local.set({ settings: cur }); }, unsupported);
  }));
}

async function renderExposure() {
  const table = document.getElementById("exposure");
  try {
    const labels = await (await fetch(api.runtime.getURL("rules/categories.json"))).json();
    const [tab] = await api.tabs.query({ active: true, currentWindow: true });
    const { rulesMatchedInfo } = await api.declarativeNetRequest.getMatchedRules({ tabId: tab.id });
    const counts = {};
    for (const { rule } of rulesMatchedInfo) {
      const name = labels[rule.rulesetId]?.[rule.ruleId] ?? `${rule.rulesetId} #${rule.ruleId}`;
      counts[name] = (counts[name] ?? 0) + 1;
    }
    fillTable(table, counts, "Nothing blocked on this tab yet.");
  } catch {
    table.textContent = "Counts unavailable on this page.";
  }
}

async function renderTotals() {
  await api.runtime.sendMessage("collect-now").catch(() => {});
  const { totals = {}, since } = await api.storage.local.get(["totals", "since"]);
  if (since) document.getElementById("since").textContent = new Date(since).toLocaleDateString();
  fillTable(document.getElementById("totals"), totals, "Nothing counted yet.");
}

document.getElementById("export").addEventListener("click", async () => {
  const { totals = {}, since } = await api.storage.local.get(["totals", "since"]);
  const data = {
    source: "extension",
    browser: isFirefox ? "firefox" : "chromium",
    version: api.runtime.getManifest().version,
    since: since ? new Date(since).toISOString() : null,
    exported: new Date().toISOString(),
    totals,
  };
  const a = document.createElement("a");
  a.href = URL.createObjectURL(new Blob([JSON.stringify(data, null, 1)], { type: "application/json" }));
  a.download = `ass-extension-${data.browser}.json`;
  a.click();
});

renderExposure();
renderTotals();
renderRulesets();
renderFeatures();
